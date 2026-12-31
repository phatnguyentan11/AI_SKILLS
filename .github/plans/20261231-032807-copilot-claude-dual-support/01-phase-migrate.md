# Phase 1: Migrate and merge

| Field | Value |
| --- | --- |
| Phase | 1 of 2 |
| Status | done |

## Goal

Move content to supported formats without losing detail.

## Tasks

1. Put the full banking policy into `banking-grade-engineering.instructions.md`.
2. Declare `tools` and `skills` in the YAML of the 10 agents; move the template to `governance/templates/`.
3. Turn 22 prompts into skills: 4 new, 18 merged. Remove `prompts/`.
4. Move playbooks, references, MCP policy and ASP.NET guides into the `references/` of their skill.
5. Merge the overview documents; refresh the official docs snapshot; map old commands to skills.

## Rollback checkpoint

Revert the commit.
