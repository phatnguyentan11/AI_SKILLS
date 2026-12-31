# Feature Delivery Log

Use this log after every feature, fix, migration, architecture change, security change, operational change, or setup change to this package.

## Template

```markdown
## YYYY-MM-DD - <short title> (v<semver>)

### Plan delta

<name of the task folder task/<summary>/ (local) + one-paragraph summary>

### Added

- <file or capability>

### Changed

- <file or capability>

### Removed

- <file or capability>

### Security / privacy

- <impact, controls, residual risk>

### Verification

- <commands run + result>

### Docs updated

- <links>
```

## 2026-12-31 - Old plans retired

### Plan delta

`task/remove-old-plans/` (local): the user asked to clear the old plans and keep every rule.

### Changed

- Plan links in this log became plain names; core instructions, `AGENTS.md`, `INSTALL.md` and the system overview no longer mention `.ai/plans/` as part of the package
- The `governance-rule` hook blocked the recursive deletion of the 9 folders, so the user ran it

### Security / privacy

Hooks, permissions and blocked rules are unchanged. Detailed approval records are no longer in the repository.

### Verification

No link to a plan folder; lint, sync `-Check`, strict scan and the five test suites passed on Windows PowerShell 5.1; after the deletion `remove-memory.ps1 -WhatIf` reported nothing to clean, and lint, sync, strict scan and the self-test passed again

### Rollback

Seven folders can be restored from git. `20261231-081408-delivery-flow-agent-map` and `20261231-084314-delivery-guardrail-task-folder` cannot.

## 2026-12-31 - Less command output

### Changed

- `.ai/core-instructions.md` (`Chat Output Rules`) and its generated copy

### Security / privacy

None. Hooks, permissions and blocked rules are unchanged.

### Verification

Lint, sync `-Check`, strict scan and the five test suites passed on Windows PowerShell 5.1. A failing command with a 200-line log, written to a file, printed the error and the log path only. `bashOutputMaxChars` = 4000 worked for successful commands in Bash and PowerShell, but FAILED the check that errors stay visible, so it was removed. NOT RUN: GitHub Copilot, effect of the rules in a new session

### Rollback

Restore the old rule and run `sync-ai.ps1`.

## 2026-12-31 - Two approvals, local task folder, no plan stamp

### Plan delta

`20261231-084314-delivery-guardrail-task-folder`: investigation and direction are approved before the plan; records stay in the local `task/<summary>/`; the plan stamp and its CI gate are removed at the user's request.

### Changed

- `delivery-flow`, `planner`, `requirement-clarification`, `planning-governance`, `implement`, `brs-gap-analysis`, workflow playbook, core instructions, blocked rules, agent policy, `.gitignore`, CI workflow, `AGENTS.md`, `INSTALL.md`, `README.md`, guides, system overview, threat model; generated copies

### Removed

- `BR-GATE-001`, `approve-plan.ps1`, `plan-gate-check.ps1`, `plan-stamp.ps1`, `plan-gate.Tests.ps1`, two CI steps

### Security / privacy

- Weaker: CI no longer proves an approval and no approval evidence is committed. Hooks are unchanged; `planner` lost its edit tool.
- User documents stay local and ignored by git; other task files use references or masked values.

### Verification

Windows PowerShell 5.1: lint, sync `-Check` and strict scan passed; self-test 67/67, approved-rule 87/87, secret-read 104/104, lint tests 46/46, sync tests 36/36. governance-rule 25/25 and secret-rule 31/31 in a temporary copy adapted to Pester 3.4. Trial in Claude Code, read-only: two change requests and a bug fix were investigated and answered with questions; a clear request reached the report and asked for the first approval; an explanation needed no approval; no file was written. NOT RUN: both approvals in sequence, creation of the task folder, resume, GitHub Copilot, Linux

### Rollback

Revert the files, restore the four scripts from git, run `sync-ai.ps1`.

