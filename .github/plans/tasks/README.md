# `.github/plans/tasks/` — Legacy plan files (historical)

> **Deprecated.** New plans are written as folders at `.github/plans/<UTC-yyyymmdd-HHMMSS>-<branch-slug>/`  
> containing `00-overview.md` + one `0N-phase-<name>.md` per phase.  
> Files here are kept as an **audit trail only**. Do not create new files in this folder.

---

This folder is the **audit trail** for every delivery task. Every task **must** have a plan file here before implementation; there are no exceptions.

Phase plans (long-lived, hand-curated) live in `.github/plans/phase-*.md` — do not put those here.

## File naming

```
<UTC-yyyymmdd-HHMMSS>-<branch_slug>.md
```

- Timestamp is UTC at the moment of plan creation (step 1 of the Planner agent).
- `branch_slug` matches the working branch `copilot/<branch_slug>` (kebab-case, ASCII).
- One file per run. Retries append in-place; they do not create new files.

Examples:

- `20251115-093015-add-otp-rate-limit.md`
- `20251115-141102-fix-account-balance-rounding.md`

## Required structure

````markdown
# <one-line goal>

- **Run ID:** <UTC-timestamp>-<branch_slug>
- **Branch:** copilot/<branch_slug>
- **Risk class:** low | medium | high | regulated
- **Requested by:** <user handle or "local">
- **Max attempts:** 3

## Goal

<2-5 sentences>

## Scope

- Affected files: `path/a.cs`, `path/b.ts`
- Affected business flows: ...
- Affected data: ...

## Non-goals

- ...

## Risks

| ID  | Risk | Mitigation |
| --- | ---- | ---------- |

## Rollback

<one paragraph; what to revert and how to verify>

## Verification commands

```powershell
pwsh -File .github/scripts/lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
# dotnet test, dotnet format --verify-no-changes, ...
```
````

## Docs updates

- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`
- ...

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |

## Retry 2 (<UTC-timestamp>) <!-- appended only on retry -->

### Previous failure

### Root cause

### Strategy change

### Affected files (delta)

## ABORTED (max retries) | BLOCKED (review) <!-- appended only on terminal failure -->

<failure summary, last failing command, plan-file path echoed for the fail-notify card>

```

## Retention

- Plan files are **committed** with the working branch and merged into the default branch as part of each PR.
- Aborted runs are kept on a local `copilot/<slug>-failed-<ts>` branch (no push) so the user can decide whether to revive them.
- Do **not** delete plan files from `main` — they are the audit record.

## Why this exists

Banking-grade governance requires every code change to have a written plan + retry log that a human can inspect after the fact. The Planner + Implementer PR two-agent flow runs with a confirmation gate, so the plan file is the artifact regulators can rely on to reconstruct what the AI did and why.

See:

- [.github/agents/planner.agent.md](../../agents/planner.agent.md)
- [.github/agents/implementer-pr.agent.md](../../agents/implementer-pr.agent.md)
- [.github/agents/planner.agent.md](../../agents/planner.agent.md)
- [.github/copilot/blocked-rules.md](../../copilot/blocked-rules.md)
```
