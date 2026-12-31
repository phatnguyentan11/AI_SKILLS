# Project Changelog

Semver changelog for this standalone governance package for GitHub Copilot and Claude Code (source in `.ai/`). Update on every release-worthy change (feature, fix, security, breaking config).

## Template

```markdown
## [vX.Y.Z] YYYY-MM-DD - <short title>

### Added

### Changed

### Removed

### Security / privacy

### Residual risk
```

## [Unreleased] 2026-12-31 - Compact chat messages and check output

### Added

- `Chat Output Rules` in `.ai/core-instructions.md`: 1-3 informative lines per step, no raw output; errors, risks, approvals and test evidence stay complete.

### Changed

- The governance scan and the plain PowerShell tests print failures and the total only. `-Verbose` lists every step and passing case. Checks and exit codes are unchanged.

### Fixed

- The summary of `plan-gate.Tests.ps1` is readable in Windows PowerShell 5.1.

## [Unreleased] 2026-12-31 - Hook tests run on Linux

### Fixed

- `test-helpers.ps1` measures hook time with its own clock. Reading the start time of a finished process fails on Linux and stopped the CI job.

## [Unreleased] 2026-12-31 - Documentation matches the package

### Changed

- Controls that do not exist are no longer described as active: audit log, card-number scan in CI, MCP registry check in CI, automatic revocation of MCP entries, thresholds read from `.ai/settings.json`.
- Usage guides include the plan stamp before a pull request, the project's own tests, and the right PowerShell version.
- Docs-only edits: no formal plan, but `APPROVED` is still needed because the hook blocks every edit.
- The .NET and SQL skills state their assumption: .NET 8 with Dapper.
- Slides, counts (35 skills) and headings updated for both assistants.

### Removed

- Self-assessment score of 2026-05-19 in `system-overview.md`.

### Residual risk

- The gaps above are now documented, not closed.

## [Unreleased] 2026-12-31 - Approval, secret reads and test evidence

### Added

- `BR-REQ-001` (ask and restate until confirmed), `BR-REQ-002` (no business suggestions), `BR-TEST-001` (no test conclusion without a real run); applied in all 7 agents and 9 skills.
- Skill `requirement-clarification`.
- `.ai/scripts/secret-patterns.ps1`: token formats shared by the hook and CI, now with GitHub fine-grained, GitLab, Anthropic, OpenAI, Google, Stripe, npm and temporary AWS keys.
- `secret-read.Tests.ps1`; lint rule for `onFailure`.

### Changed

- `secret-rule` also checks read tools. `approved-rule` also checks shell, agent, message and schedule tools.
- Hooks block on their own failure and on unreadable or empty input. Claude Code 2.1.295 or later is needed for `onFailure`.
- Plans no longer carry `Max attempts`: fix rounds have no limit.

### Security / privacy

- The assistant cannot send, schedule or simulate `APPROVED`, and cannot read `.env*` (except `.env.example`), private keys, `~/.ssh` or `~/.aws`.

### Residual risk

- See T20 to T23 in `threat-model.md`.

## [Unreleased] 2026-12-31 - Shared `.ai/` folder, 7 agents

### Added

- Lint rule: files for Copilot and files for Claude Code must not point to each other.
- `sync-ai.ps1 -Target`, so a project can install one assistant only.

### Changed

- **Breaking path change:** everything shared moved from `.github/` to `.ai/` (instructions, agents, skills, governance, docs, plans, introduce, hook scripts, scripts). `copilot-instructions.md` is generated from `.ai/core-instructions.md`; `.copilot-settings.json` is now `.ai/settings.json`. See ADR-0004 and the upgrade step in `INSTALL.md`.
- `sync-claude.ps1` is now `sync-ai.ps1` and generates both `.github/` and `.claude/`.
- `implement` also covers the former `devloop` steps; `e2e-evidence` also runs the tests.

### Removed

- Agents `researcher`, `docs-manager`, `e2e-tester` and skill `devloop`. Replacements: `agent-catalog.md`, `prompt-catalog.md`. Their rules moved with them.

### Security / privacy

- The plan gate rejects an old approval whose folder was moved from `.github/plans/` to `.ai/plans/`.
- Lint fails when a hook configuration is missing, switched off, or does not run all three hooks.
- Fewer agents hold edit and command rights.

