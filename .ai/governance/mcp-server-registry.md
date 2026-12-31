# MCP Server Registry

Single source of truth for MCP servers approved for this package. Every MCP client config (`.vscode/mcp.json`, `.mcp.json`, target-project config) MUST reference entries here. Adding an entry requires Security + Architecture approval.

## Approved servers

None. The package ships with empty MCP configs, so the agent uses its built-in tools and the servers the user enabled in their own client. Add a row here before adding a server to `.mcp.json` or `.vscode/mcp.json`.

| ID | Name | Source | Transport | Auth | Default scope | Data class | Owner | Approved on |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |

## Forbidden by default

- `--allow-unrestricted-file-access` on any MCP server (blocked by `BR-MCP-001`).
- MCP servers without `--allowed-origins` allowlist when network-capable (blocked by `BR-MCP-002`).
- Servers from unverified sources outside the official MCP registry (policy, checked in review).
- Inline credentials in any `.mcp.json` / `.vscode/mcp.json` (blocked by `BR-MCP-003`).

CI does not compare the MCP configuration with this registry. The reviewer checks that every configured server has a row here.

## Required fields when adding a new server

1. ID `MCP-NNN` (zero-padded, sequential).
2. Source URL and verification (signed npm package, official org, or internal repo).
3. Transport, auth model, default scope.
4. Data class (Public / Internal / Confidential / Restricted).
5. Approval owner + review date.
6. Reference to ADR or threat model entry.

## Review cadence

Quarterly. Every entry must be re-reviewed; treat an entry older than 180 days as not approved until it is reviewed. Nothing removes it automatically.
