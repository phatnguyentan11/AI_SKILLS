---
status: Accepted
date: 2026-12-31
deciders: User
supersedes: ADR-0003
---

# ADR-0004: Shared files live in `.ai/`

## Context

ADR-0003 kept the source in `.github/` and generated `.claude/` from it. The Claude Code side therefore pointed into the Copilot folder about 300 times (rules, docs, hooks, scripts), and could not be installed without it. The two sides must be independent.

## Options

| Option | Pros | Cons |
| --- | --- | --- |
| A. Keep `.github/` as the source | No move | Claude Code depends on the Copilot folder |
| B. Move docs and scripts out, keep agents and skills in `.github/` | Two copies of each skill | Claude Code is still generated from the Copilot folder |
| C. Neutral source `.ai/`, generate both sides | Sides are equal and independent; a third assistant only needs a generator | Three copies of each skill |

## Decision

Option **C**.

- `.ai/` holds everything shared and is the only place to edit.
- `sync-ai.ps1` generates `.github/` and `.claude/`. Links to agents, instructions and skills point into the folder of the same assistant; other links point to `.ai/`. `-Check` fails CI on any difference.
- `lint-skills.ps1` rejects a link from one side to the other, and an assistant folder named in a shared agent, skill or instruction.
- Both hook configurations run the scripts in `.ai/hooks/`.

### Exceptions

- Workflows and the pull request template stay in `.github/`, because GitHub reads them only there.
- Generators, lint, tests and documents about both assistants (`INSTALL.md`, ADRs, overview) name both folders.
- `approved-rule` allows writes to the memory folder of Claude Code.
- Copilot CLI reads `.claude/settings.json` by itself. That is vendor behavior; the hooks give the same result when they run twice.

## Consequences

**Positive**: either assistant can be installed or removed alone; shared rules have one owner.

**Negative**: each skill exists three times in the repository; projects with the old layout need the upgrade step in `INSTALL.md`.

## Rollback

Revert the commit that introduced `.ai/`.

## References

- [System overview](../system-overview.md)
- [ADR-0003](ADR-0003-copilot-and-claude-from-one-source.md)
