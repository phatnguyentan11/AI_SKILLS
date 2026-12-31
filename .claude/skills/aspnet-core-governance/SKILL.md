---
name: aspnet-core-governance
description: Use for ASP.NET Core, C#, controller-service-repository, Dapper/EF Core, middleware, dependency injection, API contracts, and .NET backend work.
version: 1.0.0
last_reviewed: 2026-05-21
---

<!-- Generated from .github/skills/aspnet-core-governance/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# ASP.NET Core Governance

## When To Use

Use when the repository is a .NET or ASP.NET Core service.

For deeper reference material, use `.github/skills/aspnet-core-governance/references/aspnet-core-service-patterns.md` after reading the actual codebase.

## Rules

- Read architecture and code standards docs first if present.
- Keep controller, service, repository, model, middleware, and configuration responsibilities separate.
- Use interfaces and existing DI registration pattern.
- Use `async/await`; never `.Result` or `.Wait()`.
- Use structured logging and never log secrets or PII.
- Use parameterized SQL and existing repository patterns.
- Keep auth attributes and authorization checks aligned with existing endpoints.
- Preserve response envelope and error-code conventions.
- Add tests using the existing framework and naming style.
