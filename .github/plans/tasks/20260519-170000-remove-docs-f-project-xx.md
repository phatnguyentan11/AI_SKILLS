# Plan: Remove docs f-project-xx and audit trail mentions

**Branch:** `copilot/remove-docs-f-project-xx`
**Timestamp:** 2026-05-19T17:00:00Z
**Risk class:** low
**Attempt:** 1 of 3

---

## Goal

Remove two empty `f-project-*` doc files from `.github/docs/` and strip all references to F_PROJECT from audit-trail docs in `.github/docs/project-docs-base.md`.

## Scope

| File                                                              | Action                                                                                                                         |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `.github/docs/f-project-aspnet-patterns.md`                       | DELETE (empty)                                                                                                                 |
| `.github/docs/f-project-codebase-analysis.md`                     | DELETE (empty)                                                                                                                 |
| `.github/docs/project-docs-base.md`                               | EDIT — remove line 23 bullet (aspnet `F_PROJECT` mention) + remove `## ASP.NET Core Patterns Reference` section (lines ~79-84) |
| `.github/plans/tasks/20260519-170000-remove-docs-f-project-xx.md` | ADD (this file)                                                                                                                |

## Non-goals

- No changes to `.github/docs/aspnet/` pattern files (those are kept as ASP.NET Core reference patterns, no F_PROJECT wording in them).
- No changes to code, skills, agents, prompts, or hooks.

## Business logic / data flow

No business logic involved. This is a docs-only cleanup removing empty placeholder files and internal project name references from the documentation audit trail.

## Affected areas / blast radius

- `.github/docs/` only.
- No downstream references to the two deleted files found anywhere in the codebase (both files were empty and not linked from any other file).
- `project-docs-base.md` loses two F_PROJECT mentions; the `aspnet/` subdirectory and its files remain — only the description text is sanitized.

## Security / privacy risk

- None. The files are empty. The text mentions only a project code name (F_PROJECT), which is not PII, account data, or secret material.

## Rollback

```powershell
git revert HEAD   # or git reset --hard HEAD~1 if not pushed
```

## Verification commands

```powershell
# 1. Confirm deleted files are gone
Test-Path .github\docs\f-project-aspnet-patterns.md   # must be False
Test-Path .github\docs\f-project-codebase-analysis.md # must be False

# 2. Confirm no remaining f-project references in docs
Select-String -Path (Get-ChildItem .github -Recurse -Include *.md).FullName `
  -Pattern "f-project|F_PROJECT|f_project" -CaseSensitive:$false

# 3. Governance check
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

## Docs impact

- `project-docs-base.md` updated (this file is itself a docs-base record).
- `feature-delivery-log.md` — entry added after commit.
- `project-changelog.md` — entry added after commit.

## Approvals

Plan review happens asynchronously via PR body (per chat-to-pr rules).

## Unresolved questions

None.

---

## Verification (attempt 1)

| Check                                             | Result                                                                                                    |
| ------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `Test-Path f-project-aspnet-patterns.md`          | `False` — PASS                                                                                            |
| `Test-Path f-project-codebase-analysis.md`        | `False` — PASS                                                                                            |
| f-project reference scan across `.github/**/*.md` | Only matches in this plan file (expected) — PASS                                                          |
| `pre-push-governance-check.ps1 -Mode Warn`        | 5 pre-existing BR-SKILL-001 warnings (notify/validate-command scripts, not related to this change) — PASS |
