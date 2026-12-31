---
status: Superseded by ADR-0004
date: 2026-12-31
deciders: User
supersedes: —
---

# ADR-0003: Copilot and Claude Code from one source

## Context

The package must give GitHub Copilot and Claude Code the same banking-grade rules, side by side in one repository. Copilot reads `.github/`, Claude Code reads `.claude/`. The vendor documentation read on 2026-12-31 describes no setting that points one at the folder of the other. Prompt files are also being retired by Copilot (February 2027), and agent limits written in the Markdown body were never enforced.

## Options

| Option | Pros | Cons |
| --- | --- | --- |
| A. Maintain both folders by hand | No tooling | Rules drift apart; not acceptable for a governed package |
| B. Symlinks from `.claude/` to `.github/` | No copies | Git on Windows checks links out as text unless enabled; agent and rule formats differ |
| C. Generate `.claude/` from `.github/`, check in CI | One source, works on every OS, converts formats | Generated files are committed; a sync step after each change |

## Decision

Option **C**.

- `.github/` is the source. `sync-claude.ps1` generates rules, agents and skills; `-Check` fails CI on any difference.
- `CLAUDE.md` imports `blocked-rules.md`, `copilot-instructions.md` and `AGENTS.md`, so there is no second rule text.
- Both assistants run the same three hook scripts from `.github/hooks/`.
- Workflows are skills, which both products run as slash commands.
- Agent tools are declared in YAML. An agent without `tools` is rejected.

## Consequences

**Positive**: one review covers both assistants; tool limits are enforced by the client; no dependency on prompt files.

**Negative**: each skill exists twice in the repository; old slash command names changed; Copilot CLI runs each hook twice because it also reads `.claude/settings.json`; Copilot may list a skill or agent twice (not documented).

## Rollback

Delete `CLAUDE.md` and `.claude/`, and remove the sync step from `governance-check.yml`. Copilot is not affected.

## References

- `.github/governance/official-docs-snapshot.md`
- `.github/docs/system-overview.md`
