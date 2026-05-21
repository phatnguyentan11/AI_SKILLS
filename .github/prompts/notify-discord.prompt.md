---
name: notify-discord
description: Post a sanitized embed to a Discord channel via an incoming webhook. Used in parallel with /notify-teams at the end of the Implementer PR agent flow to ping the user with the PR URL. Webhook URL must come from env DISCORD_WEBHOOK_URL. No PII/secrets in the embed.
---

# /notify-discord

Tiny helper prompt. Delegates to the `discord-notify` skill.

## Input

- **Required:** `pr_url` — the URL returned by `gh pr create` when `status=success`. When `status=failed|blocked`, may be any opaque label such as `local://.github/plans/<ts>-<slug>/00-overview.md` (max 512 chars).
- **Required:** `title` — short PR title (already sanitized by the conventional-commit step).
- **Optional:** `status` — `success` (default) | `failed` | `blocked`. Drives embed title + color and relaxes `pr_url` validation when not `success`.
- **Optional:** `risk_class` — `low` | `medium` | `high` | `regulated`. Default `low`.
- **Optional:** `summary` — one-line plan summary (max 280 chars). Trimmed and redacted before send.
- **Optional:** `dry_run` — when `true`, print the payload but do not POST.

## Hard rules

- Webhook URL **must** be read from env `DISCORD_WEBHOOK_URL`. Never inline, never commit, never echo to chat.
- Embed body **must** be sanitized by the `discord-notify` skill (strip ANSI, redact patterns for email/PAN/CVV/secrets, max 4 KB JSON).
- Failure is **non-blocking** for the caller. Return a warning if the POST fails (incl. Discord 429 rate-limit); do not abort the parent loop.
- When `DISCORD_WEBHOOK_URL` is unset, the skill silently exits (no warning, no log). This is intentional per the Implementer PR agent step-8 contract.
- Transport is the official Discord webhook endpoint (hosts: `discord.com`, `discordapp.com`, `ptb.discord.com`, `canary.discord.com`).

## Sequence

1. Validate `pr_url`:
   - When `status=success` → must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
   - When `status=failed|blocked` → must be non-empty and ≤512 chars (opaque label allowed).
2. Validate `risk_class` and `status` are in the allowlist; default `risk_class=low`, `status=success`.
3. Invoke `pwsh -File .github/skills/discord-notify/scripts/post-discord.ps1 -PrUrl <pr_url> -Title <title> -RiskClass <risk_class> -Status <status> -Summary <summary> [-DryRun]`.
4. Surface the script's exit code and HTTP status to the caller.

## Output

- Status: `posted` / `skipped` (env unset or dry-run) / `warning` (POST failed or 429).
- HTTP status code from Discord (204 on success).

## References

- `.github/skills/discord-notify/SKILL.md`
- `.github/agents/implementer-pr.agent.md`
- `.github/prompts/notify-teams.prompt.md` (parallel sibling)
- `.github/copilot/blocked-rules.md` (EX-003, BR-LOG-005)
