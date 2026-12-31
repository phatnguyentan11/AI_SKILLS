---
name: implement
description: Implement a scoped feature, fix, or existing plan after the user approved it. Use when the user asks to implement or continue an approved plan.
argument-hint: "[task folder or plan path]"
version: 1.1.0
last_reviewed: 2026-12-31
---

<!-- Generated from .ai/skills/implement/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Implement

Use `#codebase` and an approved plan to identify the smallest durable change. If no plan exists or the developer/user has not reviewed it, stop and start `delivery-flow` first. The plan is `task/<summary>/plan.md`; to resume, also read `progress.md` there, and add a line to it after every step.

Before the first edit:

1. If a reference/old project is provided, read it first and compare it with the current package/codebase.
2. Analyze the codebase and business logic the plan touches.
3. Check that the plan covers blast radius, risks, rollback, verification, and docs updates. If it does not, update the plan and stop for approval.

4. Compare the plan with the confirmed requirement. Any doubt goes back to the user before the edit (BR-REQ-001).

Do not skip the approval gate. Implement one phase at a time.

When something unexpected appears during the work, stop that part and ask. Do not choose a business rule or widen the scope. A changed requirement needs an updated plan and a new `APPROVED`.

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

1. Verify with build/typecheck/lint/tests/security checks: run them. What could not be run is reported as `NOT RUN` with the reason and the exact command (BR-TEST-001).
2. Fix and verify again until the evidence shows it is right. There is no limit on rounds; ask when in doubt.
3. Review every changed line.
4. Update the docs base in `.ai/docs/`.
5. Report evidence, residual risk, and unrun checks.

Follow `.github/copilot-instructions.md`, `.github/skills/planning-governance/references/workflow-playbook.md`, `.github/skills/system-analysis/references/codebase-analysis-playbook.md`, and `.github/instructions/banking-grade-engineering.instructions.md`.
