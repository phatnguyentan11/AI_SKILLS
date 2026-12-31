---
name: "Banking Grade Engineering"
description: "Regulated financial-services delivery rules for planning, security, review, verification, and docs."
applyTo: "**"
---

<!-- Generated from .ai/instructions/banking-grade-engineering.instructions.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Banking Grade Engineering Instructions

- Treat every change as potentially regulated until proven otherwise.
- If an old/reference project, folder, diff, or snippet is provided, read it first and compare it with the current package/codebase before planning.
- Analyze system flow, business logic, data contracts, dependencies, side effects, and blast radius before proposing a solution.
- Plan before editing. Include scope, affected files, security/privacy risk, data impact, rollback, verification, and docs impact. (BR-PLAN-001 — see `.ai/governance/blocked-rules.md`)
- **SUPREME GATE — BR-PLAN-001 + BR-IMPL-001:** Implementation is BLOCKED unless (1) a written plan exists AND (2) the user has responded with exactly `APPROVED` (case-sensitive, trimmed, no other words). No exception for "small", "cosmetic", or "single-file" changes. Only docs-only/conversational changes with zero code or config impact are exempt.
- **APPROVED + change request = NOT APPROVED:** If the user's message contains `APPROVED` AND any additional change, update, or request — do NOT implement. Update the plan first, then request a new `APPROVED`. Only a clean standalone `APPROVED` unblocks implementation. (BR-IMPL-001)
- **Confirm before planning (BR-REQ-001, BR-REQ-002):** ask about anything unclear and restate the requirement until the user confirms it. Never fill or suggest a business rule; report the gap and wait for the answer.
- **Evidence only (BR-TEST-001):** report a test result only from a real run; otherwise write `NOT RUN` and why.
- Wait for developer/user plan review and approval before implementation unless the request is explicitly docs-only. (BR-PLAN-001, BR-IMPL-001)
- Base solutions on the existing codebase structure, naming, contracts, tests, and patterns. Do not invent parallel architecture.
- Read and obey `.ai/governance/blocked-rules.md` as the highest-priority blocked policy source.
- Before generating new helpers, wrappers, middleware, libraries, configuration patterns, DI registration styles, validators, serializers, logging utilities, exception handling, or common services, search for existing approved components and propose those first.
- Do not introduce dependencies or duplicate platform choices blocked by `.ai/governance/blocked-rules.md`.
- Keep dependency injection, configuration, middleware, serialization, logging, and exception handling centralized according to the target repository's established composition pattern.
- Use least privilege and defense in depth for auth, authorization, tokens, data access, secrets, logging, external APIs, and deployment.
- Never use production customer data, account data, card data, PII, secrets, or internal bank identifiers in examples, prompts, tests, logs, screenshots, or docs.
- Never log or return data or diagnostics blocked by `.ai/governance/blocked-rules.md`.
- Review every changed line before completion. Record critical findings, resolved findings, residual risk, and checks not run.
- Update `.ai/docs/` after every feature, fix, migration, or operational change.
- Do not proceed with destructive database, migration, auth, encryption, permission, or deployment actions without explicit user approval and rollback notes.

## Required Delivery Gates

| Gate | Required output |
| --- | --- |
| Context discovery | Relevant files, docs, configs, tests, and current behavior |
| Plan before dev (BR-PLAN-001) | Scope, non-goals, affected files, data impact, security risk, rollback, tests, docs, approvals — see `blocked-rules.md` |
| Implementation | Minimal durable change, existing patterns, no fake integrations, no hidden risk |
| Verification | Compile/typecheck/lint/tests/security checks or explicit unrun-check note |
| Line review | Every changed line reviewed for correctness, security, privacy, data integrity, auditability |
| Docs base update | `.ai/docs/project-docs-base.md`, `.ai/docs/project-changelog.md`, `.ai/docs/feature-delivery-log.md` updated when relevant |
| Completion report | Evidence, residual risk, rollback, docs updated, next actions |

## Security And Privacy Rules

- Never include real customer, account, transaction, card, identity, credential, token, internal bank, or production data in code, tests, prompts, screenshots, logs, docs, or commits.
- Use sanitized examples and synthetic test data only.
- Never log secrets, tokens, passwords, OTPs, private keys, access tokens, refresh tokens, session IDs, customer identifiers, or sensitive payloads.
- Require authorization checks at trust boundaries.
- Validate input and normalize data before persistence or downstream calls.
- Treat external API calls, auth flows, database writes, and event handlers as high-risk.
- Prefer idempotency for webhook, transaction, queue, and retry paths.
- Prefer auditable and explicit control flow over clever abstractions.

## Data Integrity Rules

- Identify source of truth for every state-changing feature.
- Protect migrations with rollback notes and backup assumptions.
- Use transactions where partial writes can corrupt state.
- Handle retries, duplicate events, race conditions, clock skew, and stale reads.
- Preserve backward compatibility for persisted data and public contracts.

## Review Checklist

Review every changed line and confirm:

- requirement alignment
- edge cases
- auth/authz
- input validation
- error handling
- transactionality and idempotency
- sensitive data exposure
- logging and observability
- dependency and supply-chain risk
- tests and fixtures
- docs and runbooks
- rollback and operational safety

## Docs Base Rule

After each feature, fix, migration, or operational change, update `.ai/docs/` unless the change is strictly internal and has no behavior, setup, risk, or maintenance impact.

Minimum docs:

- `.ai/docs/project-docs-base.md`: current architecture, setup, behavior, commands, operational notes.
- `.ai/docs/project-changelog.md`: dated history of meaningful changes.
- `.ai/docs/feature-delivery-log.md`: delivery evidence, verification, risks, approvals, follow-ups.

## Completion Template

```text
Plan: [created/updated path or summary]
Changed files: [list]
Verification: [commands and results]
Line review: [completed / findings]
Security/privacy/data impact: [summary]
Docs updated: [paths]
Rollback: [notes]
Residual risk: [risk or none known]
Unrun checks: [checks or none]
```

## Retrieval Keywords

banking-grade engineering, regulated finance, plan before dev, line-by-line review, docs base, data privacy, PII, secrets, rollback, audit evidence, security review, financial software.
