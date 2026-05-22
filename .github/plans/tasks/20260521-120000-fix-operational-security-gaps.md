# Plan: Fix Critical and High — Operational Readiness (Section 5)

**AI_RUN_ID:** 20260521120000-c3d4  
**Date:** 2026-05-21  
**Risk class:** low  
**Base branch:** copilot_agent_auto  
**Branch slug:** fix-operational-security-gaps

---

## Goal

Fix the CRITICAL and HIGH gaps in Operational Readiness identified in the project review:

1. **CRITICAL — CI blind spot:** Pester test suites (`validate-command.Tests.ps1`, `secret-scan-hook.Tests.ps1`, `governance-selftest.ps1`) exist but are never executed in `governance-check.yml`. Hook regressions go undetected.
2. **HIGH — PAN scan gap:** `secret-scan-hook.ps1` only catches 16-digit PANs via Luhn. 15-digit American Express PANs (prefix 34/37) are silently allowed.
3. **HIGH — Short credential gap:** Inline credential pattern requires quoted values ≥ 12 chars. Secrets of 8–11 chars (valid API keys, short passwords) pass through undetected.

## Non-Goals

- Adding Linux/bash equivalents of PowerShell scripts (separate large effort).
- Azure SAS token / JWT bearer token detection (high false-positive risk; separate task).
- Hook file integrity verification / hash pinning (T10 — separate implementation).
- Any changes outside the three affected files.

## Affected Files

| File | Change |
|---|---|
| `.github/workflows/governance-check.yml` | Add Pester install + Pester test run steps |
| `.github/hooks/secret-scan-hook.ps1` | Add 15-digit Luhn PAN check; relax credential min-length to 8 |
| `.github/scripts/tests/secret-scan-hook.Tests.ps1` | Add tests for Amex PAN + 8-char credential |

## Business Logic and Data Flow

- `governance-check.yml` triggers on every PR/push to main/master. Currently it calls `pre-push-governance-check.ps1` (which validates blocked-rule regex) and `lint-skills.ps1`. The Pester tests that cover hook behavior are never invoked — hook regressions are invisible to CI.
- `secret-scan-hook.ps1` fires as `PreToolUse` on every `Edit`/`Write`/`Bash` tool call. Amex PANs (15 digits, Luhn-valid) pass the current `\b\d{16}\b` filter. Credentials with 8–11-char values are also missed.

## Risks

| Risk | Mitigation |
|---|---|
| Pester module download fails in CI | Pin Pester 5.x with `-RequiredVersion 5.7.1 -SkipPublisherCheck -Force` |
| 15-digit Luhn check false-positives (phone numbers) | Luhn algorithm rejects ~90% random 15-digit numbers; same false-positive rate as 16-digit check already accepted |
| Relaxing min-length from 12 to 8 may increase false positives | Keep quoted-only restriction + add negative lookahead for placeholder patterns (`$`, `%`, `<`, `{{`, `#`) |

## Rollback

- Revert the three file changes; no database or infrastructure impact.
- CI step is additive (new steps at end of job); removing them restores prior behavior.

## Verification Commands

```powershell
# Run Pester tests locally
Invoke-Pester .github/scripts/tests/validate-command.Tests.ps1 -Output Detailed
Invoke-Pester .github/scripts/tests/secret-scan-hook.Tests.ps1 -Output Detailed
pwsh .github/scripts/tests/governance-selftest.ps1

# Lint check
pwsh .github/scripts/lint-skills.ps1
```

## Docs Updates

None required — changes are implementation/CI, not behavioral docs.

## Approvals

None required for `risk_class=low`.

## Unresolved Questions

- None blocking.

---

## Verification (attempt 1)

| Check | Result |
|---|---|
| Amex Luhn logic — 371449635398431 | PASS (Luhn=True, blocked) |
| Amex Luhn logic — 378282246310005 | PASS (Luhn=True, blocked) |
| 34-prefix non-Luhn — 340000000000001 | PASS (Luhn=False, allowed) |
| Non-Amex prefix — 550000000000001 | PASS (Luhn=False, allowed) |
| 8-char credential BLOCK | PASS |
| 10-char credential BLOCK | PASS |
| `$MY_PASS` placeholder ALLOW | PASS |
| `{{API_KEY}}` placeholder ALLOW | PASS |
| `<your-secret>` placeholder ALLOW | PASS |
| Long secret still BLOCK | PASS |
| `lint-skills.ps1` | OK — 64 files |

Full Pester suite not runnable locally — `pwsh` (PowerShell 7) absent. Validates in CI (`ubuntu-latest` has pwsh pre-installed). Regex logic verified via direct PS 5.1 test above.
