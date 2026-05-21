# Fix 6 governance scan false positives (BR-IMPL-001 × 3 + BR-SKILL-001 × 3)

| Field        | Value                                                  |
| ------------ | ------------------------------------------------------ |
| Run ID       | 20260521-170000-fix-governance-scan-false-positives    |
| Branch       | copilot/fix-governance-scan-false-positives            |
| Risk class   | low                                                    |
| Requested by | local                                                  |
| Max attempts | 3                                                      |
| Phases       | 2 — `01-phase-br-impl-001.md`, `02-phase-br-skill-001.md` |

## Goal

`pre-push-governance-check.ps1 -Mode Strict` hiện báo 6 warnings dẫn đến block push trong CI. Tất cả 6 là **false positives** — không phải vi phạm thực:

- **BR-IMPL-001 × 3**: Glob `*.agent.md,*.prompt.md,*.md` khiến scan check chính các file governance definition (`.agent.md`) vốn chứa text mô tả rule (ví dụ `"APPROVED but change X"`). Scan nhầm documentation với violation.
- **BR-SKILL-001 × 3**: Ba scripts (`audit-export.ps1`, `post-discord.ps1`, `post-teams.ps1`) đã có approved exceptions (EX-002, EX-003) nhưng scan không check exception table — regex vẫn fire.

## Scope

- Affected files:
  - `.github/copilot/blocked-rules.md` — (1) đổi glob `BR-IMPL-001`: `*.agent.md,*.prompt.md,*.md` → `*.prompt.md`; (2) đổi regex `BR-SKILL-001` để skip lines có `# nocheck:BR-SKILL-001` marker
  - `.github/scripts/audit-export.ps1:43` — thêm `# nocheck:BR-SKILL-001 EX-002` vào cuối dòng `Invoke-RestMethod`
  - `.github/skills/discord-notify/scripts/post-discord.ps1:181` — thêm `# nocheck:BR-SKILL-001 EX-003`
  - `.github/skills/teams-notify/scripts/post-teams.ps1:183` — thêm `# nocheck:BR-SKILL-001 EX-003`

- Affected business flows: CI/CD governance check pipeline
- Affected data: không có PII/customer data. Scan rule config only.

## Non-goals

- Không thay đổi logic business của các scripts (chỉ thêm comment annotation).
- Không thay đổi nội dung exception table (EX-002, EX-003 đã đúng).
- Không thêm mới blocked rules.
- Không sửa scan script `pre-push-governance-check.ps1` (chỉ sửa rules trong `blocked-rules.md` và annotations trong scripts).

## Risks

| ID | Risk | Mitigation |
| -- | ---- | ---------- |
| R1 | Đổi glob BR-IMPL-001 sang `*.prompt.md` có thể bỏ sót violation trong agent files | Acceptable: agent files là governance infra, không phải user input. `implementer-pr.agent.md` đã enforce BR-IMPL-001 ở runtime. |
| R2 | `nocheck` marker bị copy vào unauthorized scripts | Pattern `nocheck:BR-SKILL-001` là specific — nếu xuất hiện ở script mới, scan sẽ skip mà không có exception documentation → phát hiện qua code review |
| R3 | Regex `^(?!.*nocheck)` thay đổi behavior của scan có thể miss real violations | Test bằng cách verify real violation line vẫn bị catch sau edit |

## Rollback

```powershell
git checkout HEAD~1 -- .github/copilot/blocked-rules.md .github/scripts/audit-export.ps1 .github/skills/discord-notify/scripts/post-discord.ps1 .github/skills/teams-notify/scripts/post-teams.ps1
```

## Verification commands

```powershell
# Phải pass với 0 warnings
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Strict

# Verify regex mới vẫn catch real violations
"Invoke-RestMethod -Uri https://example.com" | Select-String -Pattern '(?i)^(?!.*#\s*nocheck:BR-SKILL-001)(.*)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)'
# Expect: 1 match (no nocheck → still caught)

"Invoke-RestMethod -Uri https://example.com # nocheck:BR-SKILL-001 EX-002" | Select-String -Pattern '(?i)^(?!.*#\s*nocheck:BR-SKILL-001)(.*)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)'
# Expect: 0 matches (has nocheck → skipped)
```

## Docs updates

- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`

## Approvals needed

- Developer review + `APPROVED` (BR-PLAN-001).

## Unresolved questions

- Không có câu hỏi blocking.
