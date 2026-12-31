---
name: "AI Package Knowledge Base"
description: "Rules for maintaining the repository's shared AI package."
applyTo: ".ai/governance/**/*.md,.ai/docs/**/*.md,.ai/agents/**/*.agent.md,.ai/skills/**/SKILL.md,.ai/instructions/**/*.instructions.md"
---

<!-- Generated from .ai/instructions/copilot-package-knowledge-base.instructions.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# AI Package Knowledge Base Instructions

- Follow the architecture and placement rules in `.ai/docs/system-overview.md`.
- Keep `.ai/governance/` and `.ai/docs/` explanatory; keep `.ai/agents/`, `.ai/instructions/` and `.ai/skills/` in the format `sync-ai.ps1` can generate for every assistant.
- Use descriptive, keyword-rich filenames and headings.
- Keep sections short and self-contained.
- Prefer tables for mappings, command catalogs, and role catalogs.
- Link related docs with relative Markdown links.
- When a tool cannot run inside the assistant, provide manual steps for `/terminal`, VS Code terminal, GitHub UI, GitHub CLI, or enabled MCP tools.
- Keep this package independent. Do not reference local folders outside the repository.
- Never edit a file that starts with a "Generated from" notice. Change its source in `.ai/`, run `.ai/scripts/sync-ai.ps1`, and commit source and copies together.
- Agents, skills, instructions and the core file must not name the folder of one assistant. Point to `.ai/`; `sync-ai.ps1` rewrites links to agents, instructions and skills. Lint rejects cross references.
- Avoid conflicts with `.github/copilot-instructions.md`; repository-wide instructions remain the source of truth.
