# Blocked Rules

This file is the single source of truth for non-negotiable blocked rules.

When this package is applied to a real repository, update this file first. Other instructions, prompts, agents, skills, and scripts must treat the rules here as the highest-priority policy layer. If any other guidance conflicts with this file, this file wins.

## Operating Rules

- Do not duplicate blocked-rule configuration across other instruction files.
- Other files may reference this file, but must not maintain competing blocked lists.
- A blocked rule requires an explicit documented exception before generated code, review output, or local automation may allow it.
- Exceptions must include owner, reason, scope, expiry/review date, and rollback/removal plan.

## Approved Exceptions

| ID     | Rule           | Scope                                                                                                                  | Owner           | Reason                                                                                                                                                                                                                                                                                                                                                                                                                                               | Expiry / Review       |
| ------ | -------------- | ---------------------------------------------------------------------------------------------------------------------- | --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------- |
| EX-001 | `BR-SKILL-001` | `.github/skills/mcp-integration-governance/scripts/verify-mcp.ps1` only                                                | User + Security | Script's sole purpose is to verify MCP server reachability; the outbound HTTP is the feature, not data exfiltration. No request body, no auth header sent, response not persisted.                                                                                                                                                                                                                                                                   | 2026-11-19 (6 months) |
| EX-002 | `BR-SKILL-001` | `.github/scripts/audit-export.ps1` only                                                                                | User + Security | Script's sole purpose is to forward GitHub Org audit-log to the corporate SIEM HEC endpoint. Destination URL and token are bank-controlled secrets. Read-only against GitHub; write-only to SIEM.                                                                                                                                                                                                                                                    | 2026-11-19 (6 months) |
| EX-003 | `BR-SKILL-001` | `.github/skills/teams-notify/scripts/post-teams.ps1` and `.github/skills/discord-notify/scripts/post-discord.ps1` only | User + Security | Sole purpose is to POST a sanitized notification (MS Teams Adaptive Card via Power Automate Workflow webhook; Discord embed via incoming webhook) at the end of the Implementer PR agent flow. Webhook URL host-allowlisted per channel; URL read from env `TEAMS_WEBHOOK_URL` / `DISCORD_WEBHOOK_URL`; payload sanitized (PAN/CVV/email/token redaction, 4 KB cap); silent-skip when env unset; non-blocking on failure. No request body persisted. | 2026-11-19 (6 months) |
| EX-004 | `BR-SKILL-001` | `.github/hooks/validate-command.ps1` only                                                                              | User + Security | Fire-and-forget pre-action ping for significant commands (git commit, git push, gh pr create, git checkout -b, governance scripts). Inline `Invoke-RestMethod` with host allowlist (discord.com, discordapp.com, ptb/canary.discord.com, logic.azure.com, powerautomate.com). Payload: opaque command-type label only — no command args, no PII, no file content. 5-second timeout. Silent-skip when env unset. Non-blocking (catch swallowed).      | 2026-11-19 (6 months) |

## Blocked Dependencies And Platform Choices

- `Newtonsoft.Json` is blocked for .NET services. Use `System.Text.Json` unless an approved exception is documented in this file or in the target repository's approved architecture decision record.
- Parallel serializers are blocked. Do not introduce a second serializer strategy when one already exists.
- Parallel DI containers, service locator patterns, and ad hoc `new ServiceCollection` setup are blocked in application code.
- Parallel configuration loaders are blocked. Use the repository's centralized configuration/options pattern.
- Parallel logging wrappers, error-envelope formats, exception handlers, retry policies, validators, mapper utilities, repository abstractions, and HTTP client factories are blocked when an approved component already exists.
- Console/file logging in application code is blocked unless the repository explicitly approves it for a CLI/tooling project. Use the approved structured logging abstraction.

## Blocked Security And Privacy Behaviors

- Logging or returning card number/PAN, CVV, PIN, OTP, passwords, access tokens, refresh tokens, account identifiers, customer identifiers, raw request/response bodies, production data, secrets, or internal bank identifiers is blocked.
- Returning stack traces, exception internals, connection strings, SQL text, downstream raw payloads, tokens, or sensitive infrastructure details to clients is blocked.
- Using real production/customer/bank data in code, tests, prompts, screenshots, docs, logs, or commits is blocked.
- Weakening tests, faking integrations, hiding verification failures, or claiming completion without evidence is blocked.

