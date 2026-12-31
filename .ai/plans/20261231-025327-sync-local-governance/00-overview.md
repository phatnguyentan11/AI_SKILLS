# Sync local governance changes, three agent hooks, AI-assisted install

| Field        | Value                                   |
| ------------ | --------------------------------------- |
| Run ID       | 20261231-025327-sync-local-governance |
| Status       | draft                                   |
| Risk class   | medium                                  |
| Requested by | local                                   |
| Max attempts | 3                                       |
| Phases       | 1 — `01-phase-implement.md`             |

> Written after the work. The plan and its three updates were presented and approved in chat; this file records them so CI can check the approval (BR-GATE-001).

## Goal

Bring the governance changes made on the local machine on 2026-11-02 and 2026-11-03 back into this repository. Replace the install scripts with a guide for an AI agent, keep three agent hooks, and ship with no MCP server configured.

## Scope

- Affected files: commit `6c7ea82` on branch `sync/local-governance` (112 files)
- Affected business flows: plan approval, agent tool calls, package install, CI governance check
- Affected data: none

## Non-goals

- No project plans or project logs from the workspace
- No change to the VS Code global install or to application code

## Risks

| ID  | Risk | Mitigation |
| --- | ---- | ---------- |
| R1  | Hooks block a legitimate command or edit | Reason is printed; one hook can be removed from its config |
| R2  | File writes through shell commands bypass `approved-rule` | Documented limit; human review of the diff |
| R3  | Copilot wiring behaves differently in VS Code | Manual check before merge |
| R4  | No browser automation by default | Enable Playwright MCP through the registry when needed |

## Rollback

Delete branch `sync/local-governance` before merge, or revert the merge commit after it. Verify with `git diff main`.

## Verification commands

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/tests/governance-selftest.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Strict
```

## Docs updates

- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`

## Approvals needed

- Repository owner, stamped with `approve-plan.ps1`

## Unresolved questions

- Copilot hook check in VS Code is still open.

## Plan Update 1

| Changed | Detail |
| ------- | ------ |
| Hooks   | Merged into three: `approved-rule`, `governance-rule`, `secret-rule` |

## Plan Update 2

| Changed | Detail |
| ------- | ------ |
| MCP     | Empty configs; the agent uses its own tools |

## Plan Update 3

| Changed | Detail |
| ------- | ------ |
| Removed | `verify-mcp.ps1`, `/mcp-bootstrap`, `mcp-setup-guide.md`, audit export, EX-001, EX-002 |
| Docs    | All references to removed parts updated |

## Plan Update 4

| Changed | Detail |
| ------- | ------ |
| Folder  | `.github/copilot/` renamed to `.github/governance/`; all paths updated. `.github/copilot-instructions.md` keeps its name |
| EX-003  | Renewed until 2027-06-30 |
| Scope   | One more commit on the same branch |

## Plan Update 5

| Changed | Detail |
| ------- | ------ |
| CODEOWNERS | Removed by the repository owner (single maintainer); docs updated |
