---
name: business-logic-analysis
description: Use when checking requirements, banking roles, state transitions, calculations, validations, workflows, and business-rule correctness.
argument-hint: "[file, change, flow, or issue]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/business-logic-analysis/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Business Logic Analysis

## When To Use

Use for features, bugs, reviews, API changes, data flows, authorization, workflows, and domain rules.

## Check

- Requirement vs implementation
- Roles and permissions
- State transitions
- Validation and error codes
- Data contract compatibility
- Idempotency and duplicate handling
- Edge cases and null/empty behavior
- Downstream integrations
- Audit and reporting implications

## Output

Lead with logic risks by severity. Include exact branches, symbols, or files when possible.

## Workflow: Logic Check

Replaces the former `logic-check` prompt.

Use `#codebase` and changed files when available.

Check:

- requirement alignment
- business invariants and role rules
- null/empty/error cases
- state transitions and idempotency
- concurrency and retry behavior
- data contract compatibility
- downstream integration impact
- tests and docs coverage

Lead with findings ordered by severity. If no issue is found, list residual risk and untested paths.

Follow `.github/copilot-instructions.md` and `.github/skills/system-analysis/references/codebase-analysis-playbook.md`.
