---
name: dotnet-testing
description: Use for .NET test planning, xUnit/NUnit/MSTest style, regression coverage, integration tests, and verification commands.
version: 1.0.0
last_reviewed: 2026-05-21
---

<!-- Generated from .ai/skills/dotnet-testing/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# Dotnet Testing

## When To Use

Use for .NET or ASP.NET Core test design and verification.

## Rules

- Discover existing test framework before writing tests.
- Prefer Arrange/Act/Assert.
- Name tests by behavior and expected result.
- Cover business success, validation failure, auth failure, downstream failure, and edge cases.
- Add regression tests for bugs.
- Use mocks only for legitimate external boundaries.
- Run `dotnet build` and relevant `dotnet test` commands and report the real passed, failed and skipped counts. If they cannot run, report `NOT RUN`, the reason and the exact commands (BR-TEST-001). A build is not a test result.
