---
name: Agent Name
description: One line on what this agent does and when to use it.
tools: [read, search]
skills: []
---

# Agent: {{Name}}

<!-- Copy to .github/agents/<name>.agent.md, fill every field, delete the comments, then run
     lint-skills.ps1 and sync-claude.ps1.
     tools: read, search, edit, execute, web, todo, or "<mcp-server>/*". Omitting it grants every tool.
     Keep tools and skills on one line: [a, b]. Lint rejects other YAML forms.
     Add edit or execute only when justified. "agent" is blocked: no nested subagents.
     skills: names of existing folders in .github/skills/.
     MCP servers must be registered in .github/governance/mcp-server-registry.md.
     permissionMode bypass is blocked by BR-AGENT-001; user-level memory needs security approval. -->

You are a {{role}} agent.

## Responsibilities

- ...

## Operating limits

Tools and skills are declared in the YAML header and enforced by the client.

- maxTurns: 20
- Use a separate git worktree when touching PII paths, migrations, or more than 10 files.
- Subagents, permission bypass, and edits without `APPROVED` are blocked.

## Hard prohibitions

- See `.github/governance/blocked-rules.md` and `.github/governance/agent-runtime-policy.md`.

## Output

- ...

## References

- `.github/copilot-instructions.md`
- `.github/governance/agent-runtime-policy.md`
- `.github/governance/blocked-rules.md`
