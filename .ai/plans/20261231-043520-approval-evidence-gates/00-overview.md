# Tighten approval, secret reads and test evidence

| Field        | Value                                   |
| ------------ | --------------------------------------- |
| Run ID       | 20261231-043520-approval-evidence-gates |
| Status       | approved                                |
| Risk class   | high                                    |
| Requested by | local                                   |
| Max attempts | no limit                                |
| Phases       | 2 — `01-phase-hooks.md`, `02-phase-rules.md` |

> The plan was presented in chat and approved there with `APPROVED` on 2026-12-31.

## Goal

The assistant cannot approve its own work, cannot read secret files, and is stopped when a hook fails. Requirements are confirmed with the user until they are right, business direction is never suggested, and a test result is reported only after a real run.

Probes with synthetic input confirmed four gaps before this change: a scheduled `APPROVED` was accepted, an `APPROVED` prompt not typed by a person unlocked edits, reading `.env` was allowed, and unreadable hook input was let through.

## Scope

- Hooks: `approved-rule`, `secret-rule`, `governance-rule`; still three hooks
- Shared token patterns for the hook and the CI scan: `.ai/scripts/secret-patterns.ps1`
- Configuration: `.claude/settings.json` (`onFailure`, matchers, denied reads); lint checks `onFailure`
- Rules: `BR-REQ-001`, `BR-REQ-002`, `BR-TEST-001`; all seven agents; nine skills; new skill `requirement-clarification`
- Docs: core instructions, `AGENTS.md`, threat model, `INSTALL.md`, catalogs, guides, logs; generated copies
- Affected business flows and data: none

## Non-goals

- No security test on a running application, no performance test, no limit on fix rounds
- No change to `main`, other workspaces or the global install

## Security, privacy and data impact

Stricter only. No secret is stored; test fixtures are assembled at run time.

## Risks

| ID | Risk | Mitigation |
| --- | --- | --- |
| R1 | The prompt hook gets no field that says who sent a prompt | Block the sending side; a sender outside this project remains possible |
| R2 | A broken hook also blocks chat in Claude Code | The user edits `.claude/settings.json`; written in `INSTALL.md` |
| R3 | A command that only names a secret file is blocked | Only reading commands are checked; `.env.example` stays readable |
| R4 | Copilot lets a call through when a hook times out | Not fixable here; written in the threat model |

## Rollback

Revert the commit. No data or external system is changed.

## Verification commands

```powershell
powershell -File .ai/scripts/tests/governance-selftest.ps1
powershell -File .ai/scripts/tests/approved-rule.Tests.ps1
powershell -File .ai/scripts/tests/secret-read.Tests.ps1
powershell -File .ai/scripts/tests/lint-skills.Tests.ps1
powershell -File .ai/scripts/lint-skills.ps1
powershell -File .ai/scripts/sync-ai.ps1 -Check -Target All
powershell -File .ai/scripts/pre-push-governance-check.ps1 -Mode Strict
```

## Docs updates

- `.ai/docs/project-changelog.md`
- `.ai/docs/feature-delivery-log.md`

## Unresolved questions

- None

## Approved

| Field       | Value                                                            |
| ----------- | ---------------------------------------------------------------- |
| Approved by | NORTH\phat.nguyentan11 |
| Timestamp   | 2026-12-31 04:35:21 UTC |
| Plan hash   | e49b5ce36b41b3e8831b43aee0da3b354b099aebee48507009645816c2fbe7be |