### Residual risk

- Installed copies in other projects keep the old layout until they are upgraded.

## [Unreleased] 2026-12-31 - GitHub Copilot and Claude Code from one source

### Added

- Claude Code support: `CLAUDE.md`, `.claude/settings.json`, and `sync-claude.ps1`, which generates `.claude/rules`, `.claude/agents` and `.claude/skills` from `.github/`. CI fails when they differ. See ADR-0003.
- Skills `implement`, `devloop`, `azure-devops-intake`, `db-schema-context`; root `README.md`; tests for lint, sync and `approved-rule`.

### Changed

- **Breaking:** the 22 prompt files are now skills, because Copilot no longer loads `*.prompt.md`. Commands were renamed, for example `/plan` to `/planning-governance`. Map: `.github/governance/prompt-catalog.md`.
- **Breaking path change:** playbooks, references, MCP gateway policy, connector template and the ASP.NET guides moved into the `references/` folder of their skill. The agent template moved to `.github/governance/templates/`.
- The full banking policy is part of `banking-grade-engineering.instructions.md`, which applies to every file.
- ASP.NET guides apply only when the target project already uses that style; controller-service-repository stays the default.
- `introduce/01-system-overview.md` and `copilot-architecture.md` merged into `docs/system-overview.md`; `docs/README.md` into `project-docs-base.md`.
- Global install path for Copilot is `~/.copilot/`, no longer the VS Code profile folder.

### Removed

- `copilot-project-assessment.md` (self-assessment).

### Security / privacy

- Agent tools are declared in YAML and enforced by the client. Before, the limits were only text and every agent had every tool.
- The plan gate accepts only a plan stamped for the same pull request and unchanged since approval. Hook and settings files (`.json`) now need a plan too. In CI it had received the file list wrongly and only warned; it now blocks pull requests.

### Residual risk

- Agents with a command tool can write files through the shell. Phase files of a plan are not hashed. Loading in VS Code Copilot was not tested.

## [Unreleased] 2026-12-31 - Rename `.github/copilot/` to `.github/governance/`

### Changed

- **Breaking path change:** `.github/copilot/` is now `.github/governance/`, in scripts, workflow, agents, skills, prompts and docs. Entries below keep the old path. `.github/copilot-instructions.md` is unchanged.
- Exception EX-003 (Teams/Discord notify) renewed until 2027-06-30; it had expired on 2026-11-19.

### Removed

- `CODEOWNERS` (single maintainer, placeholder reviewers); docs updated.

### Residual risk

- No mandatory reviewer for hooks, rules or workflows; the owner reviews the diff.
- Projects installed earlier still use the old folder; upgrade steps are in `INSTALL.md`.

## [Unreleased] 2026-12-31 - Three agent hooks, AI-assisted install, empty MCP config

### Added

- `.github/hooks/`: `approved-rule.ps1` (new), `governance-rule.ps1` (was `validate-command.ps1`), `secret-rule.ps1` (was `secret-scan-hook.ps1`), wired by `governance-hooks.json`.
- `INSTALL.md`: prompts to have an AI agent install, upgrade or remove the package; hook settings for Claude Code.
- Hook self-test in CI (`governance-selftest.ps1`).

### Changed

- `.mcp.json` and `.vscode/mcp.json` are empty; no default server in the registry.
- Project-specific names in the .NET/BRS skills replaced by generic ones.
- Docs updated for the points above.

### Fixed

- `secret-rule`: the previous script failed on Windows PowerShell 5.1 (it assigned the automatic variable `$input`) and never blocked anything there. RSA/OPENSSH/EC private keys and nested edits are now detected, also in `pre-push-governance-check.ps1` for private keys.
- `governance-rule`: now blocks `git push origin <branch> --force`, `Remove-Item -Recurse -Force`, `git commit --amend` and pushes to protected branches.

### Removed

- Install scripts: `install.ps1`, `install-global.ps1`, `install-local.ps1`, `setup.ps1`, `setup-complete.md`.
- `verify-mcp.ps1`, `mcp-setup-guide.md`, `/mcp-bootstrap`, `audit-export.ps1`, `audit-forward.yml`, exceptions EX-001 and EX-002.

### Security / privacy

