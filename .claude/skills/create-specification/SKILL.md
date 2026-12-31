---
name: create-specification
description: "Turn a BRS/requirement into an AI-ready markdown specification (requirements REQ-xxx, constraints, interfaces, acceptance criteria). Use after reading a BRS when the user wants a spec or tech requirement doc. Not for gap analysis against code (use brs-gap-analysis)."
license: MIT
---

<!-- Generated from .ai/skills/create-specification/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

> **Vendored** from `github/awesome-copilot@e2306b6` — `skills/create-specification/SKILL.md` (MIT, © GitHub, Inc.). See `.claude/skills/THIRD_PARTY_NOTICES.md`. Upstream body below is unmodified; only the frontmatter `description` and this block were added.
>
> **Local overrides — these win over the upstream text below:**
>
> - Plan + human `APPROVED` before any file edit (BR-PLAN-001, `.ai/governance/blocked-rules.md`). Review/analysis output needs no approval.
> - Repo stack: ASP.NET Core (.NET 8) controller → service → repository, **Dapper** over Npgsql / Microsoft.Data.SqlClient / Oracle. No EF Core. Existing patterns and `aspnet-core-governance` win over upstream examples.
> - Never introduce `Newtonsoft.Json`, a second DI/config/logging/serializer pattern, or new message strings — reuse existing Resource `*_MSG` keys.
> - Do not change running API contracts or shared models unless the task asks; add new members for new APIs.
> - No PAN/CVV/PIN/OTP/password/token/account-id/customer-id or production data in examples, logs, or reports.
> - Input usually comes from `brs-document-reading` output; cite BRS cells as `<sheet>!R<row>`.
> - Save to `docs/tasks/<task>/spec/spec-*.md` next to the source BRS, not `/spec/`, unless the user names a path.
> - Write only confirmed requirements, each with its source. Anything unclear goes to an "Open questions" list, not into a requirement or an assumption; do not suggest business rules (BR-REQ-001, BR-REQ-002).
> - Section 6 (Test Automation): state the test framework the target service actually uses (often none); do not prescribe MSTest/FluentAssertions/Moq.
> - Diagrams use Mermaid per `markdown-report-charts`.


# Create Specification

Your goal is to create a new specification file for `${input:SpecPurpose}`.

The specification file must define the requirements, constraints, and interfaces for the solution components in a manner that is clear, unambiguous, and structured for effective use by Generative AIs. Follow established documentation standards and ensure the content is machine-readable and self-contained.

## Best Practices for AI-Ready Specifications

- Use precise, explicit, and unambiguous language.
- Clearly distinguish between requirements, constraints, and recommendations.
- Use structured formatting (headings, lists, tables) for easy parsing.
- Avoid idioms, metaphors, or context-dependent references.
- Define all acronyms and domain-specific terms.
- Include examples and edge cases where applicable.
- Ensure the document is self-contained and does not rely on external context.

The specification should be saved in the `/spec/` directory and named according to the following convention: `spec-[a-z0-9-]+.md`, where the name should be descriptive of the specification's content and starting with the highlevel purpose, which is one of [schema, tool, data, infrastructure, process, architecture, or design].

The specification file must be formatted in well formed Markdown.

Specification files must follow the template below, ensuring that all sections are filled out appropriately. The front matter for the markdown should be structured correctly as per the example following:

```md
---
title: [Concise Title Describing the Specification's Focus]
version: [Optional: e.g., 1.0, Date]
date_created: [YYYY-MM-DD]
last_updated: [Optional: YYYY-MM-DD]
owner: [Optional: Team/Individual responsible for this spec]
tags: [Optional: List of relevant tags or categories, e.g., `infrastructure`, `process`, `design`, `app` etc]
---

# Introduction

[A short concise introduction to the specification and the goal it is intended to achieve.]

## 1. Purpose & Scope

[Provide a clear, concise description of the specification's purpose and the scope of its application. State the intended audience and any assumptions.]

## 2. Definitions

[List and define all acronyms, abbreviations, and domain-specific terms used in this specification.]

## 3. Requirements, Constraints & Guidelines

[Explicitly list all requirements, constraints, rules, and guidelines. Use bullet points or tables for clarity.]

- **REQ-001**: Requirement 1
- **SEC-001**: Security Requirement 1
- **[3 LETTERS]-001**: Other Requirement 1
- **CON-001**: Constraint 1
- **GUD-001**: Guideline 1
- **PAT-001**: Pattern to follow 1

## 4. Interfaces & Data Contracts

[Describe the interfaces, APIs, data contracts, or integration points. Use tables or code blocks for schemas and examples.]

## 5. Acceptance Criteria

[Define clear, testable acceptance criteria for each requirement using Given-When-Then format where appropriate.]

- **AC-001**: Given [context], When [action], Then [expected outcome]
- **AC-002**: The system shall [specific behavior] when [condition]
- **AC-003**: [Additional acceptance criteria as needed]

## 6. Test Automation Strategy

[Define the testing approach, frameworks, and automation requirements.]

- **Test Levels**: Unit, Integration, End-to-End
- **Frameworks**: MSTest, FluentAssertions, Moq (for .NET applications)
- **Test Data Management**: [approach for test data creation and cleanup]
- **CI/CD Integration**: [automated testing in GitHub Actions pipelines]
- **Coverage Requirements**: [minimum code coverage thresholds]
- **Performance Testing**: [approach for load and performance testing]

## 7. Rationale & Context

[Explain the reasoning behind the requirements, constraints, and guidelines. Provide context for design decisions.]

## 8. Dependencies & External Integrations

[Define the external systems, services, and architectural dependencies required for this specification. Focus on **what** is needed rather than **how** it's implemented. Avoid specific package or library versions unless they represent architectural constraints.]

### External Systems
- **EXT-001**: [External system name] - [Purpose and integration type]

### Third-Party Services
- **SVC-001**: [Service name] - [Required capabilities and SLA requirements]

### Infrastructure Dependencies
- **INF-001**: [Infrastructure component] - [Requirements and constraints]

### Data Dependencies
- **DAT-001**: [External data source] - [Format, frequency, and access requirements]

### Technology Platform Dependencies
- **PLT-001**: [Platform/runtime requirement] - [Version constraints and rationale]

### Compliance Dependencies
- **COM-001**: [Regulatory or compliance requirement] - [Impact on implementation]

**Note**: This section should focus on architectural and business dependencies, not specific package implementations. For example, specify "OAuth 2.0 authentication library" rather than "Microsoft.AspNetCore.Authentication.JwtBearer v6.0.1".

## 9. Examples & Edge Cases

    ```code
    // Code snippet or data example demonstrating the correct application of the guidelines, including edge cases
    ```

## 10. Validation Criteria

[List the criteria or tests that must be satisfied for compliance with this specification.]

## 11. Related Specifications / Further Reading

[Link to related spec 1]
[Link to relevant external documentation]

```
