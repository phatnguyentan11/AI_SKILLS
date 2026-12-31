---
name: planning-governance
description: Use before implementing any feature, fix, migration, refactor, production-risk change, security change, data change, API change, or operational change. Creates or updates the banking-grade plan with risk, rollback, verification, approvals and docs gates.
argument-hint: "[goal, feature, fix, migration, or incident]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .ai/skills/planning-governance/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Planning Governance

## When To Use

Use before editing code or configuration unless the change is a trivial documentation-only typo.

## Plan Must Include

- Goal and non-goals
- Confirmed requirement, with the user's answers quoted
- Affected files, modules, APIs, configs, tests, docs
- Data, privacy, security, and operational impact
- Risk level and mitigations
- Rollback or recovery plan
- Verification commands
- Docs updates
- Required approvals
- Unresolved questions

## Rules

- Clarify first with `requirement-clarification`: no plan while a requirement is unclear (BR-REQ-001). Put the confirmed restatement in the plan.
- Do not fill or suggest business rules (BR-REQ-002).
- Do not start implementation while the plan has any unresolved question.
- Prefer narrow, reversible phases.
- Do not hide risk to make a task look smaller.

## Workflow: Plan Work

Replaces the former `plan` prompt.

Use `#codebase` to inspect relevant files before planning.

Create a plan with:

- goal
- system/codebase context
- constraints
- affected files
- business logic and data flow
- implementation phases
- risks and mitigations
- verification commands
- docs updates
- unresolved questions

A plan starts from an investigation the user already accepted. If there is none, start at step 1 of `delivery-flow`.

Do not implement during planning. Implementation starts only after the user replies with exactly `APPROVED` to the full plan (BR-IMPL-001).

### Update existing plan

Format of `plan.md`: `.github/agents/planner.agent.md`. Folder rules: `delivery-flow`.

- Before the approval, revise the plan in chat and show it again. No file is written.
- After it, the plan lives in `task/<summary>/plan.md`. A revision needs its own approval, is saved over that file, and adds a `## Plan Update <N> (<UTC-timestamp>)` section listing what changed.
- **Do not create a second folder** for the same task, and never drop earlier content without saying so.

Follow `.github/copilot-instructions.md`, `.github/skills/planning-governance/references/workflow-playbook.md`, and `.github/skills/system-analysis/references/codebase-analysis-playbook.md`.

## Workflow: Banking Grade Plan

Replaces the former `banking-plan` prompt.

If a reference/old project, folder, diff, or snippet is provided, read it first and compare it with the current package/codebase before planning.

Use `#codebase` to inspect relevant files, tests, docs, configs, and existing patterns.

Create a plan with:

- goal and non-goals
- reference comparison summary when applicable
- impacted modules, files, APIs, data, configs, and docs
- security, privacy, compliance, and operational risks
- rollback or recovery plan
- implementation phases
- test and verification commands
- line-by-line review checklist
- docs base updates required in `.ai/docs/`
- unresolved questions and approvals needed

Do not implement while planning.

Follow `.github/copilot-instructions.md` and `.github/instructions/banking-grade-engineering.instructions.md`.
