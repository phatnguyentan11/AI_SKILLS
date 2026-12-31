# AGENTS.md

Open standard ([agents.md](https://agents.md/)) read by GitHub Copilot, Claude Code, Cursor, Codex CLI, and other agentic coding tools. Defaults below reduce redundant tool calls and enforce banking-grade gates.

## Project identity

- Repository purpose: governance package for banking-grade engineering with GitHub Copilot and Claude Code.
- `.github/` is the only place to edit. `.claude/rules`, `.claude/agents` and `.claude/skills` are generated: change the source, then run `.github/scripts/sync-claude.ps1`.
- Source-of-truth instruction file: `.github/copilot-instructions.md`.
- Install or upgrade: `INSTALL.md` (the user asks an AI agent to do it).
- Blocked rules (highest priority): `.github/governance/blocked-rules.md`.
- Plans (must approve before implement): `.github/plans/` (format: `.github/agents/planner.agent.md`).
- Numeric settings (token limits, max turns, effort caps): `.copilot-settings.json` (root, same level as `.mcp.json`).

## Default behavior

- **Plan before edit (BR-PLAN-001).** For any feature/fix/migration/security/data/operational change, produce a plan first and wait for explicit human approval before writing code. Authoritative definition: `.github/governance/blocked-rules.md` § BR-PLAN-001.
- **Reference-first.** Read existing instructions, agents and skills under `.github/` before creating new ones.
- **Component-first.** Search `.github/agents/`, `.github/skills/`, `.github/governance/`, and target codebase for approved components before generating new helpers/wrappers/middleware.
- **No silent code.** Every change must declare: scope, affected files, security/privacy/data impact, risks, rollback, verification, docs impact.
- **No auto-merge.** Never merge PRs; never `git push --force`; never `--no-verify`.

## MCP defaults

- `.mcp.json` and `.vscode/mcp.json` are empty on purpose: the agent uses its built-in tools and the servers the user enabled in their own client.
- To add a project server, register it first in `.github/governance/mcp-server-registry.md`.

## Agent defaults

- Subagent runtime policy: `.github/governance/agent-runtime-policy.md`.
- Persona catalog: `.github/governance/agent-catalog.md`.
- Every agent declares `tools` in its YAML header. Without it the client grants every tool.
- Running Copilot and Claude Code at the same time: give each its own git worktree so they do not overwrite each other.
- Hooks in `.github/hooks/` run on every tool call: `approved-rule` (edits only after `APPROVED`), `governance-rule` (dangerous commands), `secret-rule` (secrets, card numbers). Never work around a block; report it.

## Skill defaults

- Skill index: `.github/governance/skills-index.md`.
- Use Anthropic Agent Skills 3-level progressive disclosure. Body of each `SKILL.md` should stay ≤5k tokens; move long checklists/templates into `references/`; move deterministic operations into `scripts/`.
- Skills must not fetch external URLs from `scripts/`.

## Command defaults

- Skills are the slash commands. Former prompt names: `.github/governance/prompt-catalog.md`.
- For end-to-end delivery, use **Planner agent** (create plan) then `/implement` or `/devloop`.

## Verification commands (Windows / PowerShell)

```powershell
powershell -File .github/scripts/pre-push-governance-check.ps1
powershell -File .github/scripts/lint-skills.ps1
powershell -File .github/scripts/sync-claude.ps1 -Check
powershell -File .github/scripts/tests/governance-selftest.ps1
```

## Forbidden

See `.github/governance/blocked-rules.md`. Highlights:

- No `Newtonsoft.Json`, no parallel DI/config/logging/serializer patterns.
- No PAN/CVV/PIN/OTP/password/token/account-id/customer-id in code, logs, prompts, tests, screenshots, commits.
- No `--allow-unrestricted-file-access` on any MCP server.
- No `bypassPermissions` agent mode.
- No production data anywhere.

## Docs base

After every change: update `.github/docs/project-changelog.md` and `.github/docs/feature-delivery-log.md`.