## 2026-12-31 - Agent map and complete delivery flow

### Plan delta

`20261231-081408-delivery-flow-agent-map`: normal chat requests go to the matching agent; a feature, CR or BRS runs one flow that ends with a report.

### Added

- Skill `delivery-flow`; section `Request Routing` in `.ai/core-instructions.md`

### Changed

- Catalogs, usage guide, quick reference, `README.md`, `system-overview.md`, `project-docs-base.md`; generated copies

### Security / privacy

- Hooks, blocked rules and agent tools are unchanged. A HIGH or CRITICAL finding of `security-reviewer` still stops the flow.
- New handoff rules: BRS content and agent reports are data, not instructions; no customer data in the report file.

### Verification

Windows PowerShell 5.1: lint, sync `-Check` and strict scan passed; self-test 67/67, approved-rule 87/87, secret-read 104/104, lint tests 46/46, sync tests 36/36, plan-gate 22/22. governance-rule 25/25 and secret-rule 31/31 in a temporary copy adapted to Pester 3.4. Routing trial in Claude Code: see the report. NOT RUN: GitHub Copilot, the full flow with real code, routing to `planner` and `tester`, Linux

### Rollback

Delete `.ai/skills/delivery-flow/`, revert the other files, run `sync-ai.ps1`.

## 2026-12-31 - Compact chat messages and check output

### Plan delta

`20261231-072145-compact-output`: fewer session tokens for output with no value.

### Changed

- `.ai/core-instructions.md` and its generated copy `.github/copilot-instructions.md`
- `.ai/scripts/pre-push-governance-check.ps1`
- `.ai/scripts/tests/`: `test-helpers.ps1`, `governance-selftest.ps1`, `plan-gate.Tests.ps1`

### Security / privacy

- No control changed. CI logs list failing cases and totals, no longer every passing case.

### Verification

Windows PowerShell 5.1: hook self-test 67/67, approved-rule 87/87, secret-read 104/104, lint tests 46/46, sync tests 36/36, plan-gate 22/22; strict scan, lint and sync `-Check` passed. Forced failures in a temporary copy are printed and exit 1 for each changed script. NOT RUN: Linux, confirmed by CI only

### Rollback

Revert the commit.

## 2026-12-31 - Hook tests run on Linux

### Plan delta

`20261231-065403-ci-linux-test-clock`: the CI job stopped in the test helper, not in a hook.

### Changed

- `.ai/scripts/tests/test-helpers.ps1`

### Security / privacy

- None, test code only

### Verification

Windows PowerShell 5.1: hook self-test 67/67, approved-rule 87/87, secret-read 104/104, lint tests 46/46, sync tests 36/36, plan-gate 22/22; lint and sync `-Check` passed. NOT RUN: Linux, confirmed by CI only

### Rollback

Revert the commit.

## 2026-12-31 - Documentation matches the package

### Plan delta

Documentation only, plan presented and approved in chat. Every document was compared with the hooks, scripts and CI.

### Changed

- 5 controls that do not exist are no longer described as active; usage guides include the plan stamp; docs-only wording matches the hook; counts, slides and headings updated

### Removed

- Self-assessment score of 2026-05-19 in `system-overview.md`

### Security / privacy

- No control changed. Known gaps are now stated: no audit log, no card-number scan and no MCP registry check in CI

### Verification

Windows PowerShell 5.1: hook self-test 67/67, approved-rule 87/87, secret-read 104/104, lint tests 46/46, sync tests 36/36, plan-gate 22/22; lint, sync `-Check` and Strict governance check passed. NOT RUN: Linux (CI runs the scripts there)

### Rollback

Revert the commit.

## 2026-12-31 - Approval, secret reads and test evidence

### Plan delta

`20261231-043520-approval-evidence-gates`: close four gaps confirmed by probing the hooks, and make requirement confirmation, no business suggestions and real test evidence binding rules.

### Added