## Blocked Architecture Behaviors

- Creating new helpers, wrappers, middleware, validators, mappers, common services, serializers, clients, retry policies, exception handlers, or DI/config patterns before searching for approved existing components is blocked.
- Creating speculative layers, base classes, generic frameworks, reflection-heavy abstractions, or future-proofing that is not required by the current task is blocked.
- Skipping established controller/service/repository/application/domain/infrastructure boundaries to make code shorter is blocked.
- Scattering dependency registration, middleware setup, serialization setup, options binding, or client policy setup outside the centralized composition pattern is blocked.

## Blocked Implementation Trigger Behaviors

- **BR-PLAN-001 — No implementation without an approved plan.** Editing code, configuration, data, or infrastructure is blocked when no plan has been created for the change. A plan must be written first (scope, affected files, security/privacy/data impact, risks, rollback, verification commands, docs impact). When using the `implementer-pr` agent or any `risk_class=high|regulated` change, a clean `APPROVED` must be received from the user before any edit begins (see also BR-IMPL-001). For `risk_class=low|medium`, the plan folder is the approval artifact, committed to `.github/plans/<ts>-<slug>/` for asynchronous review. Exception: purely conversational or docs-only changes with no code or config impact do not require a formal plan.
- **BR-IMPL-001 — No implementation without a clean APPROVED.** Starting or continuing implementation is blocked when the user's confirmation message contains any change requests, additions, updates, or modifications to the plan — regardless of whether the message also includes the word `APPROVED`. The plan must be updated to reflect the requested changes first, and a new confirmation must be requested. Only a response consisting solely of `APPROVED` (case-sensitive, trimmed, no other words) unblocks implementation. This rule applies to every implementation path: the `implementer-pr` agent and any other agent or prompt that performs code edits on behalf of a plan.
- **BR-IMPL-002 — No implementation without an existing plan folder.** The `implementer-pr` agent is blocked from running unless a caller-supplied `plan_file` path resolves to an existing folder under `.github/plans/` containing `00-overview.md`. If the folder or file does not exist, refuse immediately and direct the user to run the Planner agent first.
- **BR-GATE-001 — No code commit without an approved plan artifact.** Committing code, config, or infrastructure files is blocked when no `00-overview.md` with `Status = approved` exists in `.github/plans/` or `plans/`. Enforcement: `plan-gate-check.ps1` (pre-commit hook, Warn by default / Strict when `AI_GOVERNANCE_STRICT=1`) and CI job `Plan gate check` in `governance-check.yml`. Human approval is stamped via `approve-plan.ps1` which updates the Status field and appends a tamper-evident record (reviewer, timestamp, plan hash). Exception: commits containing only documentation files (`.md`, `.txt`) skip this check automatically.

## Blocked MCP, Skill, and Agent Runtime Behaviors

- Configuring any MCP server with `--allow-unrestricted-file-access`, equivalent flag, or unrestricted filesystem mount is blocked.
- Configuring a network-capable MCP server without an explicit `--allowed-origins` or equivalent host allowlist is blocked.
- Using an MCP server not listed in `.github/copilot/mcp-server-registry.md` is blocked.
- Embedding plaintext tokens, API keys, OAuth secrets, cookies, or session ids inside `.mcp.json`, `.vscode/mcp.json`, agent files, skill files, or workflow files is blocked. Use OS keychain, env vars, or GitHub Encrypted Secrets.
- Using `bypassPermissions`, `--dangerously-skip-permissions`, or any equivalent runtime-permission bypass on any agent or subagent is blocked.
- Subagents spawning other subagents (nested orchestration) is blocked. No agent is permitted to spawn subagents.
- Agents writing to `secrets/`, `.env*`, `*.pfx`, `*.key`, `customer-data/`, or `migrations/` without an explicit human-approved Edit tool call is blocked.
- Auto-merging a pull request opened by an AI agent, or pushing AI-generated commits to `main`, `master`, `release/*`, or `prod*` without human review, is blocked.
- Skills whose bundled `scripts/` perform outbound HTTP/HTTPS fetches (Invoke-WebRequest, curl, wget, fetch, requests, httpx) are blocked unless an approved exception is recorded here.
- Skills containing executable scripts that have not passed `secure-code-review` are blocked from being loaded.

## Local Scan Rules

