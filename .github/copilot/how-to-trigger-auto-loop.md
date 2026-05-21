# How to trigger the delivery flow

> **Default workflow: Planner agent → Implementer PR agent.** No auto-merge. Ends at "PR opened, awaiting human review".

## Standard two-agent flow

### Step 1 — Create a plan (Planner agent)

In VS Code Copilot Chat, switch to the **Planner** agent and describe the requirement:

```
Create a plan for: <describe requirement>
risk_class: <low|medium|high|regulated>
```

The agent writes a plan folder to `.github/plans/<timestamp>-<slug>/` containing `00-overview.md` (goal, scope, non-goals, risks, rollback, verification, docs) and one file per phase (`01-phase-*.md`, `02-phase-*.md`, …).

Review the plan. When satisfied, reply with exactly:

```
APPROVED
```

### Step 2 — Implement, review, test, push PR (Implementer PR agent)

Switch to the **Implementer PR** agent with the plan file path:

```
plan_file=.github/plans/<timestamp>-<slug>/
```

The agent:

| Step | Action | Gate |
|------|--------|------|
| 0 | Git repo check, capture BASE_BRANCH | Detached HEAD / protected branch → STOP |
| 1 | Display plan, wait for confirmation | Must receive clean `APPROVED` (BR-IMPL-001) |
| 2 | Implement in worktree isolation | Hooks: validate-command + secret-scan |
| 3 | secure-code-review | HIGH/CRITICAL finding → STOP |
| 4 | Run tests (max 3 retry) | Failed test → STOP |
| 5 | Remote conflict check | Conflict → STOP |
| 6 | Checkout BASE_BRANCH → `copilot/<slug>` branch | Conventional Commits, signed |
| 7 | `gh pr create` or GitHub MCP fallback | PR opened |
| 8 | Teams + Discord notify (parallel, silent-skip when env unset) | Non-blocking |
| — | **STOP** | **No auto-merge. Human reviews + merges.** |

## Prerequisites (one-time, per workstation)

- `gh auth login` done (or `GH_TOKEN` env var set).
- VS Code Copilot Chat or Claude Code installed with MCP config loaded — see [mcp-setup-guide.md](mcp-setup-guide.md).
- Verify: `pwsh -File .github/skills/mcp-integration-governance/scripts/verify-mcp.ps1`.
- Optional: set `TEAMS_WEBHOOK_URL` (Power Automate Workflow) and/or `DISCORD_WEBHOOK_URL` (Discord channel webhook). Both unset is allowed — the agent will silent-skip notification.

## Verification commands

```powershell
pwsh -File .github\scripts\lint-skills.ps1
pwsh -File .github\scripts\pre-push-governance-check.ps1 -Mode Strict
pwsh -File .github\skills\mcp-integration-governance\scripts\verify-mcp.ps1
```

See also: [agent-runtime-policy.md](agent-runtime-policy.md), [blocked-rules.md](blocked-rules.md), [plans/README.md](../plans/README.md).
