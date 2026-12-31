---
name: e2e-evidence
description: Use to run end-to-end browser tests and capture end-to-end test evidence (Playwright screenshots, traces, accessibility-tree dumps) from the playwright MCP and sanitize it for PII under .artifacts/e2e/. Triggered by phrases like "collect E2E evidence" or "generate test evidence".
---

<!-- Generated from .ai/skills/e2e-evidence/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# e2e-evidence

## When to use

To run end-to-end browser tests with the `playwright` MCP server, and after any Playwright MCP session produced artifacts under `.artifacts/e2e/`.

The `playwright` MCP server is not configured by default: the user must enable it. Stop and say so if it is missing.

## Run the tests

1. Read the approved test plan.
2. Drive Playwright MCP against `--allowed-origins` only (never production).
3. Capture screenshots, accessibility-tree dumps, and traces into `.artifacts/e2e/`.
4. Use sanitized seed data; never log in with real credentials.
5. On test failure, return a structured fail report. Do not patch application code; hand off to the `debugger` agent.

Edit only test plans and evidence under `.artifacts/e2e/`. Use a separate git worktree for runs that change files.

## What it does

1. Lists artifacts in `.artifacts/e2e/`.
2. Sanity-checks file types (`*.png`, `*.zip` traces, `*.json` accessibility trees).
3. Runs PII heuristic scan (regex for card-number, account-number, CMND/CCCD patterns) — abort if hit.
4. Reports the sanitized artifact list with git SHA + branch + agent metadata.
5. Records the run (command, result, artifact paths) in `.ai/docs/feature-delivery-log.md`. No audit log is written automatically.

## Hard rules

- Never run against production URLs.
- Never use real user accounts; only test accounts marked synthetic.
- Never commit `.artifacts/` (must be gitignored).
- Never use `--allow-unrestricted-file-access` (BR-MCP-001).
- Never keep artifacts that fail the PII heuristic.
- Never use real production data; require sanitized seed.

## Output

- Test plan executed, per-case table with `PASS`, `FAIL` or `NOT RUN`, and the artifact that proves each `PASS` and `FAIL` (BR-TEST-001).
- Artifact manifest (paths under `.artifacts/e2e/`).
- Recommendation: evidence is ready, or hand off to `debugger`.

## References

- `.ai/governance/mcp-server-registry.md` (register and enable Playwright MCP first; it is not configured by default)
- `.ai/governance/agent-runtime-policy.md`