- Unapproved edits, dangerous commands and secrets are blocked before the tool runs.

### Residual risk

- `approved-rule` does not cover files written through shell commands. Copilot lets a call proceed if a hook times out.
- The hooks were tested by piping hook input; the Copilot wiring still needs a check in VS Code.

## [Unreleased] 2026-11-03 - .NET + BRS skill pack (no-Python document reading)

### Added

- `skills/brs-document-reading/` with `scripts/read-xlsx.ps1` and `scripts/read-docx.ps1`: read `.xlsx`/`.xlsm` (TSV per sheet + `_index.md`) and `.docx`/`.docm` (Markdown) using built-in .NET `System.IO.Compression` + XML. No Python, no module install, no network.
- `skills/brs-gap-analysis/`: BRS/CR vs source traceability (Done / Partial / Missing / Unclear) with `<sheet>!R<row>` and `file:line` evidence.
- `skills/markdown-report-charts/`: report skeleton + Mermaid chart/diagram patterns.
- Vendored (MIT, pinned commit, local-overrides block): `csharp-refactoring` from `dotnet/skills@95e7d0c`; `create-specification`, `dotnet-best-practices`, `csharp-async`, `dotnet-design-pattern-review`, `sql-code-review`, `postgresql-code-review`, `sql-optimization`, `postgresql-optimization`, `architecture-blueprint-generator` from `github/awesome-copilot@e2306b6`.
- `skills/THIRD_PARTY_NOTICES.md` (provenance + MIT texts).

### Changed

- `copilot/skills-index.md`: new rows, "Vendored .NET Skills" section, rejected candidates with reasons, retrieval keywords.

### Security / privacy

- Scripts are read-only, parse XML with DTD prohibited, cap each zip part at 100 MB, perform no outbound HTTP (BR-SKILL-001 not triggered).
- Skills forbid copying customer data from BRS sample sheets into reports.

### Residual risk

- Script output does not include merged-cell spans, colors, comments, images, or native charts; dates remain Excel serials.
- Vendored upstream text assumes patterns not used here; mitigated by the local-overrides block, not by editing upstream text.

## [Unreleased] 2026-11-02 - Remove all hooks and post-commit flows

### Removed

- `.github/hooks/` (git `pre-commit`/`pre-push` and agent hooks `validate-command`, `secret-scan-hook`, `post-tool-use-lint`, `subagent-stop-review`, `session-start-check`, `.hook-hashes.sha256`).
- `scripts/install-hooks.ps1`, `scripts/format-staged-files.ps1`, hook tests (`validate-command.Tests.ps1`, `secret-scan-hook.Tests.ps1`, `governance-selftest.ps1`).
- Agents `git-manager`, `implementer-pr`, `cloud-orchestrator`; prompts `/git`, `/chat-to-pr`, `/auto-loop`, `/loop-health`, `/autofix-review-comments`, `/pr-evidence`.
- `copilot/how-to-trigger-auto-loop.md`, `copilot/cloud-agent-config.yml`, `skills/cloud-agent-runbook/`, `skills/e2e-evidence/scripts/attach-to-pr.ps1` + PR comment template.
- Workflows `copilot-cloud-agent.yml`, `e2e-evidence-attach.yml`.
- Exception `EX-004` (validate-command outbound ping).

### Changed

- Flows end after implement → review → test → docs → report; no flow step covers commit, push, branch, worktree or PR.
- Agents: `hooks:` runtime metadata removed; `code-reviewer` Bash allowlist reduced to `git status/diff/log`; planner hands off to `/implement`.
- `BR-GATE-001` enforced by CI `governance-check.yml` only; `BR-IMPL-*` no longer reference `implementer-pr`.
- `install-global.ps1` / `install-local.ps1` no longer install git hooks; uninstall still unsets a legacy `core.hooksPath`.
- `e2e-evidence` skill is local-only (no PR comment upload); notify skills no longer tied to `implementer-pr`.
- Docs and onboarding (`docs/`, `introduce/`, catalogs, `AGENTS.md`, CODEOWNERS, PR template) updated.

### Security / privacy

- No PreToolUse destructive-command or secret block for agents any more. Secret scan remains in CI `governance-check.yml`.

### Residual risk

- Whether AI commits depends only on what the user asks; nothing blocks it.
