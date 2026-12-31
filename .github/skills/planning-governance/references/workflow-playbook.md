# Workflow Playbook

Purpose: define the default delivery workflow for this standalone Copilot package.

## Universal Flow

1. Read `.github/copilot-instructions.md`.
2. If a reference/old project is provided, read it first and compare it with the current package/codebase.
3. Search repository context with workspace search or `#codebase`.
4. If external context is needed, use approved read-only MCP/internal knowledge/deep research sources with least privilege.
5. Identify affected files, tests, configs, docs, business logic, and existing patterns.
6. Present the investigation and direction, wait for the first approval, then show the plan and wait for the second. Save both in `task/<summary>/` (`delivery-flow`). **One folder per task: revise `plan.md` there and append a `## Plan Update <N>` section.**
7. Implement the smallest durable change in existing files when practical.
8. Run or request compile/typecheck/lint/tests and targeted security checks.
9. Fix root-cause failures.
10. Review every changed line for correctness, security, privacy, data integrity, docs, and backwards compatibility.
11. Update `.ai/docs/` after every feature or behavior change.
12. Summarize changed files, verification evidence, residual risk, and unrun checks.

## Planning Output

- Goal
- Non-goals
- Constraints
- Affected files
- Data, security, privacy, and operational impact
- External context sources used, if any
- Proposed phases
- Risks and mitigations
- Rollback or recovery notes
- Verification commands
- Docs updates
- Required approvals
- Unresolved questions

## Implementation Rules

- Follow local architecture and naming.
- Do not create duplicate replacement files.
- Keep code readable and typed.
- Handle edge cases and errors.
- Prefer composition and small modules over large files.
- Avoid speculative abstractions.

## Testing Rules

- Find test commands from package scripts, README, CI config, or docs.
- Run narrow checks first.
- Broaden checks for shared behavior.
- Do not weaken tests to pass.
- Add regression coverage for bugs.
- Report unrun checks honestly.

## Review Rules

- Lead with severity-ranked findings.
- Include file references.
- Focus on behavior, security, privacy, data loss, broken contracts, performance, and missing tests.
- For banking-grade changes, review every changed line and explicitly say which risk classes were checked.
- Do not mark work complete until critical and high findings are fixed or explicitly accepted.

## Retrieval Keywords

workflow, plan, implementation, testing, debugging, review, docs, verification, root cause, banking-grade, YAGNI, KISS, DRY.
