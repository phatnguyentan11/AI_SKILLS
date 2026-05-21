---
name: notify-teams
description: Post a sanitized Adaptive Card to a Microsoft Teams channel via Power Automate Workflow (incoming webhook). Used at the end of the Implementer PR agent flow to ping the user with the PR URL. Webhook URL must come from env TEAMS_WEBHOOK_URL. No PII/secrets in the card.
---

# /notify-teams

Tiny helper prompt. Delegates to the `teams-notify` skill.

## Input

- **Required:** `pr_url` — the URL returned by `gh pr create` when `status=success`. When `status=failed|blocked`, may be any opaque label such as `local://.github/plans/<ts>-<slug>/00-overview.md` (max 512 chars).
- **Required:** `title` — short PR title (already sanitized by the conventional-commit step).
- **Optional:** `status` — `success` (default) | `failed` | `blocked`. Drives card title + color and relaxes `pr_url` validation when not `success`.
- **Optional:** `risk_class` — `low` | `medium` | `high` | `regulated`. Default `low`. For non-success status, `low` is escalated to `high` for the card color only.
- **Optional:** `summary` — one-line plan summary (max 280 chars). Trimmed and redacted before send.
- **Optional:** `dry_run` — when `true`, print the payload but do not POST.

## Hard rules

- Webhook URL **must** be read from env `TEAMS_WEBHOOK_URL`. Never inline, never commit, never echo to chat.
- Card body **must** be sanitized by the `teams-notify` skill (strip ANSI, redact patterns for email/PAN/CVV/secrets, max 4 KB).
- Failure is **non-blocking** for the caller. Return a warning if the POST fails; do not abort the parent loop.
- Transport is **Power Automate Workflow** ("Post to a channel when a webhook request is received"). Classic Incoming Webhooks are deprecating (Microsoft, Aug 2024) — do not use them.

## Sequence

1. Validate `pr_url`:
   - When `status=success` → must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
   - When `status=failed|blocked` → must be non-empty and ≤512 chars (opaque label allowed).
2. Validate `risk_class` and `status` are in the allowlist; default `risk_class=low`, `status=success`.
3. Invoke `pwsh -File .github/skills/teams-notify/scripts/post-teams.ps1 -PrUrl <pr_url> -Title <title> -RiskClass <risk_class> -Status <status> -Summary <summary> [-DryRun]`.
4. Surface the script's exit code and HTTP status to the caller.

## Output

- Status: `posted` / `skipped (dry_run)` / `failed (warning only)`.
- HTTP status code from Teams (when posted).

## References

- `.github/skills/teams-notify/SKILL.md`
- `.github/agents/implementer-pr.agent.md`
- `.github/copilot/blocked-rules.md`
