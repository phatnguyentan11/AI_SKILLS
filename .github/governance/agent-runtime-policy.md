# Agent Runtime Policy

> **Numeric source of truth**: `.copilot-settings.json` at workspace root. Values in tables below are defaults; the settings file is the canonical reference.

Applies to every subagent declared in `.github/agents/*.agent.md` and every Copilot/Claude/Cursor task that consumes them.

## Defaults

| Field                | Default                                             | Override allowed?                                                                        |
| -------------------- | --------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `model`              | `inherit` (use parent session model)                | Yes, with security approval for `opus`/`gpt-5-pro`                                       |
| `tools`              | `Read, Grep, Glob` (read-only)                      | Yes, must enumerate explicitly                                                           |
| `permissionMode`     | `default`                                           | `plan` (read-only) and `acceptEdits` allowed; `bypassPermissions` BLOCKED                |
| `mcpServers`         | none                                                | Must reference IDs in `mcp-server-registry.md`; inline URL/command BLOCKED               |
| `memory`             | `project`                                           | `user` requires security review (cross-workspace bleed)                                  |
| `isolation`          | none (main worktree)                                | `worktree` REQUIRED for agents that touch PII paths, run migrations, or modify >10 files |
| `maxTurns`           | 20                                                  | Configurable per agent; orchestrator overall max 60                                      |
| `effort`             | `medium`                                            | `xhigh`/`max` require cost approval                                                      |

## Hooks

Configured in `.github/hooks/governance-hooks.json` (Copilot) and `.claude/settings.json` of the target project (Claude Code, see `INSTALL.md`). They apply to every agent; an agent file cannot opt out.

| Hook | Event | Blocks |
| --- | --- | --- |
| `approved-rule.ps1` | UserPromptSubmit, PreToolUse | File edits unless the latest user message is exactly `APPROVED`. Plan folders, Claude memory and temp files are always writable |
| `governance-rule.ps1` | PreToolUse | Destructive commands, force push, push to protected branches, `--no-verify`, permission bypass |
| `secret-rule.ps1` | PreToolUse | Private keys, tokens, inline credentials, Luhn-valid card numbers |

Limits: `approved-rule` checks edit tools, not files written through shell commands. Copilot lets the call proceed if a hook times out (30 s).

## Permission matrix

| Agent role         | Read | Edit/Write          | Bash                                                                                                                                    | MCP        | Network                        |
| ------------------ | ---- | ------------------- | --------------------------------------------------------------------------------------------------------------------------------------- | ---------- | ------------------------------ |
| researcher         | ✓    | —                   | —                                                                                                                                       | —          | —                              |
| system-analyst     | ✓    | —                   | ✓ (read-only commands)                                                                                                                  | —          | —                              |
| planner            | ✓    | —                   | —                                                                                                                                       | —          | —                              |
| research-architect | ✓    | —                   | —                                                                                                                                       | —          | WebFetch (allowlisted domains) |
| code-reviewer      | ✓    | —                   | ✓ (`git status/diff/log`, `pwsh -File .github/scripts/*`, `dotnet build/test/format`, lint)                                             | —          | —                              |
| security-reviewer  | ✓    | —                   | ✓ (read-only)                                                                                                                           | —          | —                              |
| debugger           | ✓    | ✓                   | ✓                                                                                                                                       | —          | —                              |
| tester             | ✓    | ✓ (test files only) | ✓                                                                                                                                       | playwright (if enabled) | localhost only                 |
| e2e-tester         | ✓    | —                   | ✓                                                                                                                                       | playwright (if enabled) | allowlisted test domains       |
| docs-manager       | ✓    | ✓ (docs only)       | —                                                                                                                                       | —          | — |

## Hard prohibitions

- `bypassPermissions` mode — BLOCKED everywhere.
- `--dangerously-skip-permissions` flag — BLOCKED.
- Subagent nesting (subagent spawning another subagent) — BLOCKED for all agents.
- Writing to `secrets/`, `.env*`, `*.pfx`, `*.key`, `customer-data/`, `migrations/` without explicit Edit-tool + human approval.
- Reading `.git/`, `.copilot/auth/`, OS keyring directly.
- `git push --force`, `git push --no-verify`, `--no-verify` of any kind.
- Branch creation matching `main`, `master`, `release/*`, `prod*`.
- **BR-IMPL-001** — Any implementation path starting edits when the user's last confirmation response contains updates or change requests — BLOCKED. Update plan and re-confirm first.
- **BR-IMPL-002** — Plan-driven implementation running without a verified existing plan folder under `.github/plans/` — BLOCKED.

## Audit

Every subagent invocation writes one JSONL record to `.artifacts/agent-audit.jsonl`:

```
{ "ts": "...", "agent": "...", "model": "...", "mcp": [...], "tools_used": [...], "turns": N, "exit": "..." }
```

## Review

Owner: Security + Architecture. Cadence: quarterly. Any change requires ADR.
