---
name: e2e-evidence
description: Use to capture end-to-end test evidence (Playwright screenshots, traces, accessibility-tree dumps) from the playwright MCP and sanitize it for PII under .artifacts/e2e/. Triggered by phrases like "collect E2E evidence" or "generate test evidence".
---

<!-- Generated from .github/skills/e2e-evidence/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# e2e-evidence

## When to use

After the `e2e-tester` agent (or any Playwright MCP session) produces artifacts under `.artifacts/e2e/`.

## What it does

1. Lists artifacts in `.artifacts/e2e/`.
2. Sanity-checks file types (`*.png`, `*.zip` traces, `*.json` accessibility trees).
3. Runs PII heuristic scan (regex for card-number, account-number, CMND/CCCD patterns) — abort if hit.
4. Reports the sanitized artifact list with git SHA + branch + agent metadata.
5. Writes audit JSONL to `.artifacts/agent-audit.jsonl`.

## Hard rules

- Never keep artifacts that fail the PII heuristic.
- Never use real production data; require sanitized seed.

## References

- `.github/governance/mcp-server-registry.md` (register and enable Playwright MCP first; it is not configured by default)
