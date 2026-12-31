---
name: dotnet-design-pattern-review
description: "Review-only check of C#/.NET design: layering, DI, repository/provider/factory patterns, SOLID, testability, maintainability. Use for .NET code review or architecture-quality review of a service. Never edits code."
license: MIT
---

<!-- Generated from .github/skills/dotnet-design-pattern-review/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

> **Vendored** from `github/awesome-copilot@e2306b6` — `skills/dotnet-design-pattern-review/SKILL.md` (MIT, © GitHub, Inc.). See `.github/skills/THIRD_PARTY_NOTICES.md`. Upstream body below is unmodified; only the frontmatter `description` and this block were added.
>
> **Local overrides — these win over the upstream text below:**
>
> - Plan + human `APPROVED` before any file edit (BR-PLAN-001, `.github/governance/blocked-rules.md`). Review/analysis output needs no approval.
> - Repo stack: ASP.NET Core (.NET 8) controller → service → repository, **Dapper** over Npgsql / Microsoft.Data.SqlClient / Oracle. No EF Core. Existing patterns and `aspnet-core-governance` win over upstream examples.
> - Never introduce `Newtonsoft.Json`, a second DI/config/logging/serializer pattern, or new message strings — reuse existing Resource `*_MSG` keys.
> - Do not change running API contracts or shared models unless the task asks; add new members for new APIs.
> - No PAN/CVV/PIN/OTP/password/token/account-id/customer-id or production data in examples, logs, or reports.
> - Review only — never edit code from this skill.
> - "Required Design Patterns" upstream describe a sample project. Review against the **actual** repo architecture (controller → service → Dapper repository, existing Resource messages) and flag deviations from it, not absence of upstream patterns.
> - Report findings with `file:line`, severity (CRITICAL/HIGH/MEDIUM/LOW) and a concrete failure scenario; zero findings is a valid result.


# .NET/C# Design Pattern Review

Review the C#/.NET code in ${selection} for design pattern implementation and suggest improvements for the solution/project. Do not make any changes to the code, just provide a review.

## Required Design Patterns

- **Command Pattern**: Generic base classes (`CommandHandler<TOptions>`), `ICommandHandler<TOptions>` interface, `CommandHandlerOptions` inheritance, static `SetupCommand(IHost host)` methods
- **Factory Pattern**: Complex object creation service provider integration
- **Dependency Injection**: Primary constructor syntax, `ArgumentNullException` null checks, interface abstractions, proper service lifetimes
- **Repository Pattern**: Async data access interfaces provider abstractions for connections
- **Provider Pattern**: External service abstractions (database, AI), clear contracts, configuration handling
- **Resource Pattern**: ResourceManager for localized messages, separate .resx files (LogMessages, ErrorMessages)

## Review Checklist

- **Design Patterns**: Identify patterns used. Are Command Handler, Factory, Provider, and Repository patterns correctly implemented? Missing beneficial patterns?
- **Architecture**: Follow namespace conventions (`{Core|Console|App|Service}.{Feature}`)? Proper separation between Core/Console projects? Modular and readable?
- **.NET Best Practices**: Primary constructors, async/await with Task returns, ResourceManager usage, structured logging, strongly-typed configuration?
- **GoF Patterns**: Command, Factory, Template Method, Strategy patterns correctly implemented?
- **SOLID Principles**: Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion violations?
- **Performance**: Proper async/await, resource disposal, ConfigureAwait(false), parallel processing opportunities?
- **Maintainability**: Clear separation of concerns, consistent error handling, proper configuration usage?
- **Testability**: Dependencies abstracted via interfaces, mockable components, async testability, AAA pattern compatibility?
- **Security**: Input validation, secure credential handling, parameterized queries, safe exception handling?
- **Documentation**: XML docs for public APIs, parameter/return descriptions, resource file organization?
- **Code Clarity**: Meaningful names reflecting domain concepts, clear intent through patterns, self-explanatory structure?
- **Clean Code**: Consistent style, appropriate method/class size, minimal complexity, eliminated duplication?

## Improvement Focus Areas

- **Command Handlers**: Validation in base class, consistent error handling, proper resource management
- **Factories**: Dependency configuration, service provider integration, disposal patterns
- **Providers**: Connection management, async patterns, exception handling and logging
- **Configuration**: Data annotations, validation attributes, secure sensitive value handling
- **AI/ML Integration**: Semantic Kernel patterns, structured output handling, model configuration

Provide specific, actionable recommendations for improvements aligned with the project's architecture and .NET best practices.
