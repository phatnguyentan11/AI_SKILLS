# Copilot Package Assessment

Reviewed on 2026-05-13. Updated on 2026-12-31 for hooks, install and MCP.

## Overall Assessment

This `.github/` package is now structured as a standalone, banking-grade GitHub Copilot base.

## Strengths

- Uses official Copilot resource families: instructions, prompts, agents, and skills.
- Keeps all required package files under `.github/`.
- Promotes only curated skills.
- Adds strong system-analysis and codebase-fit guidance for reading, explaining, checking logic, debugging, and preserving business flow.
- Adds ASP.NET Core and dotnet testing governance.
- Adds a governance check script (CI or manual) for package validation, secret pattern scanning, and conditional .NET restore/build/format/test/dependency audit.
- Adds banking-grade gates for planning, verification, line review, docs updates, rollback, and sensitive-data handling.
- Removes payment-specific and web-frontend-specific guidance because they are outside the current project scope.
- Adds Azure DevOps MCP, internal knowledge, and deep research governance without storing connector secrets or enabling write operations by default.
- Keeps credentials out of skills; bundled skill scripts are read-only or covered by a documented exception.
- Blocks unapproved edits, dangerous commands and secrets before a tool runs, through three agent hooks in `.github/hooks/`.

## Remaining Risks

- No target application stack is known yet.
- ASP.NET/.NET guidance is included but should be treated as conditional path guidance, not universal architecture.
- Governance checks run in CI (`governance-check.yml`) or manually via `.github/scripts/pre-push-governance-check.ps1`; there are no local git hooks. Agent hooks do not cover files written through shell commands.
- The package ships without CODEOWNERS and cannot enforce branch protection; no second reviewer is mandatory.
- Secret scanning and dependency checks are provided as local warning checks; target repositories still need CI enforcement if they require server-side gates.
- Human accountable review remains mandatory for regulated banking code.
- External connectors such as Azure DevOps, Slack, database schema readers, private knowledge sources, and Deep Research require enterprise approval before use.

## Required Target-Repo Hardening

- Add CODEOWNERS when the target project has more than one maintainer.
- Enable branch protection and server-side CI later if the target repository needs enforced gates beyond local warnings.
- Add protected branch rules and mandatory human review.
- Add stack-specific path instructions once the real codebase is known.
- Add project-specific business glossary, role matrix, API contracts, and system architecture docs in the target repository.
- Add data-classification and logging standards specific to the bank.
- Add project-specific MCP connector registry and knowledge source register after enterprise owners approve the tools.

## Retrieval Keywords

Copilot assessment, banking-grade Copilot, standalone `.github`, regulated engineering, code review, docs base, plan before dev, enterprise governance.
