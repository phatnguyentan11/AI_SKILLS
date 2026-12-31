---
name: dotnet-best-practices
description: "Check .NET/C# code against best practices (DI lifetimes, async, logging, configuration, validation, disposal, SOLID) when writing or reviewing service/controller/repository code. Not for SQL review (use sql-code-review) or refactoring execution (use csharp-refactoring)."
license: MIT
---

<!-- Generated from .github/skills/dotnet-best-practices/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

> **Vendored** from `github/awesome-copilot@e2306b6` — `skills/dotnet-best-practices/SKILL.md` (MIT, © GitHub, Inc.). See `.github/skills/THIRD_PARTY_NOTICES.md`. Upstream body below is unmodified; only the frontmatter `description` and this block were added.
>
> **Local overrides — these win over the upstream text below:**
>
> - Plan + human `APPROVED` before any file edit (BR-PLAN-001, `.github/governance/blocked-rules.md`). Review/analysis output needs no approval.
> - Repo stack: ASP.NET Core (.NET 8) controller → service → repository, **Dapper** over Npgsql / Microsoft.Data.SqlClient / Oracle. No EF Core. Existing patterns and `aspnet-core-governance` win over upstream examples.
> - Never introduce `Newtonsoft.Json`, a second DI/config/logging/serializer pattern, or new message strings — reuse existing Resource `*_MSG` keys.
> - Do not change running API contracts or shared models unless the task asks; add new members for new APIs.
> - No PAN/CVV/PIN/OTP/password/token/account-id/customer-id or production data in examples, logs, or reports.
> - `${selection}` = the files/classes in the current task scope.
> - Upstream sections written for a sample app are **suggestions only** here: Command Handler base classes, `{Core|Console|App|Service}.{Feature}` namespaces, Semantic Kernel, primary-constructor DI, MSTest/FluentAssertions/Moq. Follow what the target service already does.
> - `ConfigureAwait(false)` is unnecessary in ASP.NET Core application code; use it only in shared libraries if the repo already does.


# .NET/C# Best Practices

Your task is to ensure .NET/C# code in ${selection} meets the best practices specific to this solution/project. This includes:

## Documentation & Structure

- Create comprehensive XML documentation comments for all public classes, interfaces, methods, and properties
- Include parameter descriptions and return value descriptions in XML comments
- Follow the established namespace structure: {Core|Console|App|Service}.{Feature}

## Design Patterns & Architecture

- Use primary constructor syntax for dependency injection (e.g., `public class MyClass(IDependency dependency)`)
- Implement the Command Handler pattern with generic base classes (e.g., `CommandHandler<TOptions>`)
- Use interface segregation with clear naming conventions (prefix interfaces with 'I')
- Follow the Factory pattern for complex object creation.

## Dependency Injection & Services

- Use constructor dependency injection with null checks via ArgumentNullException
- Register services with appropriate lifetimes (Singleton, Scoped, Transient)
- Use Microsoft.Extensions.DependencyInjection patterns
- Implement service interfaces for testability

## Resource Management & Localization

- Use ResourceManager for localized messages and error strings
- Separate LogMessages and ErrorMessages resource files
- Access resources via `_resourceManager.GetString("MessageKey")`

## Async/Await Patterns

- Use async/await for all I/O operations and long-running tasks
- Return Task or Task<T> from async methods
- Use ConfigureAwait(false) where appropriate
- Handle async exceptions properly

## Testing Standards

- Use MSTest framework with FluentAssertions for assertions
- Follow AAA pattern (Arrange, Act, Assert)
- Use Moq for mocking dependencies
- Test both success and failure scenarios
- Include null parameter validation tests

## Configuration & Settings

- Use strongly-typed configuration classes with data annotations
- Implement validation attributes (Required, NotEmptyOrWhitespace)
- Use IConfiguration binding for settings
- Support appsettings.json configuration files

## Semantic Kernel & AI Integration

- Use Microsoft.SemanticKernel for AI operations
- Implement proper kernel configuration and service registration
- Handle AI model settings (ChatCompletion, Embedding, etc.)
- Use structured output patterns for reliable AI responses

## Error Handling & Logging

- Use structured logging with Microsoft.Extensions.Logging
- Include scoped logging with meaningful context
- Throw specific exceptions with descriptive messages
- Use try-catch blocks for expected failure scenarios

## Performance & Security

- Use C# 12+ features and .NET 8 optimizations where applicable
- Implement proper input validation and sanitization
- Use parameterized queries for database operations
- Follow secure coding practices for AI/ML operations

## Code Quality

- Ensure SOLID principles compliance
- Avoid code duplication through base classes and utilities
- Use meaningful names that reflect domain concepts
- Keep methods focused and cohesive
- Implement proper disposal patterns for resources
