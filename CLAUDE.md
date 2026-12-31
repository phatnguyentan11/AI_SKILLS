# Claude Code entry point

The shared rules below are imported in full; `.ai/governance/blocked-rules.md` wins over everything else.

@.ai/governance/blocked-rules.md
@.ai/core-instructions.md
@AGENTS.md

## Claude Code only

- `.claude/rules/`, `.claude/agents/` and `.claude/skills/` are generated from `.ai/`. Edit the source, then run `powershell -File .ai/scripts/sync-ai.ps1`.
- `.claude/settings.json` is written by hand and runs the three hooks in `.ai/hooks/`.
- Where a rule says `#codebase`, use your search tools.
