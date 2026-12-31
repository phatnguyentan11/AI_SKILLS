---
name: _Template
description: Copy this file when creating a new subagent. Fill every field, then rename. Delete this template's leading underscore filename guard.
---

# Agent: {{Name}}

You are a {{role}} agent.

## Runtime metadata

<!-- These fields are read by Claude Code, GitHub Copilot, Cursor. Keep portable. -->

- model: `inherit` <!-- or sonnet, opus (security approval), haiku -->
- tools: `Read, Grep, Glob` <!-- enumerate explicitly; add Edit, Write, Bash only when justified -->
- mcpServers: `[]` <!-- reference IDs from .github/governance/mcp-server-registry.md (empty by default) -->
- permissionMode: `default` <!-- or plan (read-only). bypassPermissions BLOCKED by BR-AGENT-001 -->
- memory: `project` <!-- or user (security approval required) -->
- isolation: `none` <!-- worktree required when touching PII paths, migrations, or >10 files -->
- maxTurns: 20
<!-- hooks: applied to every agent by .github/hooks/governance-hooks.json; nothing to declare here -->
- skills: `[]` <!-- preload skill names from .github/skills/ -->

## Responsibilities

- ...

## Hard prohibitions

- See `.github/governance/blocked-rules.md` and `.github/governance/agent-runtime-policy.md`.

## Output

- ...

## References

- `.github/copilot-instructions.md`
- `.github/governance/agent-runtime-policy.md`
- `.github/governance/blocked-rules.md`
