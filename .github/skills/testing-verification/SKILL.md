---
name: testing-verification
description: Use after code changes, before completion claims, when tests fail, when coverage is questioned, or when verification commands must be identified.
argument-hint: "[scope]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .ai/skills/testing-verification/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Testing Verification

## When To Use

Use after every implementation and before declaring completion.

## Rules

- Find commands from package scripts, README, CI, and local docs.
- Run or request the narrowest meaningful check first.
- Broaden checks for shared behavior or high-risk changes.
- Conclude only from a run in this task on the current code. Show command, actual result and evidence (output lines, log or artifact path). Everything else is `NOT RUN` with the reason (BR-TEST-001).
- Do not predict a result, infer it from reading code, or reuse an old run after the code changed.
- An unclear expected result is a question to the user, not a guess (BR-REQ-001).
- Fix rounds have no limit. After each fix run the failed cases and the related ones again.
- Do not weaken tests, fake data, mock internals, or bypass failures to pass.
- Report commands, results, unrun checks, and residual risk.

## Required Evidence

- Compile/typecheck result when applicable
- Lint result when applicable
- Unit/integration/e2e result when applicable
- Targeted regression test for bugs
- Security or dependency check for sensitive changes

## Logic Test Cases

Derive cases from the confirmed requirement and the code branches: main flow, every rule and state change, boundaries, null and empty, invalid input, missing permission, duplicate or repeated call, downstream failure, regression of flows that share the code.

| Case | Source (requirement or `file:line`) | Expected | Command or steps | Actual | Evidence | Status |
| --- | --- | --- | --- | --- | --- | --- |

Status is `PASS`, `FAIL` or `NOT RUN`. Report the totals. The work is not "passed" while a required case is `FAIL` or `NOT RUN`. A green automated test counts for a case only when it checks that case.

## Workflow: Find, Run And Analyze Tests

Replaces the former `test` prompt.

Use `#codebase` to find package scripts, CI config, README commands, and relevant test files.

Output:

- recommended narrow command
- recommended broader command if needed
- expected success signal
- case table with real results, when the commands were run
- analysis of failures
- root-cause fix recommendations

Prefer real tests. Do not suggest bypassing failures.

Follow `.github/copilot-instructions.md` and `.github/skills/planning-governance/references/workflow-playbook.md`.
