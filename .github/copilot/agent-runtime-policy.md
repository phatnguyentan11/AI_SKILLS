# Agent Runtime Policy

> **Numeric source of truth**: `.copilot-settings.json` at workspace root. Values in tables below are defaults; the settings file is the canonical reference.

Applies to every subagent declared in `.github/agents/*.agent.md` and every Copilot/Claude/Cursor/Cloud Agent task that consumes them.

## Defaults

| Field                | Default                                             | Override allowed?                                                                        |
| -------------------- | --------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `model`              | `inherit` (use parent session model)                | Yes, with security approval for `opus`/`gpt-5-pro`                                       |
| `tools`              | `Read, Grep, Glob` (read-only)                      | Yes, must enumerate explicitly                                                           |
| `permissionMode`     | `default`                                           | `plan` (read-only) and `acceptEdits` (with hooks) allowed; `bypassPermissions` BLOCKED   |
| `mcpServers`         | none                                                | Must reference IDs in `mcp-server-registry.md`; inline URL/command BLOCKED               |
| `hooks.PreToolUse`   | required if `Bash`/`Edit`/`Write` in tools          | Cannot be removed                                                                        |
| `hooks.PostToolUse`  | required if `Edit`/`Write` in tools (lint + format) | Cannot be removed                                                                        |
| `hooks.SubagentStop` | required for any agent that commits/pushes          | Cannot be removed                                                                        |
| `memory`             | `project`                                           | `user` requires security review (cross-workspace bleed)                                  |
| `isolation`          | none (main worktree)                                | `worktree` REQUIRED for agents that touch PII paths, run migrations, or modify >10 files |
| `maxTurns`           | 20                                                  | Configurable per agent; orchestrator overall max 60                                      |
| `effort`             | `medium`                                            | `xhigh`/`max` require cost approval                                                      |

## Permission matrix

| Agent role         | Read | Edit/Write          | Bash                                                                                                                                    | MCP        | Network                        |
| ------------------ | ---- | ------------------- | --------------------------------------------------------------------------------------------------------------------------------------- | ---------- | ------------------------------ |
| researcher         | ✓    | —                   | —                                                                                                                                       | filesystem | —                              |
| system-analyst     | ✓    | —                   | ✓ (read-only commands)                                                                                                                  | filesystem | —                              |
| planner            | ✓    | —                   | —                                                                                                                                       | filesystem | —                              |
| research-architect | ✓    | —                   | —                                                                                                                                       | —          | WebFetch (allowlisted domains) |
| code-reviewer      | ✓    | —                   | ✓ (`git status/diff/log/add/commit/push`, `gh pr view/create/status`, `pwsh -File .github/scripts/*`, `dotnet build/test/format`, lint) | —          | —                              |
| implementer-pr     | ✓    | ✓                   | ✓ (`git worktree add/remove`, `git add/commit/push`, `gh pr create`, `pwsh -File .github/scripts/*`, `dotnet build/test/format`, lint)  | filesystem | —                              |
| security-reviewer  | ✓    | —                   | ✓ (read-only)                                                                                                                           | —          | —                              |
| debugger           | ✓    | ✓                   | ✓                                                                                                                                       | filesystem | —                              |
| tester             | ✓    | ✓ (test files only) | ✓                                                                                                                                       | playwright | localhost only                 |
| e2e-tester         | ✓    | —                   | ✓                                                                                                                                       | playwright | allowlisted test domains       |
| docs-manager       | ✓    | ✓ (docs only)       | —                                                                                                                                       | filesystem | — |

## Hard prohibitions

- `bypassPermissions` mode — BLOCKED everywhere.
- `--dangerously-skip-permissions` flag — BLOCKED.
- Subagent nesting (subagent spawning another subagent) — BLOCKED for all agents.
- Writing to `secrets/`, `.env*`, `*.pfx`, `*.key`, `customer-data/`, `migrations/` without explicit Edit-tool + human approval.
- Reading `.git/`, `.copilot/auth/`, OS keyring directly.
- `git push --force`, `git push --no-verify`, `--no-verify` of any kind.
- Branch creation matching `main`, `master`, `release/*`, `prod*`.
- **BR-IMPL-001** — `implementer-pr` (and any implementation path) starting edits when the user's last confirmation response contains updates or change requests — BLOCKED. Update plan and re-confirm first.
- **BR-IMPL-002** — `implementer-pr` running without a verified existing plan folder under `.github/plans/` — BLOCKED.

## Audit

Every subagent invocation writes one JSONL record to `.artifacts/agent-audit.jsonl`:

```
{ "ts": "...", "agent": "...", "model": "...", "mcp": [...], "tools_used": [...], "turns": N, "hooks_fired": [...], "exit": "..." }
```

Cloud Agent runs additionally forward to GitHub Org audit log → SIEM.

## Review

Owner: Security + Architecture. Cadence: quarterly. Any change requires ADR.
