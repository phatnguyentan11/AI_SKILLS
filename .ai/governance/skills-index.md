# Curated Skills Index

Purpose: document which skills are promoted into `.ai/skills` and why.

## Promotion Criteria

A skill is promoted only when it is:

- truly useful for Copilot-assisted development
- reviewed and rewritten as Copilot-native Markdown
- free of unreviewed scripts (three skills carry reviewed PowerShell: `brs-document-reading`, `teams-notify`, `discord-notify`), browser automation, generated assets, credentials, or tool-specific side effects
- clear about when to use it
- compatible with banking governance
- safe to move as part of the standalone `.ai/` package

## Promoted Skills

| Skill                      | Path                                                 | Why included                                                                                                        |
| -------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Banking Grade Engineering  | `.ai/skills/banking-grade-engineering/SKILL.md`  | Core regulated-delivery policy                                                                                      |
| System Analysis            | `.ai/skills/system-analysis/SKILL.md`            | Architecture, flow, dependencies, and blast-radius analysis                                                         |
| Business Logic Analysis    | `.ai/skills/business-logic-analysis/SKILL.md`    | Business rules, invariants, roles, data contracts, and state transitions                                            |
| Planning Governance        | `.ai/skills/planning-governance/SKILL.md`        | Mandatory plan-before-dev behavior                                                                                  |
| Requirement Clarification | `.ai/skills/requirement-clarification/SKILL.md` | Ask and restate until the user confirms; report business gaps without suggesting rules |
| Secure Code Review         | `.ai/skills/secure-code-review/SKILL.md`         | Line-by-line review, security, privacy, data integrity                                                              |
| Testing Verification       | `.ai/skills/testing-verification/SKILL.md`       | Evidence-based verification and no fake passing                                                                     |
| Docs Base Maintenance      | `.ai/skills/docs-base-maintenance/SKILL.md`      | Required docs updates after changes                                                                                 |
| Root Cause Debugging       | `.ai/skills/root-cause-debugging/SKILL.md`       | Reproduce, trace, fix root cause, add regression coverage                                                           |
| Backend API Governance     | `.ai/skills/backend-api-governance/SKILL.md`     | API, auth, validation, error, observability controls                                                                |
| Database Data Integrity    | `.ai/skills/database-data-integrity/SKILL.md`    | Migrations, transactions, idempotency, rollback                                                                     |
| Release DevOps Governance  | `.ai/skills/release-devops-governance/SKILL.md`  | CI, release, environment, deployment safety                                                                         |
| ASP.NET Core Governance    | `.ai/skills/aspnet-core-governance/SKILL.md`     | Controller-service-repository, DI, auth, logging, async, repository rules                                           |
| Dotnet Testing             | `.ai/skills/dotnet-testing/SKILL.md`             | .NET test discovery, xUnit-style regression coverage, dotnet verification                                           |
| MCP Integration Governance | `.ai/skills/mcp-integration-governance/SKILL.md` | Azure DevOps, Slack, database schema, and enterprise MCP connector controls                                         |
| Deep Research Governance   | `.ai/skills/deep-research-governance/SKILL.md`   | Source-backed research, architecture comparison, and ADR-ready reports                                              |
| E2E Evidence               | `.ai/skills/e2e-evidence/SKILL.md`               | Capture Playwright artifacts and run PII heuristic under `.artifacts/e2e/`                                          |
| Teams Notify               | `.ai/skills/teams-notify/SKILL.md`               | Post a sanitized Adaptive Card to MS Teams via Power Automate Workflow webhook                                      |
| Discord Notify             | `.ai/skills/discord-notify/SKILL.md`             | Post a sanitized embed to Discord via incoming webhook (parallel sibling of teams-notify)                           |
| BRS Document Reading       | `.ai/skills/brs-document-reading/SKILL.md`       | Read `.xlsx`/`.docx` BRS without Python: bundled read-only PowerShell scripts (built-in .NET zip + XML, no network) |
| BRS Gap Analysis           | `.ai/skills/brs-gap-analysis/SKILL.md`           | BRS/CR vs source code traceability: Done / Partial / Missing / Unclear with cell + `file:line` evidence             |
| Markdown Report Charts     | `.ai/skills/markdown-report-charts/SKILL.md`     | Markdown report skeleton + Mermaid charts/diagrams (pie, xychart, sequence, flowchart, gantt)                       |
| Delivery Flow | `.ai/skills/delivery-flow/SKILL.md` | Agent map for normal chat requests and the complete flow from requirement to report |
| Implement | `.ai/skills/implement/SKILL.md` | Scoped implementation after `APPROVED`, with verification, line review and docs |
| Azure DevOps Intake | `.ai/skills/azure-devops-intake/SKILL.md` | Turn an approved work item into plan inputs, read-only |
| Database Schema Context | `.ai/skills/db-schema-context/SKILL.md` | Read-only schema metadata, never production rows |

## Vendored .NET Skills

These skills assume .NET 8 with Dapper. On another stack, change the **Local overrides** block of each skill first.

