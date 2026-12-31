---
name: testing-verification
description: Use after code changes, before completion claims, when tests fail, when coverage is questioned, or when verification commands must be identified.
argument-hint: "[scope]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/testing-verification/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Testing Verification

## When To Use

Use after every implementation and before declaring completion.

## Rules

- Find commands from package scripts, README, CI, and local docs.
- Run or request the narrowest meaningful check first.
- Broaden checks for shared behavior or high-risk changes.
- Do not weaken tests, fake data, mock internals, or bypass failures to pass.
- Report commands, results, unrun checks, and residual risk.

## Required Evidence

- Compile/typecheck result when applicable
- Lint result when applicable
- Unit/integration/e2e result when applicable
- Targeted regression test for bugs
- Security or dependency check for sensitive changes

## Workflow: Find, Run And Analyze Tests

Replaces the former `test` prompt.

Use `#codebase` to find package scripts, CI config, README commands, and relevant test files.

Output:

- recommended narrow command
- recommended broader command if needed
- expected success signal
- analysis of failures
- root-cause fix recommendations

Prefer real tests. Do not suggest bypassing failures.

Follow `.github/copilot-instructions.md` and `.github/skills/planning-governance/references/workflow-playbook.md`.
