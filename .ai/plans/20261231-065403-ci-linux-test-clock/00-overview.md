# Fix: hook tests stop on Linux

| Field        | Value                                   |
| ------------ | --------------------------------------- |
| Run ID       | 20261231-065403-ci-linux-test-clock |
| Risk class   | low                                     |
| Status       | approved                                |

## Goal

CI on `main` is red: `approved-rule.Tests.ps1` stops with an error in `Invoke-HookBatch`. The start time of a finished process cannot be read on Linux, so the duration cannot be computed.

## Scope

- `.ai/scripts/tests/test-helpers.ps1`: measure with a `Stopwatch` per batch. Cases and the 10 second limit stay the same.
- `.ai/docs/project-changelog.md`, `.ai/docs/feature-delivery-log.md`

Not in scope: hooks, rules, configuration.

## Security / privacy / data impact

None. Test code only.

## Risks

The time of a process now includes waiting for earlier ones in its batch, so the check is slightly stricter.

## Rollback

Revert the commit.

## Verification

Six test scripts, lint, sync check, Strict governance check and plan gate on Windows. Linux is confirmed by CI only.

## Approved

| Field       | Value                                                            |
| ----------- | ---------------------------------------------------------------- |
| Approved by | NORTH\phat.nguyentan11 |
| Timestamp   | 2026-12-31 06:56:03 UTC |
| Plan hash   | 73e381a027b6e1aeac1a73e53bd6cd297d7f6e2cd272ce3ad326a65a51ccf100 |