Copied at a pinned commit from Microsoft `dotnet/skills` and GitHub `github/awesome-copilot` (MIT). Each file starts with a **Local overrides** block (APPROVED gate, Dapper not EF Core, no Newtonsoft.Json, reuse Resource `*_MSG`, no PII) that wins over the upstream text. Provenance and licenses: `.ai/skills/THIRD_PARTY_NOTICES.md`.

| Skill                            | Path                                                       | Use for                                                  |
| -------------------------------- | ---------------------------------------------------------- | -------------------------------------------------------- |
| C# Refactoring                   | `.ai/skills/csharp-refactoring/SKILL.md`               | Behavior-preserving refactor with build verification     |
| .NET Best Practices              | `.ai/skills/dotnet-best-practices/SKILL.md`            | Writing/reviewing service, controller, repository code   |
| C# Async                         | `.ai/skills/csharp-async/SKILL.md`                     | async/await correctness, cancellation, blocking calls    |
| .NET Design Pattern Review       | `.ai/skills/dotnet-design-pattern-review/SKILL.md`     | Review-only design/SOLID/layering check                  |
| Create Specification             | `.ai/skills/create-specification/SKILL.md`             | BRS → AI-ready spec under `docs/tasks/<task>/spec/`         |
| SQL Code Review                  | `.ai/skills/sql-code-review/SKILL.md`                  | SQL/Dapper injection, parameterization, anti-patterns    |
| PostgreSQL Code Review           | `.ai/skills/postgresql-code-review/SKILL.md`           | PostgreSQL functions/queries in the database scripts     |
| SQL Optimization                 | `.ai/skills/sql-optimization/SKILL.md`                 | Slow query / index / pagination analysis (read-only)     |
| PostgreSQL Optimization          | `.ai/skills/postgresql-optimization/SKILL.md`          | EXPLAIN, index types, pg_stat_statements (non-prod only) |
| Architecture Blueprint Generator | `.ai/skills/architecture-blueprint-generator/SKILL.md` | System/service architecture docs into `docs/system/`        |

Already provided by the C# Dev Kit extension (not vendored, to avoid duplicates): `dotnet-webapi`, `analyzing-dotnet-performance`, `run-tests`.

Evaluated and rejected (2026-11-03):

| Candidate                                                                 | Reason                                             |
| ------------------------------------------------------------------------- | -------------------------------------------------- |
| `convert-excel-to-md`, `convert-word-to-md`, `acquire-codebase-knowledge` | Require Python (+ markitdown)                      |
| `review-and-refactor`                                                     | Edits code without asking (violates APPROVED gate) |
| `optimizing-ef-core-queries`                                              | Package assumes Dapper, not EF Core                |
| `csharp-expert`                                                           | Marketplace router only                            |
| `microbenchmarking`, dotnet test skills                                   | Need NuGet install                                 |

## Excluded Categories

The following categories are intentionally not promoted as raw skills:

- skills requiring unreviewed scripts or package installs
- browser automation or local GUI control
- media generation or processing pipelines
- scripts that modify binary documents (`brs-document-reading` only reads them)
- provider-specific financial-network scripts
- broad external-research automation
- template/demo skills without governance value

These can be added later only after a bank-approved tool and data-risk review.

## Reference Material

Long-form material lives in the `references/` folder of the skill that uses it, so both assistants find it next to the rules:

| Topic | Location |
| --- | --- |
| Delivery workflow | `.ai/skills/planning-governance/references/workflow-playbook.md` |
| Codebase understanding, debugging and review patterns | `.ai/skills/system-analysis/references/` |
| ASP.NET Core service patterns and 10 pattern guides | `.ai/skills/aspnet-core-governance/references/` |
| Database and integration patterns | `.ai/skills/database-data-integrity/references/` |
| Research method | `.ai/skills/deep-research-governance/references/` |
| MCP gateway policy and connector template | `.ai/skills/mcp-integration-governance/references/` |

Raw references of the old package were reviewed and either condensed into `SKILL.md` rules, kept as sanitized references, or rejected because they depended on scripts, package installs, hooks, local paths, `.env` files, provider-specific commands, or project-specific identifiers. DevOps, docs-seeker and sequential-thinking scripts were not copied.

## Use Rule

Use these references after the critical gates:

1. Read any provided old/reference project first.
2. Analyze the current target codebase.
3. Use these references only where they match the real codebase.
4. If reference guidance conflicts with actual code, follow actual code unless it creates security, privacy, data integrity, or compliance risk.

## Retrieval Keywords

curated skills, promoted skills, BRS, Excel, xlsx, docx, gap analysis, traceability, Mermaid, report, chart, refactor, C#, async, SQL review, PostgreSQL, Dapper, performance, architecture blueprint, system analysis, business logic, ASP.NET Core, dotnet testing, banking governance, safe Copilot skills, no secrets, secure review, testing, docs base, backend, database, release, MCP, Azure DevOps, internal knowledge, deep research.
