---
name: system-analysis
description: Use before planning, implementation, review, debugging, or code explanation to understand architecture, flows, dependencies, and blast radius. Also use to locate files and symbols, explain existing code, or answer a technical question about the repository.
argument-hint: "[feature, bug, file, flow, or question]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/system-analysis/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# System Analysis

## When To Use

Use before changing or explaining non-trivial code.

For deeper reference material, use `.github/skills/system-analysis/references/analysis-debug-review-patterns.md`.

## Process

1. Read available docs and relevant source.
2. Map entry point, layers, data flow, business logic, integrations, and side effects.
3. Identify blast radius across code, tests, configs, docs, data, jobs, queues, APIs, and UI.
4. List unknowns and assumptions.
5. Recommend plan inputs, not code, until plan is reviewed.

## Output

- System context
- Flow map
- Business rules
- Affected files
- Risks and unknowns
- Plan recommendations

## Workflow: Analyze Code

Replaces the former `analyze-code` prompt.

Use `#codebase` to inspect relevant files and docs.

Analyze:

- current architecture and layer ownership
- request or execution flow
- business rules and invariants
- data contracts and side effects
- dependencies, integrations, queues, jobs, database calls
- risk and blast radius
- tests and docs affected

Do not implement. Produce plan inputs and unresolved questions.

Follow `.github/copilot-instructions.md` and `.github/skills/system-analysis/references/codebase-analysis-playbook.md`.

## Workflow: Explain Code

Replaces the former `explain-code` prompt.

Use `#codebase` and referenced files to explain the code.

Output:

- what the code does
- where the request/data enters
- main branches and business rules
- dependencies and side effects
- error handling and logging
- security/privacy/data concerns
- tests or docs that describe it

Do not rewrite code unless explicitly asked.

Follow `.github/copilot-instructions.md`.

## Workflow: Scout

Replaces the former `scout` prompt.

Use `#codebase` and workspace search to locate relevant context.

Return:

- grouped file paths
- why each file matters
- likely owner modules
- tests and docs to inspect
- unknowns or missing context

Do not modify files.

Follow `.github/copilot-instructions.md`.

## Workflow: Answer A Question

Replaces the former `ask` prompt.

Use `#codebase` when the question spans the workspace.

Answer the user's question with:

- relevant files, symbols, docs, or configs
- direct conclusions first
- uncertainty called out explicitly
- next steps only when useful

Follow `.github/copilot-instructions.md` and `.github/skills/planning-governance/references/workflow-playbook.md`.
