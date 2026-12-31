# Phase 1: Implement

| Field  | Value  |
| ------ | ------ |
| Phase  | 1 of 1 |
| Status | done, waiting for the approval stamp and the VS Code check |

## Goal

Apply the approved plan in one commit.

## Tasks

1. Remove the commit/PR flow, Cloud Agent files, install scripts and unused MCP parts.
2. Add 13 skills with project-specific names removed.
3. Write the hook tests, then the three hooks and their config.
4. Update docs, catalogs, CI and logs.

## Rollback checkpoint

Branch `main` at `f08c592`.

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |
| `governance-selftest.ps1` | 65/65 | |
| `governance-rule.Tests.ps1`, `secret-rule.Tests.ps1` | 25/25, 31/31 | Local runner; Pester 5 not available |
| `plan-gate.Tests.ps1` | 11/11 | |
| `lint-skills.ps1` | OK | |
| `pre-push-governance-check.ps1 -Mode Strict` | Passed | |
