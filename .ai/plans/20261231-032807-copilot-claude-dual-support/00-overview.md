# Support GitHub Copilot and Claude Code from one banking-grade source

| Field        | Value                                   |
| ------------ | --------------------------------------- |
| Run ID       | 20261231-032807-copilot-claude-dual-support |
| Status       | approved                                |
| Risk class   | medium                                  |
| Requested by | local                                   |
| Max attempts | 3                                       |
| Phases       | 2 — `01-phase-migrate.md`, `02-phase-enforce.md` |

> The plan and its first update were presented in chat and approved there with `APPROVED` on 2026-12-31.

## Goal

Move the package to the formats Copilot reads today and add Claude Code beside it. `.github/` stays the only place to edit; `.claude/` is generated from it. Every banking-grade rule and checklist is kept: merging means moving text and dropping exact duplicates only.

## Scope

- Affected files: `.github/**`, `.claude/**`, `CLAUDE.md`, `AGENTS.md`, `README.md`, `INSTALL.md`
- Affected business flows: plan approval, agent permissions, slash commands, CI gates, package install
- Affected data: none

## Non-goals

- No change to `main`, to installed copies in other workspaces, or to the global install on the machine
- No new MCP server

## Security, privacy and data impact

Agents get real tool limits instead of text only. No secret, customer or production data is involved.

## Risks

| ID | Risk | Mitigation |
| --- | --- | --- |
| R1 | A rule is lost while files are merged | Line-by-line comparison of every removed or moved file with the new tree |
| R2 | Copilot and Claude copies drift apart | `sync-claude.ps1 -Check` in CI |
| R3 | Old slash commands stop working | `prompt-catalog.md` maps each old command to its skill |
| R4 | Hooks run twice in Copilot CLI, which also reads `.claude/settings.json` | Hooks are idempotent; documented |
| R5 | Skills or agents show twice in Copilot | Not documented by the vendor; check once in VS Code |
| R6 | Agents with a shell can still write files through it | Documented residual risk; human review stays mandatory |

## Rollback

Drop branch `feat/copilot-banking-grade`. Nothing outside the branch changes.

## Verification commands

```powershell
powershell -File .github/scripts/lint-skills.ps1
powershell -File .github/scripts/sync-claude.ps1 -Check
powershell -File .github/scripts/tests/governance-selftest.ps1
powershell -File .github/scripts/tests/approved-rule.Tests.ps1
powershell -File .github/scripts/tests/lint-skills.Tests.ps1
powershell -File .github/scripts/tests/sync-claude.Tests.ps1
powershell -File .github/scripts/tests/plan-gate.Tests.ps1
powershell -File .github/scripts/pre-push-governance-check.ps1 -Mode Strict
```

## Docs updates

- `README.md`, `INSTALL.md`, `AGENTS.md`, `.github/docs/**`, `.github/governance/**`, `.github/introduce/**`
- `.github/docs/project-changelog.md`, `.github/docs/feature-delivery-log.md`, ADR-0003

## Approvals needed

- Repository owner

## Unresolved questions

- Azure DevOps, Playwright, Teams/Discord and the database engines in use were not confirmed, so all related content is kept.

## Approved

| Field       | Value                                                            |
| ----------- | ---------------------------------------------------------------- |
| Approved by | NORTH\phat.nguyentan11 |
| Timestamp   | 2026-12-31 03:45:35 UTC |
| Plan hash   | c893e0df4741893e00636f99f83fa91e840b1d6e751f776face72c5306ce6a7f |
