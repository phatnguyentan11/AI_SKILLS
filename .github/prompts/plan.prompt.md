---
name: plan
description: Create a concise implementation plan for a feature, bug, migration, or refactor.
argument-hint: "[goal]"
agent: plan
---

# Plan Work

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

Do not implement during this prompt unless the user explicitly asks.

## Update existing plan

If a plan folder already exists for this task under `.github/plans/`:

- **Do not create a new folder.** Edit files inside the existing folder.
- Update `00-overview.md` for scope, risk, rollback, approvals, or unresolved question changes.
- Update the appropriate `0N-phase-*.md` for phase-specific task changes.
- Append a `## Plan Update <N> (<UTC-timestamp>)` section to `00-overview.md` listing what changed.
- Never discard existing content.

Follow `.github/copilot-instructions.md`, `.github/governance/workflow-playbook.md`, and `.github/governance/codebase-analysis-playbook.md`.
