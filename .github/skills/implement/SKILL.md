---
name: implement
description: Implement a scoped feature, fix, or existing plan after the user approved it. Use when the user asks to implement or continue an approved plan.
argument-hint: "[task or plan path]"
version: 1.1.0
last_reviewed: 2026-12-31
---

<!-- Generated from .ai/skills/implement/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Implement

Use `#codebase` and an approved plan to identify the smallest durable change. If no plan exists or the developer/user has not reviewed it, stop and create the plan first.

Before the first edit:

1. If a reference/old project is provided, read it first and compare it with the current package/codebase.
2. Analyze the codebase and business logic the plan touches.
3. Check that the plan covers blast radius, risks, rollback, verification, and docs updates. If it does not, update the plan and stop for approval.

Do not skip the approval gate. Implement one phase at a time.

Implementation rules:

- modify existing files directly when practical
- base the solution on existing codebase structure and patterns
- follow local architecture and naming
- avoid speculative abstractions
- handle edge cases and errors
- add or update tests when behavior changes
- update docs base in `.ai/docs/` when setup, API, behavior, security, operations, or troubleshooting changes
- include rollback notes for banking-risk changes

After changes:

1. Verify with build/typecheck/lint/tests/security checks: run them or provide the exact commands.
2. Review every changed line.
3. Update the docs base in `.ai/docs/`.
4. Report evidence, residual risk, and unrun checks.

Follow `.github/copilot-instructions.md`, `.github/skills/planning-governance/references/workflow-playbook.md`, `.github/skills/system-analysis/references/codebase-analysis-playbook.md`, and `.github/instructions/banking-grade-engineering.instructions.md`.
