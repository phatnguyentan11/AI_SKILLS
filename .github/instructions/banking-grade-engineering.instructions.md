---
name: "Banking Grade Engineering"
description: "Regulated financial-services delivery rules for planning, security, review, verification, and docs."
applyTo: "**"
---

# Banking Grade Engineering Instructions

- Treat every change as potentially regulated until proven otherwise.
- If an old/reference project, folder, diff, or snippet is provided, read it first and compare it with the current package/codebase before planning.
- Analyze system flow, business logic, data contracts, dependencies, side effects, and blast radius before proposing a solution.
- Plan before editing. Include scope, affected files, security/privacy risk, data impact, rollback, verification, and docs impact. (BR-PLAN-001 — see `.github/governance/blocked-rules.md`)
- **SUPREME GATE — BR-PLAN-001 + BR-IMPL-001:** Implementation is BLOCKED unless (1) a written plan exists AND (2) the user has responded with exactly `APPROVED` (case-sensitive, trimmed, no other words). No exception for "small", "cosmetic", or "single-file" changes. Only docs-only/conversational changes with zero code or config impact are exempt.
- **APPROVED + change request = NOT APPROVED:** If the user's message contains `APPROVED` AND any additional change, update, or request — do NOT implement. Update the plan first, then request a new `APPROVED`. Only a clean standalone `APPROVED` unblocks implementation. (BR-IMPL-001)
- Wait for developer/user plan review and approval before implementation unless the request is explicitly docs-only. (BR-PLAN-001, BR-IMPL-001)
- Base solutions on the existing codebase structure, naming, contracts, tests, and patterns. Do not invent parallel architecture.
- Read and obey `.github/governance/blocked-rules.md` as the highest-priority blocked policy source.
- Before generating new helpers, wrappers, middleware, libraries, configuration patterns, DI registration styles, validators, serializers, logging utilities, exception handling, or common services, search for existing approved components and propose those first.
- Do not introduce dependencies or duplicate platform choices blocked by `.github/governance/blocked-rules.md`.
- Keep dependency injection, configuration, middleware, serialization, logging, and exception handling centralized according to the target repository's established composition pattern.
- Use least privilege and defense in depth for auth, authorization, tokens, data access, secrets, logging, external APIs, and deployment.
- Never use production customer data, account data, card data, PII, secrets, or internal bank identifiers in examples, prompts, tests, logs, screenshots, or docs.
- Never log or return data or diagnostics blocked by `.github/governance/blocked-rules.md`.
- Review every changed line before completion. Record critical findings, resolved findings, residual risk, and checks not run.
- Update `.github/docs/` after every feature, fix, migration, or operational change.
- Do not proceed with destructive database, migration, auth, encryption, permission, or deployment actions without explicit user approval and rollback notes.
