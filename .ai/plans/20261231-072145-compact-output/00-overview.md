# Compact chat messages and compact check output

| Field        | Value                                   |
| ------------ | --------------------------------------- |
| Run ID       | 20261231-072145-compact-output |
| Status       | approved                                |
| Risk class   | low                                     |
| Requested by | local                                   |
| Phases       | 1: `01-phase-implement.md`              |

## Goal

Spend fewer session tokens on output with no value. Chat messages summarize each step with enough
information, and the check scripts print results and failures instead of every passing step.

## Confirmed requirement

Not yet confirmed by the user; approval of this plan covers it. The user's words:

- "chỉ summary ý nghĩa tóm tắt từng step", "không quá ngắn. phải đủ thông tin tóm tắt", "phần này đưa vào project luôn".
- "chỉnh luôn các phần lint sync check và quét governance": read as making their output compact too.

## Scope

- Affected files: see `01-phase-implement.md`.
- Affected business flows: none. Affected data: none.

## Non-goals

- No change to what is checked, to exit codes, hooks, test cases or the CI workflow.
- `lint-skills.ps1` and `sync-ai.ps1` are not edited: on success they already print one line.

## Security, privacy and data impact

None. Secret scan messages keep their current content.

## Risks

| ID  | Risk | Mitigation |
| --- | ---- | ---------- |
| R1  | A failure is hidden by the shorter output | Failures, warnings and skipped checks are always printed; each changed script is run once with a forced failure |
| R2  | CI logs no longer list every passing case | Totals stay; `-Verbose` prints the full list |
| R3  | The assistant summarizes too much | The rule lists what must always be shown in full |

## Rollback

Revert the files listed in the phase file, then run `sync-ai.ps1` and the checks again.

## Verification commands

All CI steps of `governance-check.yml`, run in parallel groups, before and after comparison of totals, plus
one forced failure per changed script (in a temporary copy).

## Docs updates

- `.ai/docs/project-changelog.md`
- `.ai/docs/feature-delivery-log.md`
- `.ai/governance/manual-tooling-guide.md`: only if it describes the old output

## Approvals needed

- User: `APPROVED`

## Unresolved questions

- None

## Approved

| Field       | Value                                                            |
| ----------- | ---------------------------------------------------------------- |
| Approved by | NORTH\phat.nguyentan11 |
| Timestamp   | 2026-12-31 07:29:04 UTC |
| Plan hash   | ca0aedcac6f9820e7cca488c3ed8824b97d6cbe2aa34504a9a3b351b82678535 |
