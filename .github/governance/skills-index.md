# Curated Skills Index

Purpose: document which skills are promoted into `.github/skills` and why.

## Promotion Criteria

A skill is promoted only when it is:

- truly useful for Copilot-assisted development
- reviewed and rewritten as Copilot-native Markdown
- free of shell scripts, browser automation, generated assets, credentials, or tool-specific side effects
- clear about when to use it
- compatible with banking governance
- safe to move as part of the standalone `.github/` package

## Promoted Skills

| Skill                      | Path                                                 | Why included                                                                                                        |
| -------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Banking Grade Engineering  | `.github/skills/banking-grade-engineering/SKILL.md`  | Core regulated-delivery policy                                                                                      |
| System Analysis            | `.github/skills/system-analysis/SKILL.md`            | Architecture, flow, dependencies, and blast-radius analysis                                                         |
| Business Logic Analysis    | `.github/skills/business-logic-analysis/SKILL.md`    | Business rules, invariants, roles, data contracts, and state transitions                                            |
| Planning Governance        | `.github/skills/planning-governance/SKILL.md`        | Mandatory plan-before-dev behavior                                                                                  |
| Secure Code Review         | `.github/skills/secure-code-review/SKILL.md`         | Line-by-line review, security, privacy, data integrity                                                              |
| Testing Verification       | `.github/skills/testing-verification/SKILL.md`       | Evidence-based verification and no fake passing                                                                     |
| Docs Base Maintenance      | `.github/skills/docs-base-maintenance/SKILL.md`      | Required docs updates after changes                                                                                 |
| Root Cause Debugging       | `.github/skills/root-cause-debugging/SKILL.md`       | Reproduce, trace, fix root cause, add regression coverage                                                           |
| Backend API Governance     | `.github/skills/backend-api-governance/SKILL.md`     | API, auth, validation, error, observability controls                                                                |
| Database Data Integrity    | `.github/skills/database-data-integrity/SKILL.md`    | Migrations, transactions, idempotency, rollback                                                                     |
| Release DevOps Governance  | `.github/skills/release-devops-governance/SKILL.md`  | CI, release, environment, deployment safety                                                                         |
| ASP.NET Core Governance    | `.github/skills/aspnet-core-governance/SKILL.md`     | Controller-service-repository, DI, auth, logging, async, repository rules                                           |
| Dotnet Testing             | `.github/skills/dotnet-testing/SKILL.md`             | .NET test discovery, xUnit-style regression coverage, dotnet verification                                           |
| MCP Integration Governance | `.github/skills/mcp-integration-governance/SKILL.md` | Azure DevOps, Slack, database schema, and enterprise MCP connector controls                                         |
| Deep Research Governance   | `.github/skills/deep-research-governance/SKILL.md`   | Source-backed research, architecture comparison, and ADR-ready reports                                              |
| E2E Evidence               | `.github/skills/e2e-evidence/SKILL.md`               | Capture Playwright artifacts and run PII heuristic under `.artifacts/e2e/`                                          |
| Teams Notify               | `.github/skills/teams-notify/SKILL.md`               | Post a sanitized Adaptive Card to MS Teams via Power Automate Workflow webhook                                      |
| Discord Notify             | `.github/skills/discord-notify/SKILL.md`             | Post a sanitized embed to Discord via incoming webhook (parallel sibling of teams-notify)                           |
| BRS Document Reading       | `.github/skills/brs-document-reading/SKILL.md`       | Read `.xlsx`/`.docx` BRS without Python: bundled read-only PowerShell scripts (built-in .NET zip + XML, no network) |
| BRS Gap Analysis           | `.github/skills/brs-gap-analysis/SKILL.md`           | BRS/CR vs source code traceability: Done / Partial / Missing / Unclear with cell + `file:line` evidence             |
| Markdown Report Charts     | `.github/skills/markdown-report-charts/SKILL.md`     | Markdown report skeleton + Mermaid charts/diagrams (pie, xychart, sequence, flowchart, gantt)                       |

## Vendored .NET Skills

