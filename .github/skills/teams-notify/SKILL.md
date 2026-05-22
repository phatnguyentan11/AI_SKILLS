---
name: teams-notify
description: Post a sanitized Adaptive Card to a Microsoft Teams channel via a Power Automate Workflow webhook. Reads webhook URL from env TEAMS_WEBHOOK_URL. Redacts secrets and PII patterns. Use at the end of /chat-to-pr to ping the user with the PR URL. Triggered by "notify teams", "post to teams", or "send PR ping".
version: 1.0.0
last_reviewed: 2026-05-21
---

# teams-notify

## When to use

Final step of `/chat-to-pr`. Sends a one-card ping to the maintainer with the PR URL, title, risk class, and a one-line plan summary.

## What it does

1. Reads webhook URL from env `TEAMS_WEBHOOK_URL`. If absent, exits with a warning (non-blocking).
2. Builds a minimal Adaptive Card (schema 1.5) with: title, PR URL link, risk class badge, optional one-line summary, timestamp.
3. Redacts before send: ANSI escape sequences, common secret patterns (PAN-like 13ΓÇô19 digit runs, CVV 3ΓÇô4 digit isolated tokens, bearer tokens, `xox[bap]-` Slack tokens, GitHub `gh[pousr]_` tokens, AWS `AKIA[0-9A-Z]{16}`), email addresses (replaced with `<redacted-email>`), and anything matching the patterns in `.github/copilot/blocked-rules.md` `BR-LOG-002/003`.
4. Truncates the card body to 4 KB.
5. POSTs via `Invoke-RestMethod` (Power Automate Workflow URL).
6. Returns HTTP status code. Non-2xx is a warning, not a failure of the parent loop.

## Hard rules

- Never log the webhook URL. Never embed it in commits, PR bodies, or chat.
- Never send PR body content beyond the sanitized one-line summary.
- Never include reviewer names, customer IDs, internal bank IDs, or secret-shaped strings.
- Use Power Automate Workflow webhooks only. Classic Office 365 Connector incoming webhooks are deprecating per Microsoft (Aug 2024 announcement, retirement Oct 2024 onwards).
- Network egress is limited to the Teams/Power Automate webhook host derived from the env var; verified by URL regex before POST.
- The accompanying script `scripts/post-teams.ps1` is the only place HTTP is performed. Covered by approved exception **EX-003** in `.github/copilot/blocked-rules.md` (BR-SKILL-001).

## Inputs

- `-PrUrl` (string, required): must match `^https://github\.com/[^/]+/[^/]+/pull/\d+$`.
- `-Title` (string, required): max 200 chars, sanitized.
- `-RiskClass` (string, optional): one of `low`/`medium`/`high`/`regulated`. Default `low`.
- `-Summary` (string, optional): one-line plan summary, max 280 chars, sanitized.
- `-DryRun` (switch, optional): print payload to stdout, do not POST.

## Outputs

- `status`: `posted` / `skipped` / `warning`
- `http_status`: integer (when posted)
- `payload_sha256`: of the sent JSON, for audit correlation in `.artifacts/agent-audit.jsonl`.

## References

- `scripts/post-teams.ps1`
- `.github/prompts/notify-teams.prompt.md`
- `.github/prompts/chat-to-pr.prompt.md`
- `.github/copilot/blocked-rules.md` (EX-003)
- Microsoft Learn: "Post to a channel when a webhook request is received" (Power Automate)
