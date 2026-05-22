# Plan: Hook pending-notify — fire Discord/Teams on every git commit & push

**Branch:** `copilot/hook-pending-notify`
**Timestamp:** 2026-05-20T09:00:00Z
**Risk class:** low
**Attempt:** 1 of 3

---

## Goal

Ensure Discord/Teams receives a "⏳ Pending — confirm in VS Code" notification
**every time** `git commit` or `git push` fires, regardless of whether the caller
is Claude Code (cloud agent) or the VS Code local Copilot Chat loop.

Currently the pending-notify logic lives inline inside `validate-command.ps1`
(PreToolUse hook), which is only invoked by the Claude Code runtime, not by VS
Code Chat's `run_in_terminal`. The `pre-commit` / `pre-push` git hooks run on
every commit/push but send no notifications.

## Scope

| File                                                         | Action                                                                            |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------- |
| `.github/scripts/pending-notify.ps1`                         | CREATE — extracted, reusable pending-notify script                                |
| `.github/hooks/pre-commit`                                   | EDIT — call `pending-notify.ps1 -Label "git commit"` at top                       |
| `.github/hooks/pre-push`                                     | EDIT — call `pending-notify.ps1 -Label "git push"` at top                         |
| `.github/hooks/validate-command.ps1`                         | EDIT — replace inline Discord+Teams block with call to `pending-notify.ps1` (DRY) |
| `.github/plans/tasks/20260520-090000-hook-pending-notify.md` | ADD (this file)                                                                   |

## Non-goals

- No changes to `post-discord.ps1` / `post-teams.ps1` (success/fail notifies).
- No changes to PR creation flow (already working).
- Does NOT hook into generic `Remove-Item`, `git diff`, or other non-git Allow
  dialogs — those require a VS Code extension and are out of scope.

## Business logic / data flow

```
git commit / git push (user or agent)
  → git hook fires (pre-commit / pre-push)
    → pending-notify.ps1 -Label "<label>" (fire-and-forget, 5 s timeout)
      → Discord: ⏳ embed (if DISCORD_WEBHOOK_URL set)
      → Teams:   ⏳ card  (if TEAMS_WEBHOOK_URL set)
    → existing check (format-staged-files / pre-push-governance-check)
  → Allow dialog shown in VS Code (simultaneously / after a few ms)
```

validate-command.ps1 (Claude Code PreToolUse path) delegates to the same
`pending-notify.ps1` so both paths share one implementation.

## Affected areas / blast radius

- Git hooks only. No production code, no skills, no agents, no API contracts.
- If `DISCORD_WEBHOOK_URL` / `TEAMS_WEBHOOK_URL` are unset, calls are silently
  skipped — no behavior change for users without env vars configured.
- `pending-notify.ps1` failure is swallowed (`SilentlyContinue`); git operations
  are never blocked.

## Security / privacy

- Payload contains ONLY a human-readable label string (e.g. `"git commit"`).
  No args, no file paths, no PII, no secrets.
- Webhook URLs are read from env vars, never echoed, never committed.
- URL allowlist validation is inherited from the existing logic.

## Risks

| Risk                                                 | Likelihood | Mitigation                                       |
| ---------------------------------------------------- | ---------- | ------------------------------------------------ |
| `pending-notify.ps1` not found on fresh clone        | Low        | Script guarded with `Test-Path`; hook continues  |
| Webhook timeout slows commit                         | Low        | `TimeoutSec 5`; errors are caught and discarded  |
| Duplicate notify (hook + validate-command both fire) | Low        | Acceptable for pending pings; not financial data |

## Rollback

```powershell
git revert HEAD
```

## Verification commands

```powershell
# 1. Script exists
Test-Path .github\scripts\pending-notify.ps1   # True

# 2. No f-project or secret patterns introduced
Select-String -Path .github\scripts\pending-notify.ps1 `
  -Pattern "password|token|secret|api[_-]?key" -CaseSensitive:$false

# 3. Dry-run pending-notify (no env var → silent skip)
pwsh -ExecutionPolicy Bypass -File .github/scripts/pending-notify.ps1 -Label "test" -WhatIf

# 4. Governance check
powershell -NoProfile -ExecutionPolicy Bypass `
  -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

## Docs impact

`project-docs-base.md` — no structural change needed; scripts list entry added.

## Approvals

Plan approved by user (chat conversation, 2026-05-20).

## Unresolved questions

None.

---

## Verification (attempt 1)

| Check                                       | Result                                                                                                                                             |
| ------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Test-Path pending-notify.ps1`              | `True` — PASS                                                                                                                                      |
| Secret-pattern scan on `pending-notify.ps1` | No matches — PASS                                                                                                                                  |
| `pending-notify.ps1 -Label "test" -WhatIf`  | Printed `What if: POST pending notify: test on Discord`, exit 0 — PASS                                                                             |
| `pre-push-governance-check.ps1 -Mode Warn`  | 5 BR-SKILL-001 warnings (same count as before; 2 moved from validate-command inline → pending-notify.ps1, 3 pre-existing in notify scripts) — PASS |
