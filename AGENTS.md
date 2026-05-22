# AGENTS.md

Open standard ([agents.md](https://agents.md/)) read by GitHub Copilot, Claude Code, Cursor, Codex CLI, and other agentic coding tools. Defaults below reduce redundant tool calls and enforce banking-grade gates.

## Project identity

- Repository purpose: standalone Copilot/AI-agent governance package for banking-grade engineering.
- Source-of-truth instruction file: `.github/copilot-instructions.md` (GitHub Copilot) **and** `.claude/CLAUDE.md` (Claude Code).
- Blocked rules (highest priority): `.github/copilot/blocked-rules.md`.
- Plans (must approve before implement): `.github/plans/README.md`.
- Shared MCP config: `.mcp.json` (root) — consumed by both Claude Code and GitHub Copilot agents.

## Instruction file routing

| Agent runtime      | Primary instructions              | Secondary                         |
| ------------------ | --------------------------------- | --------------------------------- |
| Claude Code        | `.claude/CLAUDE.md`               | `AGENTS.md`                       |
| GitHub Copilot     | `.github/copilot-instructions.md` | `AGENTS.md`                       |
| Cursor / Codex CLI | `AGENTS.md`                       | `.github/copilot-instructions.md` |

## Default behavior

- **Plan before edit.** For any feature/fix/migration/security/data/operational change, produce a plan first and wait for explicit human approval before writing code.
- **Reference-first.** Read existing instructions, agents, skills, prompts under `.github/` **and** `.claude/` before creating new ones.
- **Component-first.** Search `.github/agents/`, `.github/skills/`, `.github/prompts/`, `.github/copilot/`, `.claude/agents/`, `.claude/commands/`, and target codebase for approved components before generating new helpers/wrappers/middleware.
- **No silent code.** Every change must declare: scope, affected files, security/privacy/data impact, risks, rollback, verification, docs impact.
- **No auto-merge.** Never merge PRs; never `git push --force`; never `--no-verify`.

## MCP defaults

- **Shared config:** `.mcp.json` at repo root is the single source of truth for MCP servers, read by both Claude Code and GitHub Copilot agents.
- Allowed servers are also registered in `.github/copilot/mcp-server-registry.md`. Do not add servers outside the registry without updating both files.
- Filesystem MCP: mount only `./docs`, `./specs`, `./samples`. Never the repo root, `.git/`, `.claude/`, or `.github/`.
- Playwright MCP: always `--isolated`; always pass `--allowed-origins`; artifacts to `.artifacts/e2e/`.

## Agent defaults

- Subagent runtime policy: `.github/copilot/agent-runtime-policy.md`.
- Persona catalog: `.github/copilot/agent-catalog.md`.
- Claude Code custom agents/commands: `.claude/agents/` and `.claude/commands/`.
- Required hooks for any `Edit`/`Write`/`Bash` agent: see `.github/hooks/` and `.github/copilot/agent-runtime-policy.md`.

## Skill defaults

- Skill index: `.github/copilot/skills-index.md` (Copilot) and `.claude/` (Claude Code Agent Skills).
- Use Anthropic Agent Skills 3-level progressive disclosure. Body of each `SKILL.md` should stay ≤5k tokens; move long checklists/templates into `reference/`; move deterministic operations into `scripts/`.
- Skills must not fetch external URLs from `scripts/`.

## Prompt defaults

- Prompt catalog: `.github/copilot/prompt-catalog.md`.
- Claude Code slash commands: `.claude/commands/`.
- For end-to-end requirement→PR loop, use `.github/prompts/chat-to-pr.prompt.md`.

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
