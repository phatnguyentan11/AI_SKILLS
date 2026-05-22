# Phase 1: CODEOWNERS Hardening (C1)

| Field  | Value       |
| ------ | ----------- |
| Phase  | 1 of 3      |
| Status | planned     |

## Goal

Thêm second reviewer cho 6 security-critical paths trong `CODEOWNERS` để enforce separation of duties. Giữ nguyên single-owner cho các paths ít nhạy cảm hơn cho đến khi team scale.

## Affected files

| File | Change |
| ---- | ------ |
| `.github/CODEOWNERS` | Thêm `@<SECOND_REVIEWER>` cho 6 critical paths; thêm banking-grade header comment |

## Tasks

1. **Update header comment** — thêm banking-grade rationale và escalation path:
   ```
   # Security-sensitive paths require 2 approvals (separation of duties — banking-grade).
   # Replace @<SECOND_REVIEWER> with @org/secops when team is onboarded.
   # Enable branch protection: Settings → Branches → Require review from Code Owners (min 2).
   ```

2. **Thêm second reviewer cho 6 critical paths**:
   ```
   /.github/copilot/blocked-rules.md        @nguyentanphatka  @<SECOND_REVIEWER>
   /.github/copilot/mcp-server-registry.md  @nguyentanphatka  @<SECOND_REVIEWER>
   /.github/copilot/agent-runtime-policy.md @nguyentanphatka  @<SECOND_REVIEWER>
   /.github/hooks/                          @nguyentanphatka  @<SECOND_REVIEWER>
   /.github/scripts/                        @nguyentanphatka  @<SECOND_REVIEWER>
   /.github/workflows/                      @nguyentanphatka  @<SECOND_REVIEWER>
   ```
   Thay `@<SECOND_REVIEWER>` bằng handle thực nếu có; nếu chưa có để nguyên placeholder với comment.

3. **Các paths khác** (`agents/`, `skills/`, `prompts/`, `docs/`) giữ single-owner.

## Rollback checkpoint

```powershell
git checkout HEAD~1 -- .github/CODEOWNERS
```

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |
| `gh api repos/:owner/:repo/codeowners/errors` | — | Expect empty errors array |
| `Select-String "SECOND_REVIEWER" .github/CODEOWNERS` | — | Expect 6 matches |

<!-- Retry sections appended in-place by implementer-pr -->
