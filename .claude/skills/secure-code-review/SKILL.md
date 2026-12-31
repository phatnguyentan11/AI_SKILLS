---
name: secure-code-review
description: Use for reviewing code changes, pull requests, generated code, security-sensitive code, banking workflows, or any completion gate before work is called done.
argument-hint: "[scope or diff]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/secure-code-review/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# Secure Code Review

## When To Use

Use after implementation and whenever the user asks for review.

## Review Every Changed Line For

- Correctness and edge cases
- Auth/authz
- Input validation and output encoding
- Secrets, PII, logs, and data exposure
- Data integrity, transactions, idempotency, concurrency
- Error handling and observability
- Dependency and supply-chain risk
- Tests and fixtures
- Docs, runbooks, and rollback

## Output

Lead with severity-ranked findings. Include file or symbol references, impact, fix recommendation, residual risk, and checks not run.

## Workflow: Review

Replaces the former `review` prompt.

Use `#codebase` and changed files when available.

Perform a line-by-line review for changed code. In banking contexts, assume auth, data, privacy, audit, and rollback risk until checked.

Lead with findings ordered by severity:

- Critical
- High
- Medium
- Low

Each finding should include file or symbol reference, impact, and recommended fix. Focus on bugs, regressions, business-logic mismatch, security, data loss, broken contracts, performance, missing tests, docs gaps, rollback gaps, audit gaps, and maintainability.

If there are no meaningful issues, say so and mention residual risk or unrun checks.

Follow `.github/copilot-instructions.md`, `.github/skills/system-analysis/references/codebase-analysis-playbook.md`, and `.github/instructions/banking-grade-engineering.instructions.md`.

## Workflow: Line By Line Review

Replaces the former `line-review` prompt.

Use `#codebase` and changed files when available.

Review every changed line for:

- correctness and edge cases
- security and authorization
- PII, secrets, logging, and data exposure
- data integrity, transactions, idempotency, concurrency
- error handling and observability
- dependency and supply-chain risk
- tests, docs, and rollback coverage

Lead with findings ordered by severity. If no meaningful issues are found, say so and list residual risk plus checks not run.

Follow `.github/copilot-instructions.md` and `.github/instructions/banking-grade-engineering.instructions.md`.
