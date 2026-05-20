# MCP Gateway Policy

Production runtime requirement for the MCP toolbelt. See `ADR-0002` for vendor decision.

## Mandatory controls

1. **OIDC SSO** to bank IdP. No standalone Gateway accounts.
2. **RBAC** per agent identity (cloud-orchestrator vs e2e-tester) + per user.
3. **Token vault**: upstream MCP server credentials stored in Gateway, never in client config.
4. **Rate limit**: per-identity per-server per-minute.
5. **Audit log**: every MCP call recorded with `actor, server, tool, args_summary (no secrets), result_status, ts`. Forward to SIEM.
6. **IP allowlist + WAF** in front of Gateway.
7. **Schema validation**: reject MCP requests not conforming to spec 2025-11-25.
8. **Tool allowlist** per role.
9. **HA deploy**: 2+ replicas; health endpoint consumed by `.github/hooks/session-start-check.ps1`.
10. **Quarterly review**: vendor patch level, CVE list, audit log sample.

## Migration from direct-MCP to Gateway

- `.vscode/mcp.json` / `.mcp.json` URLs change from direct to Gateway (`https://mcp-gw.bank.internal/<server>`).
- Auth changes from per-user OAuth to OIDC redirect via Gateway.
- Update `.github/copilot/mcp-server-registry.md` entries: set `transport` to `gateway`.

## Hard prohibitions

- No bypass route from client to upstream MCP once Gateway is in production for that environment.
- No long-lived PATs in CI; CI uses OIDC token exchange against Gateway.
- No Gateway admin UI exposure outside Bank zero-trust perimeter.
