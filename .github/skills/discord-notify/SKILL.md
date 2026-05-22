---
name: discord-notify
description: Post a sanitized embed to a Discord channel via an incoming webhook. Reads webhook URL from env DISCORD_WEBHOOK_URL. Redacts secrets and PII patterns. Used in parallel with teams-notify as the final notification step of the Implementer PR agent flow. Triggered by "notify discord", "post to discord", or "send PR ping".
---

# discord-notify

## When to use

Final step of the Implementer PR agent flow, in parallel with (or as an alternative to) `teams-notify`. Sends a one-embed ping to the maintainer with the PR URL, title, risk class, and a one-line plan summary. If `DISCORD_WEBHOOK_URL` is unset, the loop silently skips this skill (no warning, no failure).

## What it does

1. Reads webhook URL from env `DISCORD_WEBHOOK_URL`. If absent, exits with `status=skipped` and no log output (silent skip).
2. Builds a minimal Discord embed payload (single embed): `title`, `url` (PR link), `description` (sanitized summary), `color` (severity-derived), `fields` (Risk, Time UTC), `footer`, `timestamp`.
3. Redacts before send: ANSI escape sequences, common secret patterns (PAN-like 13–19 digit runs, CVV 3–4 digit isolated tokens, bearer tokens, `xox[bap]-` Slack tokens, GitHub `gh[pousr]_` tokens, AWS `AKIA[0-9A-Z]{16}`, JWT triplets), email addresses (replaced with `<redacted-email>`), and anything matching the patterns in `.github/copilot/blocked-rules.md` `BR-LOG-002/003`.
4. Truncates the payload to 4 KB (Discord embed `description` ≤ 280 chars in our policy; embed total ≤ 6000 by platform, but we cap at 4 KB JSON for parity with Teams).
5. POSTs via `Invoke-RestMethod` to a Discord webhook host (allowlist: `discord.com`, `discordapp.com`, `ptb.discord.com`, `canary.discord.com`).
6. Returns HTTP status code. Non-2xx (including Discord 429 rate-limit) is a warning, not a failure of the parent loop.

## Hard rules

- Never log the webhook URL. Never embed it in commits, PR bodies, or chat.
- Never send PR body content beyond the sanitized one-line summary.
- Never include reviewer names, customer IDs, internal bank IDs, or secret-shaped strings.
- Network egress is limited to the Discord webhook host derived from the env var; verified by URL regex before POST.
- The accompanying script `scripts/post-discord.ps1` is the only place HTTP is performed. Covered by approved exception **EX-003** in `.github/copilot/blocked-rules.md` (BR-SKILL-001).
- Silent skip when env unset: no console output, no warning, no exit-code change. This is intentional per the Implementer PR agent step-8 contract.

## Inputs

- `-PrUrl` (string, required): must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
- `-Title` (string, required): max 200 chars, sanitized.
- `-RiskClass` (string, optional): one of `low`/`medium`/`high`/`regulated`. Default `low`.
- `-Summary` (string, optional): one-line plan summary, max 280 chars, sanitized.
- `-DryRun` (switch, optional): print payload to stdout, do not POST.

## Outputs

- `status`: `posted` / `skipped` / `warning`
- `http_status`: integer (when posted; 429 surfaces as warning)
- `payload_sha256`: of the sent JSON, for audit correlation in `.artifacts/agent-audit.jsonl`.

## References

- `scripts/post-discord.ps1`
- `.github/prompts/notify-discord.prompt.md`
- `.github/agents/implementer-pr.agent.md`
- `.github/skills/teams-notify/SKILL.md` (parallel sibling)
- `.github/copilot/blocked-rules.md` (EX-003, BR-LOG-005)
- Discord Developer Docs: "Execute Webhook" endpoint.
