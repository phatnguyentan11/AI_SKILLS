# Critical Review: .claude/ AI Agent Project

**Date:** 2026-05-22 | **Mode:** Brutal / Adversarial  
**Verdict:** Solid foundation with 6 real bugs and 8 design weaknesses

---

## CRITICAL BUGS (Must Fix)

### BUG-01: secret-scan wired to PostToolUse but scans `tool_input` — works but wrong semantics

**File:** `.claude/settings.json`  
**Issue:** Hook scans `$obj.tool_input` fields. In PostToolUse context the payload contains both `tool_input` and `tool_result`. So it scans what was _sent to the tool_, not what the tool _wrote to disk_. If a secret is injected via tool_result (e.g., a file read that returns secrets which then get echoed into another write), it won't be caught.  
**Fix:** Add a second pass scanning `tool_result` content in PostToolUse mode.

### BUG-02: modularization-hook.js uses `file_path` field — misses Edit tool

**File:** `.claude/hooks/modularization-hook.js` line 48  
**Issue:** `payload.tool_input?.file_path` — the `Write` tool uses `file_path`, but the `Edit` tool uses `path`. Hook silently exits 0 for every Edit operation → never fires for targeted edits.  
**Proof:** `matcher: "Write|Edit"` in settings.json but only `file_path` is checked.  
**Fix:** `const filePath = payload.tool_input?.file_path ?? payload.tool_input?.path;`

### BUG-03: scout-block.js exits 2 (BLOCK) on empty stdin

**File:** `.claude/hooks/scout-block.js` lines 27-30  
**Issue:** Empty/whitespace stdin → exit 2 → **blocks the Bash tool**. If Claude Code sends a Bash call with an empty or minimal payload (e.g., a no-op health check), every bash command gets silently blocked. Fail-open (exit 0) is safer for empty input.  
**Fix:** Change `process.exit(2)` on empty input to `process.exit(0)`.

### BUG-04: MCP `fetch` server has zero access controls — SSRF attack surface

**File:** `.mcp.json`  
**Issue:** `@modelcontextprotocol/server-fetch` with `env: {}` can fetch ANY URL: internal AWS metadata (`169.254.169.254`), internal network ranges (`10.x`, `192.168.x`), localhost services. In a banking-grade system this is a Server-Side Request Forgery (SSRF) vector.  
**Fix:** Either remove `fetch` MCP from banking contexts, or add an allowlist env var. Document the risk explicitly.

### BUG-05: MCP servers use floating `@latest` — supply chain risk

**File:** `.mcp.json`  
**Issue:** `@playwright/mcp@latest`, `@upstash/context7-mcp@latest`, `@modelcontextprotocol/server-fetch` (no version) — all floating. A malicious package maintainer or npm compromise can push a backdoored version that runs with agent-level trust at next `npx` call.  
**Fix:** Pin to specific versions (e.g., `@playwright/mcp@1.52.0`). Document pinned versions in `.mcp.json`.

### BUG-06: code-reviewer.md description has literal `\n` escape strings in frontmatter

**File:** `.claude/agents/code-reviewer.md` line 3  
**Issue:** The `description:` field contains `\n` as literal two-character escape sequences inside a YAML string. These render as the characters `\n`, not as newlines. Claude Code may parse this incorrectly or display garbage in the agent selector.  
**Fix:** Either use proper YAML multiline (`|` block scalar) or remove escape sequences.

---

## DESIGN WEAKNESSES (Should Fix)

### WEAK-01: No `model:` field on most agents → defaults to Opus (expensive)

Only `code-analyst` and `code-reviewer` specify `model: sonnet`. All other 17 agents (including the new ones I just added) have no model specified — they will use the session default which is typically Claude Opus. A `researcher` doing a quick web search, or `docs-manager` writing a changelog entry, burning Opus tokens is wasteful.  
**Recommendation:** Add `model: sonnet` to lightweight agents (docs-manager, git-manager, journal-writer, copywriter). Reserve Opus for complex agents (planner, code-analyst, debugger).

### WEAK-02: No enforcement that `/plan` must precede `/code`

CLAUDE.md says "plan before edit" but there is no hook or gate that checks whether a plan file exists before `/code` runs. Claude can skip directly to `/code` via human pressure ("just do it, skip the plan"). Nothing stops this.  
**Recommendation:** The `/code` command should require a plan file path as argument and validate it exists.

