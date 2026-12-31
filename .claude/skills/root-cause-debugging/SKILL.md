---
name: root-cause-debugging
description: Use for bugs, failing tests, CI failures, logs, incidents, performance regressions, unexpected behavior, or repeated fix failures.
argument-hint: "[issue, log, or failing command]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/root-cause-debugging/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Root Cause Debugging

## When To Use

Use when behavior differs from expectation or verification fails.

## Process

1. Reproduce or collect concrete evidence.
2. Trace backward from symptom to owner module.
3. Inspect recent changes, config, data shape, logs, tests, and external dependencies.
4. Identify the smallest root-cause fix.
5. Add or update regression coverage.
6. Verify the original failing path.

## Rules

- Do not guess-and-patch.
- Do not mask symptoms.
- Do not ignore failed checks.
- Escalate destructive or production-risk actions for approval.

## Workflow: Diagnose And Fix

Replaces the former `fix` prompt.

Use `#codebase` to trace the issue before editing.

Process:

1. Reproduce or identify evidence.
2. Explain the affected code path and business rule.
3. Trace root cause.
4. Make the smallest safe change based on existing patterns.
5. Add regression coverage when appropriate.
6. Run or provide verification commands.

Do not weaken tests, hide errors, or fake data just to pass.

Follow `.github/copilot-instructions.md`, `.github/skills/planning-governance/references/workflow-playbook.md`, `.github/skills/system-analysis/references/codebase-analysis-playbook.md`, and `.github/governance/manual-tooling-guide.md`.
