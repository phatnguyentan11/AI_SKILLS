# MCP Server Registry

Single source of truth for MCP servers approved for this package. Every MCP client config (`.vscode/mcp.json`, `.mcp.json`, Cloud Agent config) MUST reference entries here. Adding an entry requires Security + Architecture approval.

## Approved servers

| ID      | Name            | Source                                                                   | Transport               | Auth                                            | Default scope                                                                       | Data class                               | Owner          | Last review |
| ------- | --------------- | ------------------------------------------------------------------------ | ----------------------- | ----------------------------------------------- | ----------------------------------------------------------------------------------- | ---------------------------------------- | -------------- | ----------- |
| MCP-002 | playwright      | `npx @playwright/mcp@latest` (Microsoft, official)                       | stdio                   | none (local process)                            | Browser automation against `--allowed-origins` only; artifacts to `.artifacts/e2e/` | Test-only — must use sanitized seed data | User + QA lead | 2026-05-19  |
| MCP-003 | filesystem-docs | `npx @modelcontextprotocol/server-filesystem ./docs ./specs ./samples`   | stdio                   | none                                            | Read-only mount of `./docs`, `./specs`, `./samples` ONLY                            | Public docs                              | User           | 2026-05-19  |
| MCP-004 | github          | `npx -y @modelcontextprotocol/server-github` (or official GitHub-hosted) | stdio / streamable-http | GitHub App OIDC (CI) / PAT in OS keychain (dev) | Read repo metadata, issues, PRs; write only with explicit hook approval             | Internal                                 | User + DevOps  | 2026-05-19  |

## Forbidden by default

- `--allow-unrestricted-file-access` on any MCP server (blocked by `BR-MCP-001`).
- MCP servers without `--allowed-origins` allowlist when network-capable (blocked by `BR-MCP-002`).
- Servers from unverified sources outside the official MCP registry (blocked by `BR-MCP-003`).
- Inline credentials in any `.mcp.json` / `.vscode/mcp.json` (blocked by secret scan).

## Required fields when adding a new server

1. ID `MCP-NNN` (zero-padded, sequential).
2. Source URL and verification (signed npm package, official org, or internal repo).
3. Transport, auth model, default scope.
4. Data class (Public / Internal / Confidential / Restricted).
5. Approval owner + review date.
6. Reference to ADR or threat model entry.

## Review cadence

Quarterly. Every entry must be re-reviewed; stale entries (>180 days) are auto-revoked from the registry until re-approved.