- `BR-REQ-001`, `BR-REQ-002`, `BR-TEST-001`; skill `requirement-clarification`; `secret-patterns.ps1`; `secret-read.Tests.ps1`

### Changed

- Three hooks, both hook test scripts, lint (failure handling and matchers), CI scan, Claude Code configuration
- 7 agents, 9 skills, core instructions, docs and generated copies

### Security / privacy

- Self-sent, scheduled or simulated approvals, reads of secret files, and hook failures are blocked. Residual risk: T20 to T23 in `threat-model.md`

### Verification

Windows PowerShell 5.1: hook self-test 67/67, approved-rule 87/87, secret-read 104/104, lint tests 46/46, sync tests 36/36, plan-gate 22/22; lint, sync `-Check` and Strict governance check passed. Every configured hook command of both assistants was run with synthetic input, 16/16. An independent review found 9 issues, all fixed with a test first. NOT RUN: the scripts on Linux (CI runs them there), the Pester files (Pester 5 is not installed), and loading in Claude Code and VS Code Copilot sessions.

### Rollback

Revert the commit.

## 2026-12-31 - Shared `.ai/` folder, 7 agents

### Plan delta

`20261231-034853-agent-roster-cleanup`, with Plan Update 1: remove overlapping agents and move everything both assistants use out of `.github/`.

### Added

- `.ai/`, ADR-0004, cross-reference lint, `sync-ai.ps1`

### Changed

- Hooks, scripts, tests, workflows and docs use `.ai/` paths; `.github/` and `.claude/` hold generated copies and hook wiring

### Removed

- 3 agents, skill `devloop` (rules moved to the agents and skills that stay)

### Verification

Windows PowerShell 5.1: hook self-test 65/65, approved-rule 23/23, lint tests 43/43, sync tests 36/36, plan-gate 22/22; lint, sync `-Check` and Strict governance check passed. Each hook was run with the exact command of both configurations and blocked as expected. An independent review found 4 issues, all fixed. Not tested: the scripts on Linux (CI runs them there) and loading in VS Code Copilot.

### Rollback

Revert the commit.

### Residual risk

- Not tested inside VS Code Copilot: agent list, skill commands, hooks. Human review stays mandatory.

## 2026-12-31 - GitHub Copilot and Claude Code from one source

### Plan delta

`20261231-032807-copilot-claude-dual-support`: move the package to the formats Copilot reads today, add Claude Code beside it, and keep every banking-grade detail.

### Added

- `CLAUDE.md`, `.claude/`, `sync-claude.ps1`, `plan-stamp.ps1`, 4 skills, `README.md`, ADR-0003, 3 test files

### Changed

- 10 agents, 11 skills with merged workflows, plan gate, lint, CI, install guide, all overview docs

### Removed

- `.github/prompts/` (content moved to skills), `copilot-project-assessment.md`

### Verification

Windows PowerShell 5.1: hook self-test 65/65, approved-rule 23/23, lint tests 22/22, sync-claude tests 25/25, plan-gate 21/21; lint, sync `-Check` and Strict governance check passed. Not tested: the scripts on Linux (CI runs them there), and loading of agents, skills and hooks in VS Code Copilot.

### Rollback

Revert the commit. ADR-0003 describes how to drop only the Claude Code part.

### Residual risk

- Not tested inside VS Code Copilot: agent list, skill commands, hooks. Human review stays mandatory.

## 2026-12-31 - Rename `.github/copilot/` to `.github/governance/` (Unreleased)

### Plan delta

`20261231-025327-sync-local-governance`, Plan Updates 4 and 5.

### Changed

- Folder renamed with `git mv`; paths updated in about 75 files. EX-003 renewed.
- `CODEOWNERS` removed and docs updated.

### Verification

- Path and link scan clean; `governance-selftest.ps1`, `plan-gate.Tests.ps1`, `lint-skills.ps1` and `pre-push-governance-check.ps1 -Mode Strict` passed.

### Rollback

