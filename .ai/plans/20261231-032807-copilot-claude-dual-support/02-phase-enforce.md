# Phase 2: Enforce and add Claude Code

| Field | Value |
| --- | --- |
| Phase | 2 of 2 |
| Status | done |

## Goal

Keep both assistants on the same rules and make CI prove it.

## Tasks

1. Tests first: lint, plan gate, `approved-rule`, `sync-claude`.
2. `sync-claude.ps1` generates `.claude/rules`, `.claude/agents`, `.claude/skills`; `-Check` runs in CI.
3. Plan gate: the approved plan must be in the same pull request and match its hash.
4. `CLAUDE.md`, `.claude/settings.json`, `README.md`, `INSTALL.md`, ADR-0003.

## Rollback checkpoint

Revert the commit.
