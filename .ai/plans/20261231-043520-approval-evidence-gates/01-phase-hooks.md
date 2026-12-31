# Phase 1: Hooks

| Field  | Value  |
| ------ | ------ |
| Phase  | 1 of 2 |
| Status | planned |

## Tasks

1. Write failing tests for self-approval, secret reads, new token formats and unreadable input.
2. Change the three hooks, the CI scan, the Claude Code configuration and the lint rule.
3. Run each hook with the exact command of both configurations.

## Rollback checkpoint

Restore `.ai/hooks/`, `.ai/scripts/` and `.claude/settings.json` from the parent commit.