### WEAK-03: `self-improving-agent` has no path conflict resolution

The agent writes to `./plans/agent-memory/patterns.md`. If two sessions run simultaneously (e.g., two VS Code windows on same project), writes will race and corrupt the memory file. No locking mechanism exists.  
**Recommendation:** Append-only entries with session timestamps. Never overwrite, only append.

### WEAK-04: `skill-security-auditor` is advisory, not enforced

Nothing in the hook system or command routing forces `/secure-skill` to be run before a skill is copied to `.claude/skills/`. A human can bypass it entirely. The audit is only as good as human compliance.  
**Recommendation:** Add a PreToolUse hook that blocks writes to `.claude/skills/*/SKILL.md` paths unless a corresponding audit report exists in `./plans/security-audits/`.

### WEAK-05: `CLAUDE.md` rules don't mention the security audit gate

Rules section has 6 rules. None mention `/secure-skill` before third-party skill installs. The security gate is silently optional.  
**Recommendation:** Add Rule 7: "Third-party skills require `/secure-skill` audit (PASS or approved WARN) before install."

### WEAK-06: No max-retry / escalation rule

No rule defines what happens when the core loop (verify step) fails repeatedly. Agent can loop forever trying to fix a broken test or failing build. No "stop after N failures, report blocker" rule.  
**Recommendation:** Add to primary-workflow.md: "If verification fails 3 times on the same issue, STOP and report the exact failure + what's needed. Do not continue looping."

### WEAK-07: Orchestration protocol has no artifact schema

Pattern 3 (Multi-Agent Handoff) says "pass concrete artifacts" but doesn't define what a valid artifact looks like. Agent A could hand off a vague "here's what I did" summary rather than a proper file path + diff + test output.  
**Recommendation:** Define minimum handoff artifact schema: `{ plan_file: path, diff: git_diff, test_output: string, risk_level: LOW|MEDIUM|HIGH|CRITICAL }`.

### WEAK-08: `statusline.js` / `.ps1` / `.sh` not reviewed

The statusline scripts run on every prompt. If they make external HTTP calls or read sensitive files, they could exfiltrate data. Not audited.  
**Recommendation:** Read and audit statusline scripts before production use.

---

## WHAT IS GENUINELY GOOD

- **Karpathy 4 Principles** are well-integrated across CLAUDE.md, development-rules.md, agents (planner, code-reviewer all reference them). Not just lip service.
- **`secret-scan-hook.ps1`** is production quality: Luhn check for PAN, proper array field scanning, clean exit codes, no false positives on obvious patterns.
- **`code-analyst` agent** is excellent — concrete output format, 4 analysis dimensions, blast radius assessment is specific and actionable.
- **`code-reviewer` agent** has Karpathy Surgical Check built into the review process (step 2). This is non-standard and valuable.
- **Banking-grade gates** in `.github/copilot-instructions.md` are thorough — no Newtonsoft.Json, no parallel DI patterns, regulated HALT on high-risk changes.
- **Agent roster separation** (`tester` vs `test-automation-engineer`) is a smart distinction that prevents the wrong agent from being triggered.

---

## FIX PRIORITY

| Bug/Weakness                                         | Priority | Effort                         |
| ---------------------------------------------------- | -------- | ------------------------------ |
| BUG-02: modularization-hook misses Edit              | P0       | 1 line                         |
| BUG-03: scout-block exits 2 on empty stdin           | P0       | 1 line                         |
| BUG-04: fetch MCP SSRF risk                          | P0       | Document + restrict            |
| BUG-05: floating MCP versions                        | P1       | Pin versions                   |
| BUG-06: code-reviewer description \n                 | P1       | YAML fix                       |
| WEAK-05: Rule 7 for skill security gate              | P1       | 1 line in CLAUDE.md            |
| WEAK-06: Max-retry escalation rule                   | P1       | 3 lines in primary-workflow.md |
| WEAK-01: model field on agents                       | P2       | Per-agent frontmatter          |
| BUG-01: PostToolUse scans tool_input not tool_result | P2       | Script update                  |
| WEAK-02: /code requires plan file                    | P2       | Command update                 |
| WEAK-04: Hook enforces skill audit                   | P3       | Hook script                    |
| WEAK-07: Handoff artifact schema                     | P3       | Protocol update                |
| WEAK-08: Audit statusline scripts                    | P3       | Review                         |
