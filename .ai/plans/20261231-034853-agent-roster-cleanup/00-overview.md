# Remove overlapping agents and the devloop skill

| Field        | Value                                   |
| ------------ | --------------------------------------- |
| Run ID       | 20261231-034853-agent-roster-cleanup |
| Status       | approved                                |
| Risk class   | medium                                   |
| Requested by | local                                   |
| Max attempts | 3                                       |
| Phases       | 2 — `01-phase-migrate.md`, `02-phase-verify.md` |

> The plan was presented in chat and approved there with `APPROVED` on 2026-12-31.

## Goal

Keep one agent per role. Agents and the skill that repeat another one are removed after their rules move to the place that stays. Seven agents remain: planner, system-analyst, research-architect, debugger, tester, code-reviewer, security-reviewer.

| Removed | Why | Rules move to |
| --- | --- | --- |
| `researcher` | Overlaps system-analyst (code) and research-architect (official docs) | those two agents |
| `docs-manager` | Same work as a skill; `/implement` already updates docs | `docs-base-maintenance` |
| `e2e-tester` | Needs Playwright MCP, which is not configured | `e2e-evidence` |
| `devloop` skill | Repeats Planner, then `/implement` | `implement` |

## Scope

- Affected files: the agents and skills above, `.claude/` copies, `lint-skills.ps1`, catalogs, runtime policy, overview, guides, slides, logs
- `planner` and `code-reviewer`: `pwsh` becomes `powershell`, which is always present on Windows
- Affected business flows: choice of agent and slash command
- Affected data: none

## Non-goals

- No change to hooks, `main`, other workspaces or the global install

## Security, privacy and data impact

Fewer agents hold edit and command rights. The bans on production URLs and real accounts in E2E tests are kept in the skill.

## Risks

| ID | Risk | Mitigation |
| --- | --- | --- |
| R1 | A rule is lost with a removed agent | Move the text first, compare line by line |
| R2 | Users call an old name | `prompt-catalog.md` lists the replacement |

## Rollback

Revert the commit.

## Verification commands

```powershell
powershell -File .ai/scripts/lint-skills.ps1
powershell -File .ai/scripts/sync-ai.ps1 -Check
powershell -File .ai/scripts/pre-push-governance-check.ps1 -Mode Strict
```

All five scripts in `.ai/scripts/tests/` must pass as well.

## Docs updates

- `.ai/docs/project-changelog.md`
- `.ai/docs/feature-delivery-log.md`

## Unresolved questions

- None

## Plan Update 1 (2026-12-31 04:04 UTC)

Presented in chat and approved there with `APPROVED`.

| Changed | Detail |
| --- | --- |
| Scope | Everything both assistants use moves from `.github/` to `.ai/`. `sync-ai.ps1` generates `.github/` and `.claude/` from it |
| Rule | `.github/` and `.claude/` must not point to each other; lint and CI check it. Exceptions are listed in ADR-0004 |
| Gates | Paths change in hooks, scripts, tests and workflows. A plan approved earlier stays rejected after its folder moved. Lint also fails when a hook configuration is missing or incomplete |
| Risk | A wrong hook path would block nothing: every hook is run with the exact command of both configurations |
| Rollback | Revert the commit |

## Approved

| Field       | Value                                                            |
| ----------- | ---------------------------------------------------------------- |
| Approved by | NORTH\phat.nguyentan11 |
| Timestamp   | 2026-12-31 04:04:31 UTC |
| Plan hash   | 484875be3cfbf02837052c7eafb690f6850bd52d39a4e5dd1bab89dfb27a8782 |
