---
name: loop-health
description: Diagnose a stalled or failing auto-loop run. Reports per-step agent, model, tokens, hook fires, MCP errors, and exit codes.
---

# /loop-health

Inputs: `run_id` (optional; defaults to latest run).

## Steps

1. Read `.artifacts/agent-audit.jsonl` (tail 500 lines).
2. Read `.artifacts/auto-loop-log.jsonl` (if present).
3. Read GitHub Actions log for `copilot-cloud-agent.yml` (if cloud run): `gh run view {{run_id}} --log`.
4. Summarize:
   - Last successful step.
   - First failing step + error excerpt.
   - Hook fires (validate-command, secret-scan, post-tool-use-lint, subagent-stop-review).
   - MCP server errors (timeouts, auth, 4xx/5xx).
   - Token + cost estimate.
5. Recommend next action: retry, escalate to human, or open a manual PR.

## Hard rules

- Never modify the loop in place; read-only diagnostic.
- Never post diagnostics containing secrets or PII to PR.
