# Fix C1 CODEOWNERS single-owner và C2 token budget với .copilot-settings.json

| Field        | Value                                             |
| ------------ | ------------------------------------------------- |
| Run ID       | 20260521-160000-fix-c1-c2-copilot-settings        |
| Branch       | copilot_agent_auto (base/target — không tạo branch mới, commit trực tiếp) |
| Risk class   | medium                                            |
| Requested by | local                                             |
| Max attempts | 3                                                 |
| Phases       | 3 — `01-phase-codeowners.md`, `02-phase-copilot-settings.md`, `03-phase-wire-references.md` |

## Goal

Khắc phục hai gap được phát hiện trong expert review ngày 2026-05-21:

- **C1 — CODEOWNERS single owner**: Tất cả governance files (bao gồm `blocked-rules.md`, `hooks/`, `scripts/`) chỉ có một approver `@nguyentanphatka`. Vi phạm separation of duties và principle of least privilege cho banking-grade package.
- **C2 — Token budget không được quản lý**: 200+ markdown files trong `.github/` có thể làm Copilot hit context window limit và silently drop governance rules. Không có load-priority strategy, không có lightweight fallback summary.

C2 được giải quyết bằng cách tạo file `.copilot-settings.json` tại root (cùng cấp `.mcp.json`) làm **single source of truth** cho tất cả numeric threshold của AI session (tier limits, max turns, effort caps). Các governance docs chỉ reference đến file này thay vì hard-code numbers.

## Scope

- Affected files:
  - `.github/CODEOWNERS` — thêm second reviewer cho 6 security-critical paths
  - `.copilot-settings.json` _(tạo mới tại root)_ — numeric AI session settings
  - `.github/copilot-instructions.md` — thêm Context Load Order section + reference `.copilot-settings.json`
  - `AGENTS.md` — thêm settings file reference vào Project identity
  - `.github/copilot/agent-runtime-policy.md` — thêm source-of-truth note
  - `.github/docs/project-docs-base.md` — thêm 2 file mới vào Current Scope
  - `.github/docs/project-changelog.md` — changelog entry
  - `.github/docs/feature-delivery-log.md` — delivery log entry

- Affected business flows:
  - PR review gates (CODEOWNERS enforcement)
  - AI session startup (Copilot context load order)

- Affected data: không có PII/customer data. Config files only.

## Non-goals

- Không thay đổi nội dung `blocked-rules.md`.
- Không tạo `critical-rules-summary.md` hay `token-budget-policy.md` riêng — `.copilot-settings.json` + Context Load Order trong `copilot-instructions.md` đủ (YAGNI).
- Không set up GitHub org branch protection (cần GitHub admin — ngoài scope Copilot).
- Không thêm MCP server mới.

## Risks

| ID | Risk | Mitigation |
| -- | ---- | ---------- |
| R1 | Second reviewer handle chưa tồn tại trên GitHub org | Dùng comment placeholder + note escalation path rõ ràng. PR workflow vẫn warn. |
| R2 | `.copilot-settings.json` không được AI clients đọc tự động | File là governance reference được embed vào context qua `copilot-instructions.md`. Comment rõ trong file. |
| R3 | `copilot-instructions.md` thêm section làm file dài hơn | Section Context Load Order chỉ ≤8 lines. Net token cost nhỏ, benefit cao. |

## Rollback

```powershell
# Revert CODEOWNERS
git checkout HEAD~1 -- .github/CODEOWNERS

# Xóa file mới
Remove-Item .copilot-settings.json

# Revert governance docs
git checkout HEAD~1 -- .github/copilot-instructions.md AGENTS.md .github/copilot/agent-runtime-policy.md .github/docs/project-docs-base.md
```

Không có migration, không có secret change — rollback an toàn và ngay lập tức.

## Verification commands

```powershell
# File tồn tại và valid JSON
Test-Path .copilot-settings.json
Get-Content .copilot-settings.json | ConvertFrom-Json

# Không bị gitignore
git check-ignore -v .copilot-settings.json

# Keywords đã wire
Select-String "copilot-settings.json" .github/copilot-instructions.md
Select-String "Context Load Order" .github/copilot-instructions.md
Select-String "copilot-settings.json" AGENTS.md

# CODEOWNERS
gh api repos/:owner/:repo/codeowners/errors

# Governance lint
pwsh -File .github/scripts/lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

## Docs updates

- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`
- `.github/docs/project-docs-base.md`

## Approvals needed

- Developer review + `APPROVED` (BR-PLAN-001).
- **Q1 (non-blocking)**: Second reviewer GitHub handle — điền vào `CODEOWNERS` phase 1. Nếu chưa có, dùng comment placeholder.

## Unresolved questions

- Không có câu hỏi blocking.

---

## Delivered — local commit f2582f6 (push pending — 2026-05-21)

Branch: copilot/kiem-tra-flow-chat-to-pr (committed, not pushed)
Commit: f2582f6
Push status: **FAILED — 403 Permission denied** (remote `phatnguyentan11/AI_SKILLS` rejects `nguyentanphatka` credentials)

Manual push command:
```powershell
git push -u origin copilot/kiem-tra-flow-chat-to-pr
# Then open PR targeting: copilot_agent_auto
gh pr create --base copilot_agent_auto --head copilot/kiem-tra-flow-chat-to-pr --title "chore(governance): fix C1 CODEOWNERS single-owner + C2 token budget with .copilot-settings.json"
```

## Plan Update 2 (2026-05-21T16:xx:xxZ)

| Changed | Detail |
| ------- | ------ |
| `Branch` | `copilot/fix-c1-c2-copilot-settings` → `copilot_agent_auto` (base/target). User yêu cầu không tạo branch mới — implement và commit trực tiếp trên branch hiện tại, bỏ qua bước `git worktree add` và `git checkout -b`. |
| `Worktree isolation` | Giữ risk_class=medium nhưng bỏ worktree step vì user yêu cầu không tạo branch mới. |

| Changed | Detail |
| ------- | ------ |
| `contextBudget.tier1AlwaysLoadMaxTokens` | 8000 → 10000 (user request). Phase 2 JSON value và phase 3 Context Load Order reference đã được cập nhật. |
