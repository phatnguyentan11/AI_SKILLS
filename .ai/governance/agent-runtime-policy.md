# Agent Runtime Policy

> **Numeric reference**: `.ai/settings.json`. The assistant reads it as guidance; no script or client reads it. Only `maxTurns` in an agent file takes effect, and only in Claude Code.

Applies to every subagent declared in `.ai/agents/*.agent.md` and every Copilot/Claude/Cursor task that consumes them.

## What the client enforces

| Setting | GitHub Copilot | Claude Code |
| --- | --- | --- |
| `tools` | `read, search` (read-only) | Yes, must be listed in YAML; omitting it grants every tool and fails lint |
| `maxTurns` | Policy only | Generated from `- maxTurns: N` in the agent file |
| `permissionMode`, `isolation`, `memory`, `effort` | Policy only | Policy only; not generated |
| Path and command limits | Policy text plus the three hooks | Policy text plus the three hooks |

"Policy only" means the agent is told to follow it and a human checks it.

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

Configured in `.github/hooks/governance-hooks.json` (Copilot) and `.claude/settings.json` (Claude Code). They apply to every agent; an agent file cannot opt out.

| Hook | Event | Blocks |
| --- | --- | --- |
| `approved-rule.ps1` | UserPromptSubmit, PreToolUse | File edits unless the latest user message is exactly `APPROVED`. Plan folders, Claude memory and temp files are always writable. Also blocks sending or scheduling `APPROVED`, starting another assistant with it, and touching the approval record or hook from a command |
| `governance-rule.ps1` | PreToolUse | Destructive commands, force push, push to protected branches, `--no-verify`, permission bypass |
| `secret-rule.ps1` | PreToolUse | Private keys, tokens, inline credentials, Luhn-valid card numbers; reading `.env*` (except `.env.example`), private keys, `~/.ssh`, `~/.aws`. Token formats: `.ai/scripts/secret-patterns.ps1`, shared with the CI scan |

A hook that fails or cannot read its input blocks. Claude Code needs `"onFailure": "block"` for this (2.1.295 or later; checked by lint); Copilot denies the call by itself.

Limits: the prompt hook gets no field that says who sent a prompt, so an `APPROVED` sent from outside this project is not recognised. `secret-rule` does not see files opened by a script or by a search over a whole folder. `approved-rule` checks edit tools, not files written through shell commands. Copilot lets the call proceed if a hook times out (30 s). Copilot CLI reads both files and runs each hook twice; the result is the same.

## Permission matrix

| Agent role | Read | Edit/Write | Commands | MCP | Network |
| --- | --- | --- | --- | --- | --- |
| system-analyst | ✓ | — | — | — | — |
| planner | ✓ | — | — | — | — |
| research-architect | ✓ | — | — | — | Allowlisted domains |
| code-reviewer | ✓ | — | ✓ (`git status/diff/log`, `powershell -File .ai/scripts/*`, `dotnet build/test/format`, lint) | — | — |
| security-reviewer | ✓ | — | — | — | — |
| debugger | ✓ | ✓ | ✓ | — | — |
| tester | ✓ | ✓ (test files only) | ✓ | — | localhost only |

The client enforces the columns. The limits in brackets are policy: an agent that can run commands can still write files through the shell, so review its diff.

## Hard prohibitions

- `bypassPermissions` mode — BLOCKED everywhere.
- `--dangerously-skip-permissions` flag — BLOCKED.
- Subagent nesting (subagent spawning another subagent) — BLOCKED for all agents.
- Writing to `secrets/`, `.env*`, `*.pfx`, `*.key`, `customer-data/`, `migrations/` without explicit Edit-tool + human approval.
- Reading `.git/`, `.copilot/auth/`, OS keyring directly.
- `git push --force`, `git push --no-verify`, `--no-verify` of any kind.
- Branch creation matching `main`, `master`, `release/*`, `prod*`.
- **BR-IMPL-001** — Any implementation path starting edits when the user's last confirmation response contains updates or change requests — BLOCKED. Update plan and re-confirm first.
- **BR-IMPL-002** — Code edits before the approved plan is saved as `task/<summary>/plan.md` — BLOCKED.

## Audit

Not implemented. No hook or script records agent activity, so this package gives no audit log. Evidence comes from the local task folder, the delivery log, git history and the pull request. Nothing in the repository proves that a plan was approved. A project that needs an audit trail must collect it outside the package.

## Review

Owner: Security + Architecture. Cadence: quarterly. Any change requires ADR.
