# Claude Code entry point

Claude Code follows the same banking-grade rules as GitHub Copilot. The files below are imported in full; `.github/governance/blocked-rules.md` wins over everything else.

@.github/governance/blocked-rules.md
@.github/copilot-instructions.md
@AGENTS.md

## Claude Code only

- `.claude/rules/`, `.claude/agents/` and `.claude/skills/` are generated from `.github/`. Edit the source, then run `powershell -File .github/scripts/sync-claude.ps1`.
- `.claude/settings.json` is written by hand and runs the three hooks in `.github/hooks/`.
- Where a rule says `#codebase`, use your search tools.
