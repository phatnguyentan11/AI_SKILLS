# AGENTS.md

Open standard ([agents.md](https://agents.md/)) read by GitHub Copilot, Claude Code, Cursor, Codex CLI, and other agentic coding tools. Defaults below reduce redundant tool calls and enforce banking-grade gates.

## Project identity

- Repository purpose: standalone Copilot/AI-agent governance package for banking-grade engineering.
- Source-of-truth instruction file: `.github/copilot-instructions.md`.
- Blocked rules (highest priority): `.github/copilot/blocked-rules.md`.
- Plans (must approve before implement): `.github/plans/README.md`.
- Numeric settings (token limits, max turns, effort caps): `.copilot-settings.json` (root, same level as `.mcp.json`).

## Default behavior

- **Plan before edit (BR-PLAN-001).** For any feature/fix/migration/security/data/operational change, produce a plan first and wait for explicit human approval before writing code. Authoritative definition: `.github/copilot/blocked-rules.md` § BR-PLAN-001.
- **Reference-first.** Read existing instructions, agents, skills, prompts under `.github/` before creating new ones.
- **Component-first.** Search `.github/agents/`, `.github/skills/`, `.github/prompts/`, `.github/copilot/`, and target codebase for approved components before generating new helpers/wrappers/middleware.
- **No silent code.** Every change must declare: scope, affected files, security/privacy/data impact, risks, rollback, verification, docs impact.
- **No auto-merge.** Never merge PRs; never `git push --force`; never `--no-verify`.

## MCP defaults

- Allowed servers are registered in `.github/copilot/mcp-server-registry.md`. Do not configure servers outside the registry.
- Filesystem MCP: mount only `./docs`, `./specs`, `./samples`. Never the repo root or `.git/`.
- Playwright MCP: always `--isolated`; always pass `--allowed-origins`; artifacts to `.artifacts/e2e/`.

## Agent defaults

- Subagent runtime policy: `.github/copilot/agent-runtime-policy.md`.
- Persona catalog: `.github/copilot/agent-catalog.md`.
- Required hooks for any `Edit`/`Write`/`Bash` agent: see `.github/hooks/` and `.github/copilot/agent-runtime-policy.md`.

## Skill defaults

- Skill index: `.github/copilot/skills-index.md`.
- Use Anthropic Agent Skills 3-level progressive disclosure. Body of each `SKILL.md` should stay ≤5k tokens; move long checklists/templates into `reference/`; move deterministic operations into `scripts/`.
- Skills must not fetch external URLs from `scripts/`.

## Prompt defaults

- Prompt catalog: `.github/copilot/prompt-catalog.md`.
- For end-to-end requirement→PR loop, use **Planner agent** (create plan) then **Implementer PR agent** (implement + open PR).

## Verification commands (Windows / PowerShell)

```powershell
powershell -File .github/scripts/pre-push-governance-check.ps1
powershell -File .github/scripts/lint-skills.ps1
powershell -File .github/skills/mcp-integration-governance/scripts/verify-mcp.ps1
```

## Forbidden

See `.github/copilot/blocked-rules.md`. Highlights:

- No `Newtonsoft.Json`, no parallel DI/config/logging/serializer patterns.
- No PAN/CVV/PIN/OTP/password/token/account-id/customer-id in code, logs, prompts, tests, screenshots, commits.
- No `--allow-unrestricted-file-access` on any MCP server.
- No `bypassPermissions` agent mode.
- No production data anywhere.

## Docs base

After every change: update `.github/docs/project-changelog.md` and `.github/docs/feature-delivery-log.md`.