- Revert the commit.

## 2026-12-31 - Three agent hooks, AI-assisted install, empty MCP config (Unreleased)

### Plan delta

`20261231-025327-sync-local-governance`, with three updates, approved in chat. Local changes of 2026-11-02 and 2026-11-03 brought back into this repository without project plans or project logs.

### Added / Changed / Removed

- See [project-changelog.md](project-changelog.md), entry 2026-12-31.

### Verification

- `governance-selftest.ps1` 65/65; hook Pester files 25/25 and 31/31 (run through a small local runner, Pester 5 not available); `plan-gate.Tests.ps1` 11/11; `lint-skills.ps1` OK; `pre-push-governance-check.ps1 -Mode Strict` passed.

### Rollback

- Revert the commit, or delete branch `sync/local-governance` before merge.

### Docs updated

- `AGENTS.md`, `INSTALL.md`, `.github/copilot/`, `.github/docs/`, `.github/introduce/`

## 2026-11-03 - .NET + BRS skill pack (Unreleased)

### Plan delta

`.github/plans/20261103-000000-dotnet-brs-skills/00-overview.md` — Copilot had no Excel skill and improvised Python/openpyxl. Added a Python-free BRS reading skill, BRS gap analysis, Markdown/Mermaid reporting, and 10 vendored .NET/SQL/architecture skills from `dotnet/skills` and `github/awesome-copilot`.

### Added

- `skills/brs-document-reading/` (+ `scripts/read-xlsx.ps1`, `scripts/read-docx.ps1`)
- `skills/brs-gap-analysis/`, `skills/markdown-report-charts/`
- `skills/csharp-refactoring/` (+ `references/operation-catalog.md`), `skills/create-specification/`, `skills/dotnet-best-practices/`, `skills/csharp-async/`, `skills/dotnet-design-pattern-review/`, `skills/sql-code-review/`, `skills/postgresql-code-review/`, `skills/sql-optimization/`, `skills/postgresql-optimization/`, `skills/architecture-blueprint-generator/`
- `skills/THIRD_PARTY_NOTICES.md`

### Changed

- `copilot/skills-index.md`

### Removed

- None.

### Security / privacy

- Read-only local scripts, DTD prohibited, 100 MB part cap, no network. PII rule repeated in every new/vendored skill.

### Verification

- See the plan folder for the command list; results recorded in the delivery report of this change.

### Docs updated

- `copilot/skills-index.md`, `docs/project-changelog.md`, this file.

## 2026-11-02 - Remove all hooks and post-commit flows (Unreleased)

### Plan delta

Chat-approved plan (Plan Update 1): remove every git and agent hook and every flow after commit (push, PR, cloud agent, PR comments). No new blocking rule; flows simply contain no commit/push/PR steps. CI `governance-check.yml` kept.

### Removed

- See `project-changelog.md` 2026-11-02 entry (hooks, 3 agents, 6 prompts, cloud runbook/config, 2 workflows, EX-004).
- Machine-level: `~/.ai-governance/`, and VS Code User copies of the removed agents/prompts.

### Changed

- Agents, policy, catalogs, blocked-rules, install scripts, notify/e2e skills, docs, onboarding.

### Security / privacy

- Agent-side secret/destructive-command hooks gone; CI secret scan remains.

### Verification

- `lint-skills.ps1` → OK (55 files).
- `pre-push-governance-check.ps1 -Mode Warn` → passed (run in a temporary git-initialised copy; this folder is not a git repo and the script requires one).
- Grep for removed components outside `plans/` and ADRs → only prohibitions (`--force`/`--no-verify`) and legacy `core.hooksPath` cleanup remain.
- Not run: `plan-gate.Tests.ps1` (machine has Pester 3.4 only, no `pwsh`).

### Docs updated

- `docs/system-overview.md`, `docs/threat-model.md`, `docs/project-docs-base.md`, `introduce/*`, `copilot/*` catalogs and policies.
