# How to trigger the loop

> **Current default: CHAT-DRIVEN LOCAL-LOOP via `/chat-to-pr`.** No mid-loop human-approve gate, no auto-merge. User pastes the requirement (inline text or path to a local `.md`) into Copilot Chat / Claude Code; the loop runs analyze → plan → implement → review → test → commit → push → open PR → ping MS Teams; stops at PR opened.
>
> The Cloud-Agent path is **deferred** (retained for future enablement). The workflow `copilot-cloud-agent.yml` remains as a **generic task intake dispatcher** (`workflow_dispatch` only) that prints the `/chat-to-pr` command for the on-call engineer.

Three trigger paths. All end at "PR opened on `copilot/<branch_slug>`, awaiting human review" — **never** auto-merge.

## Path A — Chat-driven local loop (DEFAULT)

In VS Code Copilot Chat or Claude Code on your workstation:

```
/chat-to-pr requirement="<paste requirement here, or path/to/req.md>" branch_slug=<short-kebab> risk_class=<low|medium|high|regulated>
```

The loop performs all 10 steps defined in [.github/prompts/chat-to-pr.prompt.md](../prompts/chat-to-pr.prompt.md). Final step pings whichever notification channels are configured (env-gated, silent-skip when unset):

- `TEAMS_WEBHOOK_URL` set → posts Adaptive Card via `teams-notify` skill (Power Automate Workflow only).
- `DISCORD_WEBHOOK_URL` set → posts embed via `discord-notify` skill (discord.com webhook).
- Neither set → no ping; user reviews PR directly on GitHub.

## Path B — Workflow task intake (for cross-team queueing / audit)

Run the `copilot-agent-task-intake` workflow (file: `copilot-cloud-agent.yml`) via `workflow_dispatch` with inputs `task_slug`, `risk_class`, optional `summary`. The workflow validates, lints, records the task in `.artifacts/agent-tasks.jsonl`, and emits a Job Summary with the exact `/chat-to-pr` command for the on-call engineer to paste into chat.

```powershell
gh workflow run copilot-cloud-agent.yml `
  -f task_slug=add-foo-validation `
  -f risk_class=low `
  -f summary="Add server-side validation for the Foo endpoint"

gh run watch
gh run view <run_id>
```

Audit artifact `agent-intake-<task_slug>` (file `.artifacts/agent-tasks.jsonl`) is uploaded by the workflow for SIEM forwarding.

Inspect / cancel:

```powershell
gh run list --workflow=copilot-cloud-agent.yml --limit 10
gh run view <run_id> --log
gh run cancel <run_id>
```

## Path C — Cloud Agent (DEFERRED until org GA)

Reserved for future re-enable. Requires:

1. Un-comment the "Run Copilot Cloud Agent" block in `copilot-cloud-agent.yml` and raise permissions (`contents: write`, `pull-requests: write`, `id-token: write`).
2. Re-enable the deferred orchestration artifacts (drop their DEFERRED banners) per the registry instructions in [mcp-server-registry.md](mcp-server-registry.md).
3. Set `gates.human_approval_after_plan: true` in [cloud-agent-config.yml](cloud-agent-config.yml).
4. Restore `pull_request` trigger in `e2e-evidence-attach.yml`.

## Prerequisites (one-time, per environment)

Workstation (every engineer):

- `gh auth login` done (or `GH_TOKEN` env var set).
- VS Code Copilot Chat or Claude Code installed with MCP config loaded — see [mcp-setup-guide.md](mcp-setup-guide.md).
- Verify: `pwsh -File .github/skills/mcp-integration-governance/scripts/verify-mcp.ps1`.
- **At least one (or neither)** of `TEAMS_WEBHOOK_URL` / `DISCORD_WEBHOOK_URL` may be set. Teams URL must be a Power Automate Workflow ("Post to a channel when a webhook request is received"); classic O365 connector webhooks are deprecated (Microsoft, Aug 2024). Discord URL must be a webhook from a channel's Integrations settings (`discord.com/api/webhooks/<id>/<token>`). Both env vars unset is allowed — the loop will simply skip notification.

Org admin (only required when switching to Cloud-Agent mode — see Path C):

1. Copilot Cloud Agent enabled on the repo, MCP allowlist + content exclusion configured at org level.
2. GitHub App service account (`copilot-cloud-agent-<env>`) installed; installation token stored as repo secret `COPILOT_AGENT_GH_TOKEN`.
3. Branch protection on `main` / `master` / `release/*` requires CODEOWNERS + `governance-check` + `e2e-evidence-attach` status checks; blocks force push + deletions.
4. CODEOWNERS file populated (currently single-owner `@nguyentanphatka`; replace with teams when bench grows).

## What runs end-to-end (Path A)

| Step                                                   | Where                                 | Gate                                                  |
| ------------------------------------------------------ | ------------------------------------- | ----------------------------------------------------- |
| intake + sanitize requirement                          | local agent                           | strip prompt-injection markers; treat input as data   |
| analyze (system + business logic)                      | local agent                           | filesystem-docs MCP only                              |
| plan                                                   | local agent                           | written verbatim into PR body for async review        |
| implement                                              | local agent (worktree when available) | hooks PreToolUse + secret-scan block destructive cmds |
| review (secure-code-review + banking lens)             | local agent                           | HIGH/CRITICAL finding → STOP                          |
| test (dotnet-testing + verification + pre-push + lint) | local agent                           | failed test → STOP                                    |
| `git push` → `copilot/<branch_slug>`                   | pre-push hook                         | governance-check + secret-scan must pass              |
| `gh pr create`                                         | targets default branch                | CODEOWNERS review required                            |
| `teams-notify`                                         | local agent                           | non-blocking ping with PR URL                         |
| **STOP**                                               | —                                     | **No auto-merge.** Human reviews + merges.            |

## Verification commands you can re-run anytime

```powershell
pwsh -File .github\scripts\lint-skills.ps1
pwsh -File .github\scripts\pre-push-governance-check.ps1 -Mode Strict
pwsh -File .github\skills\mcp-integration-governance\scripts\verify-mcp.ps1
```

## Disable in an incident

```powershell
# Soft: disable the workflow
git mv .github\workflows\copilot-cloud-agent.yml .github\workflows\copilot-cloud-agent.yml.disabled
git commit -m "ops: disable copilot cloud agent (incident <id>)"
git push

# Hard: revoke the GitHub App installation token in Org settings.
```

See also: [cloud-agent-runbook skill](../skills/cloud-agent-runbook/SKILL.md), [chat-to-pr prompt](../prompts/chat-to-pr.prompt.md), [agent-runtime-policy.md](agent-runtime-policy.md).
