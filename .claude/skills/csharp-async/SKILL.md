---
name: csharp-async
description: "C# async/await rules: Task vs ValueTask, cancellation tokens, Task.WhenAll, no .Result/.Wait()/async void, exception propagation. Use when writing or reviewing async .NET code or chasing thread-pool starvation and deadlocks."
license: MIT
---

<!-- Generated from .github/skills/csharp-async/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

> **Vendored** from `github/awesome-copilot@e2306b6` — `skills/csharp-async/SKILL.md` (MIT, © GitHub, Inc.). See `.github/skills/THIRD_PARTY_NOTICES.md`. Upstream body below is unmodified; only the frontmatter `description` and this block were added.
>
> **Local overrides — these win over the upstream text below:**
>
> - Plan + human `APPROVED` before any file edit (BR-PLAN-001, `.github/governance/blocked-rules.md`). Review/analysis output needs no approval.
> - Repo stack: ASP.NET Core (.NET 8) controller → service → repository, **Dapper** over Npgsql / Microsoft.Data.SqlClient / Oracle. No EF Core. Existing patterns and `aspnet-core-governance` win over upstream examples.
> - Never introduce `Newtonsoft.Json`, a second DI/config/logging/serializer pattern, or new message strings — reuse existing Resource `*_MSG` keys.
> - Do not change running API contracts or shared models unless the task asks; add new members for new APIs.
> - No PAN/CVV/PIN/OTP/password/token/account-id/customer-id or production data in examples, logs, or reports.
> - `ConfigureAwait(false)` is unnecessary in ASP.NET Core application code; keep existing repo convention.
> - Pass `CancellationToken` through Dapper calls via `CommandDefinition` when the call path already has a token.


# C# Async Programming Best Practices

Your goal is to help me follow best practices for asynchronous programming in C#.

## Naming Conventions

- Use the 'Async' suffix for all async methods
- Match method names with their synchronous counterparts when applicable (e.g., `GetDataAsync()` for `GetData()`)

## Return Types

- Return `Task<T>` when the method returns a value
- Return `Task` when the method doesn't return a value
- Consider `ValueTask<T>` for high-performance scenarios to reduce allocations
- Avoid returning `void` for async methods except for event handlers

## Exception Handling

- Use try/catch blocks around await expressions
- Avoid swallowing exceptions in async methods
- Use `ConfigureAwait(false)` when appropriate to prevent deadlocks in library code
- Propagate exceptions with `Task.FromException()` instead of throwing in async Task returning methods

## Performance

- Use `Task.WhenAll()` for parallel execution of multiple tasks
- Use `Task.WhenAny()` for implementing timeouts or taking the first completed task
- Avoid unnecessary async/await when simply passing through task results
- Consider cancellation tokens for long-running operations

## Common Pitfalls

- Never use `.Wait()`, `.Result`, or `.GetAwaiter().GetResult()` in async code
- Avoid mixing blocking and async code
- Don't create async void methods (except for event handlers)
- Always await Task-returning methods

## Implementation Patterns

- Implement the async command pattern for long-running operations
- Use async streams (IAsyncEnumerable<T>) for processing sequences asynchronously
- Consider the task-based asynchronous pattern (TAP) for public APIs

When reviewing my C# code, identify these issues and suggest improvements that follow these best practices.
