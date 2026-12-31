---
status: Accepted
date: 2026-05-19
deciders: User (project owner), Security, Architecture
supersedes: —
---

# ADR-0001: Adopt MCP + Anthropic Agent Skills + GitHub Copilot Cloud Agent

> **Update 2026-12-31:** the Cloud Agent flow, the default MCP servers and their verification script were removed from the package. The skills decision still applies. The rest is kept as history.

## Context

The `.github/` package is a standalone, banking-grade Copilot governance toolkit (instructions, prompts, agents, skills, hooks, scripts, docs). As of 2026-05-19 the AI coding-agent ecosystem has converged on three open or de-facto standards that fundamentally change how Copilot/Claude/Cursor work:

1. **Model Context Protocol (MCP) spec 2025-11-25** — JSON-RPC tool runtime, official Registry at registry.modelcontextprotocol.io.
2. **Anthropic Agent Skills** (open standard 2025-12-18 at agentskills.io) — 3-level progressive disclosure (YAML metadata ~100 tokens + `SKILL.md` body ≤5k + bundled `reference/` and `scripts/`).
3. **GitHub Copilot Cloud Agent** (GA May 2026) — task → ephemeral Actions VM → PR; honors `.github/copilot-instructions.md`, `AGENTS.md`, custom agents, skills, hooks, MCP.

Without adopting these, this package can describe governance but cannot enforce it at runtime.

## Decision

Adopt all three, with the following hard constraints:

- **Banking-grade gates win**: `.github/governance/blocked-rules.md` remains the single source of truth and is expanded to cover MCP/Skills/Cloud Agent.
- **Least privilege**: every MCP server is registered in `.github/governance/mcp-server-registry.md` with scope, transport, auth, data class, and approval owner.
- **No long-lived secrets**: tokens via OS keychain (dev) or GitHub Encrypted Secrets + OIDC (CI).
- **No auto-merge**: human review + CODEOWNERS + branch protection required for every PR.
- **Portable agent metadata**: agents/skills follow a subset compatible with Copilot Cloud Agent **and** Claude Code subagents.
- **Plan-only by default**: subagents with `Edit`/`Write`/`Bash` permission require `hooks.PreToolUse` and `PostToolUse`.
- **MCP Gateway** (see ADR-0002) is the long-term security boundary; direct client→server is acceptable only in dev/local.

## Alternatives considered

| Option                                     | Rejected because                                                                       |
| ------------------------------------------ | -------------------------------------------------------------------------------------- |
| Status quo (instructions only, no runtime) | Cannot run E2E, cannot attach screenshots automatically                                |
| Build proprietary skill format             | Loses portability across Copilot/Claude/Cursor; agentskills.io is now an open standard |
| Devin / Cognition only                     | Vendor lock-in; bank already on GitHub Enterprise + Copilot                            |
| Self-host all MCP servers from day 1       | Slows pilot; phase in Playwright/Filesystem first, Gateway later                       |

## Consequences

**Positive**

- Same `.github/` works in VS Code Copilot, Claude Code, Cursor, and Copilot Cloud Agent.
- Token cost drops via progressive disclosure (skill body loads on trigger, not always).
- Auditable: every MCP call, every hook fire, every Cloud Agent task logged.

**Negative / cost**

- Additional review surface (MCP servers, hooks, skill scripts).
- Cloud Agent premium requests + GitHub Actions minutes budget.
- Operational dependency on MCP Gateway once deployed (see ADR-0002).

## Compliance impact

- Update `blocked-rules.md` with new rule families: `mcp.*`, `cloud_agent.*`, `skill.*`.
- Update `copilot-architecture.md` to add MCP Toolbelt + Cloud Agent runtime layers.
- Add threat model coverage for: prompt injection via Excel/external sources, tool poisoning via skills, MCP impersonation, ephemeral VM data exfil, autofix-review-comment replay.

## Rollback

- Disable Cloud Agent workflows (`*.yml` → `*.yml.disabled`).
- Remove `.vscode/mcp.json`, `.mcp.json` to detach MCP clients.
- Keep skills/agents/prompts (read-only Markdown — no runtime impact).
- Revert `blocked-rules.md` via git.

## References

- MCP spec 2025-11-25, registry.modelcontextprotocol.io
- agentskills.io (Anthropic Agent Skills open standard, 2025-12-18)
- GitHub Copilot Cloud Agent GA announcement, May 2026
- Playwright MCP v0.0.75 security model
