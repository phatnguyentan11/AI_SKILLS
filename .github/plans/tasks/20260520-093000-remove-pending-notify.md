# Plan: Remove pending-confirm notify — keep PR notify only

**Branch:** `copilot/remove-pending-notify`
**Timestamp:** 2026-05-20T09:30:00Z
**Risk class:** low
**Attempt:** 1 of 3

---

## Goal

Remove all "⏳ Pending — confirm in VS Code" notifications introduced in PR #4.
Keep only PR success/fail notifications (`post-discord.ps1` / `post-teams.ps1`).

## Scope

| #   | File                                                           | Action                                                                                             |
| --- | -------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| 1   | `.github/scripts/pending-notify.ps1`                           | DELETE                                                                                             |
| 2   | `.github/hooks/pre-commit`                                     | EDIT — remove 10-line pending-notify block                                                         |
| 3   | `.github/hooks/pre-push`                                       | EDIT — remove 10-line pending-notify block                                                         |
| 4   | `.github/hooks/validate-command.ps1`                           | EDIT — remove `$significantPatterns`, `$pendingLabel` loop, `if ($pendingLabel)` block and comment |
| 5   | `.github/plans/tasks/20260520-093000-remove-pending-notify.md` | ADD (this file)                                                                                    |

## Non-goals

- `post-discord.ps1` / `post-teams.ps1` — untouched (PR success/fail notifies stay)
- chat-to-pr step 9 (mandatory PR notify) — untouched
- Blocked-command rules in `validate-command.ps1` — untouched

## What remains after change

| Notification trigger                      | Status     |
| ----------------------------------------- | ---------- |
| PR created → Discord/Teams                | ✅ kept    |
| PR blocked / failed → Discord/Teams       | ✅ kept    |
| `git commit` → pending ping               | ❌ removed |
| `git push` → pending ping                 | ❌ removed |
| validate-command significant-pattern ping | ❌ removed |

## Risk

LOW — removes fire-and-forget feature only; no business logic, security controls, or data contracts affected.

## Rollback

```powershell
git revert HEAD
```

## Verification commands

```powershell
Test-Path .github\scripts\pending-notify.ps1
Select-String -Path .github\hooks\pre-commit -Pattern "pending-notify"
Select-String -Path .github\hooks\pre-push   -Pattern "pending-notify"
Select-String -Path .github\hooks\validate-command.ps1 -Pattern "pendingLabel|significantPatterns"
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

## Approvals

Confirmed by user (chat, 2026-05-20).

---

## Verification (attempt 1)

<!-- filled after test step -->
