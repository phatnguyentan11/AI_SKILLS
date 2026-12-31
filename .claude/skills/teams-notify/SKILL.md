---
name: teams-notify
description: Post a sanitized Adaptive Card to a Microsoft Teams channel via a Power Automate Workflow webhook. Reads webhook URL from env TEAMS_WEBHOOK_URL. Redacts secrets and PII patterns. Run on request. Triggered by "notify teams", "post to teams", or "send PR ping".
argument-hint: "[pr_url, title, status, risk_class, summary]"
---

<!-- Generated from .ai/skills/teams-notify/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# teams-notify

## When to use

Run on request. Sends a one-card ping to the maintainer with the PR URL, title, risk class, and a one-line plan summary.

## What it does

1. Reads webhook URL from env `TEAMS_WEBHOOK_URL`. If absent, exits with a warning (non-blocking).
2. Builds a minimal Adaptive Card (schema 1.5) with: title, PR URL link, risk class badge, optional one-line summary, timestamp.
3. Redacts before send: ANSI escape sequences, common secret patterns (PAN-like 13–19 digit runs, CVV 3–4 digit isolated tokens, bearer tokens, `xox[bap]-` Slack tokens, GitHub `gh[pousr]_` tokens, AWS `AKIA[0-9A-Z]{16}`), email addresses (replaced with `<redacted-email>`), and anything matching the patterns in `.ai/governance/blocked-rules.md` `BR-LOG-002/003`.
4. Truncates the card body to 4 KB.
5. POSTs via `Invoke-RestMethod` (Power Automate Workflow URL).
6. Returns HTTP status code. Non-2xx is a warning, not a failure of the parent loop.

## Hard rules

- Never log the webhook URL. Never embed it in commits, PR bodies, or chat.
- Never send PR body content beyond the sanitized one-line summary.
- Never include reviewer names, customer IDs, internal bank IDs, or secret-shaped strings.
- Use Power Automate Workflow webhooks only. Classic Office 365 Connector incoming webhooks are deprecating per Microsoft (Aug 2024 announcement, retirement Oct 2024 onwards).
- Network egress is limited to the Teams/Power Automate webhook host derived from the env var; verified by URL regex before POST.
- The accompanying script `scripts/post-teams.ps1` is the only place HTTP is performed. Covered by approved exception **EX-003** in `.ai/governance/blocked-rules.md` (BR-SKILL-001).

## Inputs

- `-PrUrl` (string, required): must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
- `-Title` (string, required): max 200 chars, sanitized.
- `-RiskClass` (string, optional): one of `low`/`medium`/`high`/`regulated`. Default `low`.
- `-Summary` (string, optional): one-line plan summary, max 280 chars, sanitized.
- `-DryRun` (switch, optional): print payload to stdout, do not POST.

## Outputs

- `status`: `posted` / `skipped` / `warning`
- `http_status`: integer (when posted)
- `payload_sha256`: of the sent JSON. Copy it to the delivery log when the notification must be traceable; nothing stores it automatically.

## References

- `scripts/post-teams.ps1`
- `.ai/governance/blocked-rules.md` (EX-003)
- Microsoft Learn: "Post to a channel when a webhook request is received" (Power Automate)

## Workflow: Send From Chat

Replaces the former `notify-teams` prompt.

Tiny helper prompt. Delegates to the `teams-notify` skill.

### Input

- **Required:** `pr_url` — the GitHub PR URL when `status=success`. When `status=failed|blocked`, may be any opaque label such as `local://.ai/plans/<ts>-<slug>/00-overview.md` (max 512 chars).
- **Required:** `title` — short PR title (already sanitized by the conventional-commit step).
- **Optional:** `status` — `success` (default) | `failed` | `blocked`. Drives card title + color and relaxes `pr_url` validation when not `success`.
- **Optional:** `risk_class` — `low` | `medium` | `high` | `regulated`. Default `low`. For non-success status, `low` is escalated to `high` for the card color only.
- **Optional:** `summary` — one-line plan summary (max 280 chars). Trimmed and redacted before send.
- **Optional:** `dry_run` — when `true`, print the payload but do not POST.

### Hard rules

- Webhook URL **must** be read from env `TEAMS_WEBHOOK_URL`. Never inline, never commit, never echo to chat.
- Card body **must** be sanitized by the `teams-notify` skill (strip ANSI, redact patterns for email/PAN/CVV/secrets, max 4 KB).
- Failure is **non-blocking** for the caller. Return a warning if the POST fails; do not abort the parent loop.
- Transport is **Power Automate Workflow** ("Post to a channel when a webhook request is received"). Classic Incoming Webhooks are deprecating (Microsoft, Aug 2024) — do not use them.

### Sequence

1. Validate `pr_url`:
   - When `status=success` → must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
   - When `status=failed|blocked` → must be non-empty and ≤512 chars (opaque label allowed).
2. Validate `risk_class` and `status` are in the allowlist; default `risk_class=low`, `status=success`.
3. Invoke `powershell -NoProfile -ExecutionPolicy Bypass -File .claude/skills/teams-notify/scripts/post-teams.ps1 -PrUrl <pr_url> -Title <title> -RiskClass <risk_class> -Status <status> -Summary <summary> [-DryRun]`.
4. Surface the script's exit code and HTTP status to the caller.

### Output

- Status: `posted` / `skipped (dry_run)` / `failed (warning only)`.
- HTTP status code from Teams (when posted).

### References

- `.ai/governance/blocked-rules.md`
