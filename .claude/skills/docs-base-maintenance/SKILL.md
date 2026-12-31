---
name: docs-base-maintenance
description: Use after every feature, fix, migration, security change, data change, setup change, API change, architecture change, or operational change.
argument-hint: "[change or scope]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/docs-base-maintenance/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Docs Base Maintenance

## When To Use

Use whenever implementation changes behavior, setup, operations, security, data flow, API contracts, or troubleshooting.

## Update

- `.github/docs/project-docs-base.md`
- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`
- Any relevant architecture, API, runbook, or standards docs

## Record

- What changed
- Why it changed
- Verification evidence
- Security/privacy/data impact
- Rollback notes
- Residual risk
- Follow-ups

## Workflow: Update Docs

Replaces the former `docs-update` prompt.

Use `#codebase` to find existing docs before editing.

Update relevant docs, including the docs base:

- `.github/docs/project-docs-base.md`
- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`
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

Update `.github/docs/` after the change:

- `.github/docs/project-docs-base.md` for current behavior and setup
- `.github/docs/project-changelog.md` for dated change history
- `.github/docs/feature-delivery-log.md` for evidence, checks, risks, and follow-ups
- architecture, API, security, or runbook docs if affected

Keep docs factual and aligned with actual code. Include verification commands and unrun checks.

Follow `.github/copilot-instructions.md` and `.github/instructions/banking-grade-engineering.instructions.md`.
