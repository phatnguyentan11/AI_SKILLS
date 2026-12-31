---
paths:
  - ".github/governance/**/*.md"
  - ".github/docs/**/*.md"
  - ".github/agents/**/*.agent.md"
  - ".github/skills/**/SKILL.md"
  - ".github/instructions/**/*.instructions.md"
---

<!-- Generated from .github/instructions/copilot-package-knowledge-base.instructions.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# GitHub Copilot Knowledge Base Instructions

- Follow the architecture and placement rules in `.github/docs/system-overview.md`.
- Keep `.github/governance/` and `.github/docs/` explanatory; keep `.github/agents`, `.github/instructions`, and `.github/skills` executable by Copilot and, after `sync-claude.ps1`, by Claude Code.
- Use descriptive, keyword-rich filenames and headings.
- Keep sections short and self-contained.
- Prefer tables for mappings, command catalogs, and role catalogs.
- Link related docs with relative Markdown links.
- When a tool cannot run inside Copilot, provide manual steps for `/terminal`, VS Code terminal, GitHub UI, GitHub CLI, or enabled MCP tools.
- Keep this package independent. Do not reference local folders outside the repository.
- Never edit generated files in `.claude/rules`, `.claude/agents` or `.claude/skills`. After changing instructions, agents or skills, run `.github/scripts/sync-claude.ps1` and commit both.
- Avoid conflicts with `.github/copilot-instructions.md`; repository-wide instructions remain the source of truth.
