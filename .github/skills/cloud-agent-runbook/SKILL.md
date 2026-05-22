---
name: cloud-agent-runbook
description: Operational runbook for the GitHub Copilot Cloud Agent integration. Use to trigger a task manually, cancel a running task, debug hook/MCP failures, monitor cost, or escalate to humans.
version: 1.0.0
last_reviewed: 2026-05-21
---

# cloud-agent-runbook

## When to use

Operators on-call for the AI agent platform. Not for feature dev.

## Trigger a task manually

```powershell
gh workflow run copilot-cloud-agent.yml -f task="<description>" -f risk_class=low
gh run watch
```

## Cancel a running task

```powershell
gh run list --workflow=copilot-cloud-agent.yml --status=in_progress
gh run cancel <run_id>
```

## Debug a stalled / failing loop

1. `gh run view <run_id> --log` ΓÇö full log.
2. Download audit artifact: `gh run download <run_id> -n agent-audit-<run_id>`.
3. Run `.github/prompts/loop-health.prompt.md`.
4. Common causes:
   - **Planner gate** ΓÇö by design, halts for human approval. Resume by typing `approve` in the PR comment or chat.
   - **PreToolUse block** ΓÇö review `validate-command.ps1` / `secret-scan-hook.ps1` exit reason.
   - **MCP timeout** ΓÇö re-run `verify-mcp.ps1`; check Playwright status.
   - **PII heuristic** ΓÇö `e2e-evidence` aborted. Inspect artifacts, sanitize seed data.

## Monitor cost

- GitHub: Settings ΓåÆ Copilot ΓåÆ Coding agent ΓåÆ Usage.
- Actions minutes: `gh api /orgs/{org}/settings/billing/actions`.
- Token cost per run is in the audit JSONL.

## Escalate

- Hook keeps blocking but command is legitimate ΓåÆ file an exception in `.github/copilot/blocked-rules.md` (Security approval required); never edit the hook script to remove the check.
- Auto-fix loop exhausted (3 iterations) ΓåÆ mark PR as draft, assign to human owner via `gh pr edit --draft --add-assignee`.

## Disable in an incident

```powershell
# Soft disable: rename workflow
git mv .github/workflows/copilot-cloud-agent.yml .github/workflows/copilot-cloud-agent.yml.disabled
git commit -m "ops: disable copilot cloud agent (incident <id>)"
git push

# Hard disable: revoke the GitHub App installation token (Org settings).
```

## References

- `.github/workflows/copilot-cloud-agent.yml`
- `.github/workflows/e2e-evidence-attach.yml`
- `.github/copilot/cloud-agent-config.yml`
- `.github/copilot/agent-runtime-policy.md`
