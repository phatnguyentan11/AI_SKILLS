---
name: e2e-evidence
description: Use to capture end-to-end test evidence (Playwright screenshots, traces, accessibility-tree dumps) from the playwright MCP, sanitize for PII, and attach to a GitHub pull request as an inline comment. Triggered by phrases like "attach E2E evidence", "upload screenshot to PR", or "generate test evidence".
version: 1.0.0
last_reviewed: 2026-05-21
---

# e2e-evidence

## When to use

After the `e2e-tester` agent (or any Playwright MCP session) produces artifacts under `.artifacts/e2e/`. Before merging any AI-generated PR that touches UI.

## What it does

1. Lists artifacts in `.artifacts/e2e/`.
2. Sanity-checks file types (`*.png`, `*.zip` traces, `*.json` accessibility trees).
3. Runs PII heuristic scan (regex for card-number, account-number, CMND/CCCD patterns) ΓÇö abort if hit.
4. Uploads images to PR comment via `gh pr comment` with markdown template.
5. Writes audit JSONL to `.artifacts/agent-audit.jsonl`.

## Hard rules

- Never upload artifacts that fail the PII heuristic.
- Never use real production data; require sanitized seed.
- Always include git SHA + branch + agent metadata in the comment footer.
- Never bypass branch protection or auto-merge.

## How to run

```powershell
powershell -File .github/skills/e2e-evidence/scripts/attach-to-pr.ps1 -PrNumber <N> -ArtifactDir .artifacts/e2e
```

## References

- `reference/pr-comment-template.md`
- `.github/copilot/blocked-rules.md` (BR-CLOUD-001, BR-CLOUD-002)
- `.github/copilot/mcp-server-registry.md` (MCP-002 playwright)
