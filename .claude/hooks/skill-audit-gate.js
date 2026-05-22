#!/usr/bin/env node

/**
 * skill-audit-gate.js — PreToolUse hook
 *
 * Blocks Write/Edit operations targeting .claude/skills/ paths
 * unless a corresponding security audit report exists in ./plans/security-audits/
 * AND that report contains a passing verdict (PASS or WARN, no FAIL).
 *
 * Security design: FAIL-SAFE. Any unexpected error blocks rather than allows.
 *
 * Exit codes:
 *   0 — allow
 *   2 — block
 */

"use strict";

const fs = require("fs");
const path = require("path");

/** Emit a structured block decision to stderr and exit 2. */
function block(reason) {
  process.stderr.write(
    JSON.stringify({ decision: "block", reason, rule: "skill-audit-gate" }) +
      "\n",
  );
  process.exit(2);
}

try {
  const stdin = fs.readFileSync(0, "utf-8");
  if (!stdin || !stdin.trim()) process.exit(0);

  let payload;
  try {
    payload = JSON.parse(stdin);
  } catch {
    // Fail-safe: unparseable payload on a Write/Edit hook is suspicious — block.
    block(
      "skill-audit-gate: could not parse hook payload. Blocking as fail-safe. Check Claude Code hook configuration.",
    );
  }

  // Extract target file path from Write or Edit tool
  const filePath =
    payload.tool_input?.file_path ?? payload.tool_input?.path ?? "";
  if (!filePath) process.exit(0);

  // Normalize path separators
  const normalized = filePath.replace(/\\/g, "/");

  // Only gate writes into .claude/skills/ subdirectories
  if (!normalized.includes(".claude/skills/")) process.exit(0);

  // Extract skill name from path: .claude/skills/<skill-name>/...
  const match = normalized.match(/\.claude\/skills\/([^/]+)\//);
  if (!match) process.exit(0);

  const skillName = match[1];
  const auditsDir = path.join(process.cwd(), "plans", "security-audits");

  if (!fs.existsSync(auditsDir)) {
    block(
      `Skill '${skillName}' has no security audit report in ./plans/security-audits/. Run /secure-skill first. See CLAUDE.md Rule 7.`,
    );
  }

  // Require the audit report filename to contain the skill name as an exact word/segment
  // (prevents "notes-about-evil-skill.md" matching skill "evil" incorrectly via substring).
  const escapedName = skillName.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const exactSegment = new RegExp(
    `(^|[^a-z0-9])${escapedName}([^a-z0-9]|$)`,
    "i",
  );
  const files = fs.readdirSync(auditsDir);
  const auditFile = files.find((f) =>
    exactSegment.test(path.basename(f, path.extname(f))),
  );

  if (!auditFile) {
    block(
      `Skill '${skillName}' has no security audit report in ./plans/security-audits/. Run /secure-skill first. See CLAUDE.md Rule 7.`,
    );
  }

  // Verify the audit report content contains a passing verdict and no FAIL.
  const auditPath = path.join(auditsDir, auditFile);
  const content = fs.readFileSync(auditPath, "utf-8");
  const hasPassing = /\bPASS\b|\bWARN\b/i.test(content);
  const hasFail = /\bFAIL\b/i.test(content);

  if (!hasPassing || hasFail) {
    block(
      `Skill '${skillName}' audit report '${auditFile}' must contain PASS or WARN and must not contain FAIL. ` +
        `Resolve the audit verdict before writing. See CLAUDE.md Rule 7.`,
    );
  }

  process.exit(0);
} catch (err) {
  // Fail-safe: unexpected runtime error — block rather than silently allow.
  block(
    `skill-audit-gate: unexpected error — ${err.message}. Blocking as fail-safe.`,
  );
}
