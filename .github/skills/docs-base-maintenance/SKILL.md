---
name: docs-base-maintenance
description: Use after every feature, fix, migration, security change, data change, setup change, API change, architecture change, or operational change.
argument-hint: "[change or scope]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .ai/skills/docs-base-maintenance/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Docs Base Maintenance

## When To Use

Use whenever implementation changes behavior, setup, operations, security, data flow, API contracts, or troubleshooting.

## Update

- `.ai/docs/project-docs-base.md`
- `.ai/docs/project-changelog.md`
- `.ai/docs/feature-delivery-log.md`
- Any relevant architecture, API, runbook, or standards docs

## Record

- What changed
- Why it changed
- Verification evidence
- Security/privacy/data impact
- Rollback notes
- Residual risk
- Follow-ups

## Working Rules

- Read existing docs before editing. Update only relevant docs.
- Edit only documentation: `.ai/docs/**`, the feature delivery log, and docs named in the approved plan.
- Keep Markdown concise, scannable, and cross-linked. Keep dates and links accurate.
- Document setup, behavior, commands, verification, and breaking changes.
- Document security/privacy/data impact, rollback notes, residual risk, and follow-ups for banking-grade work.

Report: docs changed, reason for each change, remaining documentation gaps.

## Workflow: Update Docs

Replaces the former `docs-update` prompt.

Use `#codebase` to find existing docs before editing.

Update relevant docs, including the docs base:

- `.ai/docs/project-docs-base.md`
- `.ai/docs/project-changelog.md`
- `.ai/docs/feature-delivery-log.md`
- README
- setup guide
- architecture notes
- roadmap
- changelog
- code standards
- troubleshooting

After every feature, fix, migration, or operational change, record:

- what changed
- why it changed
- verification evidence
- security/privacy/data impact
- rollback notes
- residual risk and follow-ups

Keep docs concise, accurate, dated where useful, and cross-linked.

Follow `.github/copilot-instructions.md`, `.github/skills/planning-governance/references/workflow-playbook.md`, and `.github/instructions/banking-grade-engineering.instructions.md`.

## Workflow: Update The Docs Base

Replaces the former `docs-base-update` prompt.

Use `#codebase` to inspect current docs and implementation.

Update `.ai/docs/` after the change:

- `.ai/docs/project-docs-base.md` for current behavior and setup
- `.ai/docs/project-changelog.md` for dated change history
- `.ai/docs/feature-delivery-log.md` for evidence, checks, risks, and follow-ups
- architecture, API, security, or runbook docs if affected

Keep docs factual and aligned with actual code. Include verification commands and unrun checks.

Follow `.github/copilot-instructions.md` and `.github/instructions/banking-grade-engineering.instructions.md`.
