---
name: discord-notify
description: Post a sanitized embed to a Discord channel via an incoming webhook. Reads webhook URL from env DISCORD_WEBHOOK_URL. Redacts secrets and PII patterns. Used in parallel with teams-notify. Triggered by "notify discord", "post to discord", or "send PR ping".
argument-hint: "[pr_url, title, status, risk_class, summary]"
---

<!-- Generated from .ai/skills/discord-notify/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# discord-notify

## When to use

Run on request, in parallel with (or as an alternative to) `teams-notify`. Sends a one-embed ping to the maintainer with the PR URL, title, risk class, and a one-line plan summary. If `DISCORD_WEBHOOK_URL` is unset, this skill silently skips (no warning, no failure).

## What it does

1. Reads webhook URL from env `DISCORD_WEBHOOK_URL`. If absent, exits with `status=skipped` and no log output (silent skip).
2. Builds a minimal Discord embed payload (single embed): `title`, `url` (PR link), `description` (sanitized summary), `color` (severity-derived), `fields` (Risk, Time UTC), `footer`, `timestamp`.
3. Redacts before send: ANSI escape sequences, common secret patterns (PAN-like 13–19 digit runs, CVV 3–4 digit isolated tokens, bearer tokens, `xox[bap]-` Slack tokens, GitHub `gh[pousr]_` tokens, AWS `AKIA[0-9A-Z]{16}`, JWT triplets), email addresses (replaced with `<redacted-email>`), and anything matching the patterns in `.ai/governance/blocked-rules.md` `BR-LOG-002/003`.
4. Truncates the payload to 4 KB (Discord embed `description` ≤ 280 chars in our policy; embed total ≤ 6000 by platform, but we cap at 4 KB JSON for parity with Teams).
5. POSTs via `Invoke-RestMethod` to a Discord webhook host (allowlist: `discord.com`, `discordapp.com`, `ptb.discord.com`, `canary.discord.com`).
6. Returns HTTP status code. Non-2xx (including Discord 429 rate-limit) is a warning, not a failure of the parent loop.

## Hard rules

- Never log the webhook URL. Never embed it in commits, PR bodies, or chat.
- Never send PR body content beyond the sanitized one-line summary.
- Never include reviewer names, customer IDs, internal bank IDs, or secret-shaped strings.
- Network egress is limited to the Discord webhook host derived from the env var; verified by URL regex before POST.
- The accompanying script `scripts/post-discord.ps1` is the only place HTTP is performed. Covered by approved exception **EX-003** in `.ai/governance/blocked-rules.md` (BR-SKILL-001).
- Silent skip when env unset: no console output, no warning, no exit-code change. This is intentional.

## Inputs

- `-PrUrl` (string, required): must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
- `-Title` (string, required): max 200 chars, sanitized.
- `-RiskClass` (string, optional): one of `low`/`medium`/`high`/`regulated`. Default `low`.
- `-Summary` (string, optional): one-line plan summary, max 280 chars, sanitized.
- `-DryRun` (switch, optional): print payload to stdout, do not POST.

## Outputs

- `status`: `posted` / `skipped` / `warning`
- `http_status`: integer (when posted; 429 surfaces as warning)
- `payload_sha256`: of the sent JSON. Copy it to the delivery log when the notification must be traceable; nothing stores it automatically.

## References

- `scripts/post-discord.ps1`
- `.claude/skills/teams-notify/SKILL.md` (parallel sibling)
- `.ai/governance/blocked-rules.md` (EX-003, BR-LOG-005)
- Discord Developer Docs: "Execute Webhook" endpoint.

## Workflow: Send From Chat

Replaces the former `notify-discord` prompt.

Tiny helper prompt. Delegates to the `discord-notify` skill.

### Input

- **Required:** `pr_url` — the GitHub PR URL when `status=success`. When `status=failed|blocked`, may be any opaque label such as `local://.ai/plans/<ts>-<slug>/00-overview.md` (max 512 chars).
- **Required:** `title` — short PR title (already sanitized by the conventional-commit step).
- **Optional:** `status` — `success` (default) | `failed` | `blocked`. Drives embed title + color and relaxes `pr_url` validation when not `success`.
- **Optional:** `risk_class` — `low` | `medium` | `high` | `regulated`. Default `low`.
- **Optional:** `summary` — one-line plan summary (max 280 chars). Trimmed and redacted before send.
- **Optional:** `dry_run` — when `true`, print the payload but do not POST.

### Hard rules

- Webhook URL **must** be read from env `DISCORD_WEBHOOK_URL`. Never inline, never commit, never echo to chat.
- Embed body **must** be sanitized by the `discord-notify` skill (strip ANSI, redact patterns for email/PAN/CVV/secrets, max 4 KB JSON).
- Failure is **non-blocking** for the caller. Return a warning if the POST fails (incl. Discord 429 rate-limit); do not abort the parent loop.
- When `DISCORD_WEBHOOK_URL` is unset, the skill silently exits (no warning, no log). This is intentional.
- Transport is the official Discord webhook endpoint (hosts: `discord.com`, `discordapp.com`, `ptb.discord.com`, `canary.discord.com`).

### Sequence

1. Validate `pr_url`:
   - When `status=success` → must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
   - When `status=failed|blocked` → must be non-empty and ≤512 chars (opaque label allowed).
2. Validate `risk_class` and `status` are in the allowlist; default `risk_class=low`, `status=success`.
3. Invoke `powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/discord-notify/scripts/post-discord.ps1 -PrUrl <pr_url> -Title <title> -RiskClass <risk_class> -Status <status> -Summary <summary> [-DryRun]`.
4. Surface the script's exit code and HTTP status to the caller.

### Output

- Status: `posted` / `skipped` (env unset or dry-run) / `warning` (POST failed or 429).
- HTTP status code from Discord (204 on success).

### References

- `.claude/skills/teams-notify/SKILL.md` (parallel sibling)
- `.ai/governance/blocked-rules.md` (EX-003, BR-LOG-005)
