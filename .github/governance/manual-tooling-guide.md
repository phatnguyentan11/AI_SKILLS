# Manual Tooling Guide

Purpose: define safe fallbacks when Copilot cannot directly execute a tool.

## Rule

If Copilot cannot execute an action directly, provide:

- exact command
- working directory
- expected success signal
- failure output to paste back
- next step after success or failure

## Terminal

Use `/terminal` or a VS Code terminal when available.

Template:

```text
Run from repository root:
[command]

Success means:
[expected output]

If it fails, paste:
- command
- full error
- first stack trace
```

## Governance Check

Run manually (CI `governance-check.yml` runs it in Strict mode):

```powershell
.github\scripts\pre-push-governance-check.ps1 -Mode Warn
```

It checks package structure, `SKILL.md` inventory, YAML frontmatter, likely secrets, and conditional .NET restore/build/format/test/dependency audit when a target repository contains `.sln` or `.csproj` files.

## Claude Code Copy

After changing instructions, agents or skills:

```powershell
powershell -File .github\scripts\sync-claude.ps1
powershell -File .github\scripts\sync-claude.ps1 -Check
```

Success means `[sync-claude] OK`.

## Agent Hooks

If a hook blocks a call, read the reason it prints and fix the cause: send `APPROVED` for a presented plan, use a safer command, or replace the secret with an environment variable. Test the hooks with:

```powershell
powershell -File .github\scripts\tests\governance-selftest.ps1
```

## GitHub CLI

Use for issues, CI, and workflow logs when authenticated.

```bash
gh auth status
gh run list --limit 10
gh run view <run-id> --log-failed
```

## MCP

Copilot flow:

No server is configured by this package.

1. Ask whether the MCP server is enabled and approved for the repository.
2. If enabled, use the exposed tool.
3. If unavailable, ask the user to paste output or provide a manual fallback.
4. Continue with repository context.

### Azure DevOps

Use Azure DevOps MCP only for approved `dev.azure.com` organizations, projects, repositories, teams, and domains.

Default to read-only:

- read Azure Boards work item context
- read related Azure Repos, Azure Wiki, and Azure Pipelines metadata when needed
- summarize only decision-relevant details

Do not update work items, create branches, create pull requests, post comments, queue pipelines, or export broad logs without explicit approval.

Manual fallback:

```text
Ask the user to paste:
- dev.azure.com work item URL or ID
- title and description
- acceptance criteria
- relevant links
- current state, priority, and tags
```

### Slack

Use only approved channels or threads. Do not read private messages, export broad channel history, or post messages unless explicitly approved.

### Database Schema

Use read-only metadata only: schemas, tables, columns, indexes, constraints, stored procedure signatures, and migration history. Do not query row data or run DML/DDL without approval.

## Browser And UI Verification

Use browser DevTools, Playwright, screenshots, or enabled MCP tools only when approved.

Check:

- desktop and mobile viewport
- loading, empty, error, and success states
- keyboard navigation and focus
- text overflow and layout shifts
- console and network errors
- sensitive data exposure in UI and logs

## Database

- Never ask for production credentials in chat.
- Prefer read-only inspection first.
- Require backups and explicit approval for destructive operations.

Examples:

```bash
psql "$DATABASE_URL" -c "\dt"
psql "$DATABASE_URL" -c "EXPLAIN ANALYZE <query>;"
```

## Retrieval Keywords

manual tooling, terminal, GitHub CLI, gh, MCP, Azure DevOps, dev.azure.com, Slack, database schema, browser verification, Playwright, psql, fallback, banking governance.
