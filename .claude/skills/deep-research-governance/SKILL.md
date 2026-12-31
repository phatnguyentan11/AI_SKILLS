---
name: deep-research-governance
description: Use for AI-assisted research on libraries, architecture tradeoffs, performance, security, internal knowledge synthesis, or ADR preparation.
argument-hint: "[research question or architecture decision]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/deep-research-governance/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Deep Research Governance

## When To Use

Use for complex research tasks that need multiple sources, citations, comparison, and a decision-ready report.

## Rules

- Clarify goal, constraints, non-goals, target stack, and decision deadline.
- Use official documentation and approved internal sources first.
- Require citations, source links, or source names.
- Label assumptions and unknowns.
- Compare options against security, privacy, data integrity, operations, maintainability, cost, and migration risk.
- Do not upload sensitive data, secrets, or raw production material.
- Produce an ADR draft or plan only after evidence is gathered.
- Treat research as advisory until human approval.

## Output

- Research question
- Sources used
- Decision matrix
- Recommendation
- Security/privacy/data impact
- Operational risk
- ADR or plan draft
- Residual risk

## Workflow: Deep Research

Replaces the former `deep-research` prompt.

Use for complex research that needs multiple sources and citations.

Before research:

- clarify goal, constraints, non-goals, target stack, and decision deadline
- define approved source list
- identify whether internal sources, Azure DevOps MCP, database schema metadata, or web sources are allowed

Report:

- question and scope
- sources used
- option comparison
- decision matrix
- security/privacy/data impact
- operational impact
- recommendation
- residual risks
- ADR or implementation-plan follow-up

Do not use unapproved internal data, secrets, production logs, customer data, or uncited claims.

Follow `.github/skills/deep-research-governance/references/deep-research-playbook.md`.

## Workflow: Architecture Research

Replaces the former `architecture-research` prompt.

Use this prompt for decisions such as modular monolith vs microservices, sync vs async integration, database-per-service vs shared database, queue technology choice, caching strategy, or observability architecture.

Research and compare:

- current codebase constraints
- business workflow impact
- data ownership and transaction boundaries
- security and compliance impact
- reliability and operability
- migration and rollback complexity
- testability and developer experience
- cost and runtime complexity

Output:

- decision context
- options considered
- comparison matrix
- recommended option
- rejected options and why
- ADR draft
- rollout plan
- verification and monitoring
- residual risk

Follow `.github/skills/deep-research-governance/references/deep-research-playbook.md`, `.github/skills/system-analysis/references/codebase-analysis-playbook.md`, and `.github/instructions/banking-grade-engineering.instructions.md`.
