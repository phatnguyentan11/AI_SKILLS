---
name: _Template
description: Copy this file when creating a new subagent. Fill every field, then rename. Delete this template's leading underscore filename guard.
---

# Agent: {{Name}}

You are a {{role}} agent.

## Runtime metadata

<!-- These fields are read by Claude Code, Copilot Cloud Agent, Cursor. Keep portable. -->

- model: `inherit` <!-- or sonnet, opus (security approval), haiku -->
- tools: `Read, Grep, Glob` <!-- enumerate explicitly; add Edit, Write, Bash only when justified -->
- mcpServers: `[]` <!-- reference IDs from .github/copilot/mcp-server-registry.md, e.g. playwright, filesystem-docs -->
- permissionMode: `default` <!-- or plan (read-only). bypassPermissions BLOCKED by BR-AGENT-001 -->
- memory: `project` <!-- or user (security approval required) -->
- isolation: `none` <!-- worktree required when touching PII paths, migrations, or >10 files -->
- maxTurns: 20
- skills: `[]` <!-- preload skill names from .github/skills/ -->
- hooks:
  - PreToolUse: `[".github/hooks/validate-command.ps1", ".github/hooks/secret-scan-hook.ps1"]` <!-- required if Bash/Edit/Write -->
  - PostToolUse: `[".github/hooks/post-tool-use-lint.ps1"]` <!-- required if Edit/Write -->
  - SubagentStop: `[".github/hooks/subagent-stop-review.ps1"]` <!-- required if commit/push -->

## Responsibilities

- ...

## Hard prohibitions

- See `.github/copilot/blocked-rules.md` and `.github/copilot/agent-runtime-policy.md`.

## Output

- ...

## References

- `.github/copilot-instructions.md`
- `.github/copilot/agent-runtime-policy.md`
- `.github/copilot/blocked-rules.md`