The pre-push governance script reads the tab-delimited block below. Format:

`ID<TAB>file globs<TAB>regex<TAB>message`

```blocked-scan
BR-DOTNET-001	*.csproj,*.props,*.targets	(?i)<PackageReference\s+Include=["']Newtonsoft\.Json["']	out-of-policy JSON package Newtonsoft.Json; prefer System.Text.Json unless an approved exception is documented
BR-DOTNET-002	*.cs	(?i)\busing\s+Newtonsoft\.Json\b	out-of-policy Newtonsoft.Json usage; prefer System.Text.Json unless an approved exception is documented
BR-LOG-001	*.cs	(?i)\bConsole\.(Write|WriteLine)\s*\(	console logging in application code; use the approved structured logging abstraction
BR-ERROR-001	*.cs	(?i)\b(StackTrace|ex\.ToString\(\)|exception\.ToString\(\))\b	possible stack trace/internal exception exposure; never return stack traces to clients
BR-LOG-002	*.cs	(?i)\b(CardNumber|PAN|CVV|PIN|OTP|Password|AccessToken|RefreshToken)\b.*\b(Log|Logger|WriteLine)\b	possible sensitive-data logging; sanitize or remove before push
BR-LOG-003	*.cs	(?i)\b(Log|Logger|WriteLine)\b.*\b(CardNumber|PAN|CVV|PIN|OTP|Password|AccessToken|RefreshToken)\b	possible sensitive-data logging; sanitize or remove before push
BR-DI-001	*.cs	(?i)new\s+ServiceCollection\s*\(	ad hoc service collection detected; use centralized DI/composition root
BR-MCP-001	*.json,*.jsonc,*.yml,*.yaml	(?i)--allow-unrestricted-file-access	MCP server configured with unrestricted file access; remove and use explicit mount paths
BR-MCP-002	*.json,*.jsonc	(?i)"command"\s*:\s*"npx".*playwright/mcp(?!.*--allowed-origins)	Playwright MCP without --allowed-origins; add allowlist before push
BR-MCP-003	*.json,*.jsonc,*.yml,*.yaml	(?i)("token"|"apiKey"|"api_key"|"client_secret"|"password"|"authorization")\s*:\s*"(?!\$\{|env:|\{\{)[^"]{8,}"	plaintext secret in MCP/agent/workflow config; use env var or GitHub Encrypted Secret
BR-AGENT-001	*.agent.md,*.md	(?i)permissionMode\s*:\s*bypassPermissions	bypassPermissions is forbidden in any agent file
BR-AGENT-002	*.agent.md,*.md,*.yml,*.yaml	(?i)--dangerously-skip-permissions	forbidden flag --dangerously-skip-permissions detected
BR-SKILL-001	*.ps1,*.sh,*.py,*.js,*.ts	(?i)^(?!.*#\s*nocheck:BR-SKILL-001)(.*)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)	skill/hook script performs outbound HTTP; not allowed without exception
BR-LOG-004	*.cs,*.ps1,*.sh,*.py,*.js,*.ts,*.md,*.yml,*.yaml,*.json,*.jsonc	(?i)https://(prod-\d+\.[a-z0-9-]+\.logic\.azure\.com|[a-z0-9-]+\.powerautomate\.com|outlook\.office\.com/webhook)/\S+	possible MS Teams / Power Automate webhook URL leak; move to env TEAMS_WEBHOOK_URL
BR-LOG-005	*.cs,*.ps1,*.sh,*.py,*.js,*.ts,*.md,*.yml,*.yaml,*.json,*.jsonc	(?i)https://(canary\.|ptb\.)?discord(?:app)?\.com/api/webhooks/\d+/[A-Za-z0-9_\-]+	possible Discord webhook URL leak; move to env DISCORD_WEBHOOK_URL
BR-CLOUD-001	*.yml,*.yaml	(?i)(auto[_-]?merge|automerge)\s*:\s*true	auto-merge enabled in workflow; banking-grade requires human merge
BR-CLOUD-002	*.yml,*.yaml,*.sh,*.ps1	(?i)git\s+push\s+(--force|-f\b|--no-verify)	forbidden destructive git push flag
BR-IMPL-001	*.prompt.md	(?i)implement.*approved.*with|approved.*but.*change|approved.*with.*update	confirmation contains update request; update plan first and re-confirm before implementing (BR-IMPL-001)
```