Copied at a pinned commit from Microsoft `dotnet/skills` and GitHub `github/awesome-copilot` (MIT). Each file starts with a **Local overrides** block (APPROVED gate, Dapper not EF Core, no Newtonsoft.Json, reuse Resource `*_MSG`, no PII) that wins over the upstream text. Provenance and licenses: `.github/skills/THIRD_PARTY_NOTICES.md`.

| Skill                            | Path                                                       | Use for                                                  |
| -------------------------------- | ---------------------------------------------------------- | -------------------------------------------------------- |
| C# Refactoring                   | `.github/skills/csharp-refactoring/SKILL.md`               | Behavior-preserving refactor with build verification     |
| .NET Best Practices              | `.github/skills/dotnet-best-practices/SKILL.md`            | Writing/reviewing service, controller, repository code   |
| C# Async                         | `.github/skills/csharp-async/SKILL.md`                     | async/await correctness, cancellation, blocking calls    |
| .NET Design Pattern Review       | `.github/skills/dotnet-design-pattern-review/SKILL.md`     | Review-only design/SOLID/layering check                  |
| Create Specification             | `.github/skills/create-specification/SKILL.md`             | BRS → AI-ready spec under `docs/tasks/<task>/spec/`         |
| SQL Code Review                  | `.github/skills/sql-code-review/SKILL.md`                  | SQL/Dapper injection, parameterization, anti-patterns    |
| PostgreSQL Code Review           | `.github/skills/postgresql-code-review/SKILL.md`           | PostgreSQL functions/queries in the database scripts     |
| SQL Optimization                 | `.github/skills/sql-optimization/SKILL.md`                 | Slow query / index / pagination analysis (read-only)     |
| PostgreSQL Optimization          | `.github/skills/postgresql-optimization/SKILL.md`          | EXPLAIN, index types, pg_stat_statements (non-prod only) |
| Architecture Blueprint Generator | `.github/skills/architecture-blueprint-generator/SKILL.md` | System/service architecture docs into `docs/system/`        |

Already provided by the C# Dev Kit extension (not vendored, to avoid duplicates): `dotnet-webapi`, `analyzing-dotnet-performance`, `run-tests`.

Evaluated and rejected (2026-11-03):

| Candidate                                                                 | Reason                                             |
| ------------------------------------------------------------------------- | -------------------------------------------------- |
| `convert-excel-to-md`, `convert-word-to-md`, `acquire-codebase-knowledge` | Require Python (+ markitdown)                      |
| `review-and-refactor`                                                     | Edits code without asking (violates APPROVED gate) |
| `optimizing-ef-core-queries`                                              | Repo uses Dapper, not EF Core                      |
| `csharp-expert`                                                           | Marketplace router only                            |
| `microbenchmarking`, dotnet test skills                                   | Need NuGet install; services have no test projects |

## Excluded Categories

The following categories are intentionally not promoted as raw skills:

- skills requiring shell scripts or package installs
- browser automation or local GUI control
- media generation or processing pipelines
- document binary manipulation scripts
- provider-specific financial-network scripts
- broad external-research automation
- template/demo skills without governance value

These can be added later only after a bank-approved tool and data-risk review.

## Reference Migration Decision

The old package used `skills/<skill>/references/` for detailed docs. This package does not copy those folders one-to-one. Raw references were reviewed and either:

- condensed into focused `SKILL.md` rules
- moved into `.github/governance/references/` as sanitized RAG-friendly knowledge
- rejected because they depended on scripts, package installs, hooks, local paths, `.env` files, provider-specific commands, or project-specific identifiers

This keeps skills safe to trigger while preserving enough deep context for Copilot to reason about system analysis, ASP.NET Core patterns, data/integration flows, debugging, and review.

## Retrieval Keywords

curated skills, promoted skills, BRS, Excel, xlsx, docx, gap analysis, traceability, Mermaid, report, chart, refactor, C#, async, SQL review, PostgreSQL, Dapper, performance, architecture blueprint, system analysis, business logic, ASP.NET Core, dotnet testing, banking governance, safe Copilot skills, no scripts, no secrets, secure review, testing, docs base, backend, database, release, MCP, Azure DevOps, internal knowledge, deep research.
