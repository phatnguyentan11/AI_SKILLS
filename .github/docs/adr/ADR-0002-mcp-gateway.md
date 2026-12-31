---
status: Proposed
date: 2026-05-19
deciders: User, Security architecture, Infra
supersedes: —
---

# ADR-0002: MCP Gateway for production runtime

## Context

The initial MCP toolbelt connects clients directly to MCP servers (Playwright, Filesystem, GitHub). This is acceptable for dev/local but is **not** a security boundary, per the spec and per the Playwright docs themselves. Banking-grade production needs:

- Centralized auth (OIDC against bank IdP).
- RBAC per agent/user/role.
- Rate limit + circuit breaker.
- Audit log to SIEM.
- Token vault (no long-lived PATs on workstations).
- IP allowlist + WAF in front.

## Options

| Option                                                  | Pros                      | Cons                                                    |
| ------------------------------------------------------- | ------------------------- | ------------------------------------------------------- |
| A. Direct client→server (current)                       | Simplest                  | No central control, no audit, tokens local              |
| B. Build in-house Gateway                               | Tailored                  | Build cost, ongoing maintenance, security review burden |
| C. Adopt OSS Gateway (ToolHive / mcp-guardian / Webrix) | Faster, community-audited | Vendor risk, needs deployment + ops                     |
| D. Use cloud MCP provider (e.g. Anthropic/Cloudflare)   | Managed                   | Data residency / banking compliance gap                 |

## Decision (proposed)

Option **C** — adopt an OSS MCP Gateway, deployed on internal VPC, behind WAF. Vendor TBD via spike (criteria: SSO/OIDC, RBAC, audit export, on-prem, MCP spec 2025-11-25 compliance, license compatible with bank policy).

Deploy after the Cloud Agent pilot proves direct-MCP is operationally viable.

## Consequences

**Positive**: defense in depth, centralized RBAC, audit, token rotation, ability to swap upstream MCP server without client churn.

**Negative**: Gateway becomes a SPOF — must be HA. Adds latency. Requires infra ownership.

## Rollback

Revert `.mcp.json` / `.vscode/mcp.json` to direct URLs. Workflows fall back to env-var tokens. Gateway can be redeployed independently.

## References

- ADR-0001
- `.github/skills/mcp-integration-governance/references/mcp-gateway-policy.md`
