# Project Documentation Management

Documentation should follow the current project's existing structure. Do not create roadmap, changelog, architecture, or standards documents just because this workflow mentions them; create or update them when the project already uses them, the user asks for them, or the implementation creates durable knowledge future contributors need.

## Discover Documentation Conventions

Before updating docs:

1. Inspect `./docs`, root README files, architecture notes, plans, changelogs, ADRs, package docs, and any product docs.
2. Identify canonical document names and ownership.
3. Prefer updating existing documents over creating new parallel documents.
4. If no convention exists, choose the smallest useful document and explain the choice.

## Common Documentation Types

- **Roadmap/status**: Tracks phases, milestones, progress, blockers, and delivery confidence.
- **Changelog/release notes**: Records user-visible changes, fixes, migrations, and breaking changes.
- **Architecture/ADR**: Captures durable technical decisions, trade-offs, boundaries, and diagrams.
- **Code standards**: Captures conventions that future code should follow.
- **Runbook/setup**: Captures commands, environment, deployment, rollback, and operations.
- **Feature docs**: Captures behavior, user workflows, APIs, or integration contracts.

## Update Triggers

Update or recommend docs when:

- A feature changes user behavior, public APIs, setup, deployment, or operations.
- A development phase or roadmap status changes.
- A significant bug, security issue, migration, or breaking change is resolved.
- Architecture, dependencies, ownership, timeline, or scope changes.
- A repeated decision or convention should be reused by future contributors.

Do not update docs for tiny internal changes that leave behavior and workflow unchanged.

## Update Protocol

1. Read the current relevant documents first.
2. Update only the affected sections.
3. Keep facts, assumptions, dates, versions, and links accurate.
4. Cross-reference plans, reports, PRs, or code paths when useful.
5. Keep writing concise and operational.
6. List unresolved questions at the end when they affect future work.

## Quality Check

- The documentation matches the actual implementation.
- The location follows project convention.
- The update helps a future human or agent act correctly.
- No secrets, credentials, internal tokens, or private data are included.
