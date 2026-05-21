# Enforce update-in-place cho plan flow — không tạo folder mới khi user yêu cầu thay đổi

| Field        | Value                                             |
| ------------ | ------------------------------------------------- |
| Run ID       | 20260521-150000-fix-plan-update-flow              |
| Branch       | copilot/fix-plan-update-flow                      |
| Risk class   | low                                               |
| Requested by | local                                             |
| Max attempts | 3                                                 |
| Phases       | 2 — `01-phase-planner-agent.md`, `02-phase-prompt-workflow.md` |

## Goal

`planner.agent.md` hiện chỉ có quy tắc "Retries append to existing files — do not create new folders" nhưng quy tắc này scope hẹp (chỉ áp dụng cho failed retries) và không có confirmation loop. Khi user yêu cầu thay đổi plan sau khi đã tạo xong, không có protocol rõ ràng → AI có thể tạo folder plan mới thay vì update-in-place. Cần đồng bộ update protocol của `implementer-pr.agent.md` (đã đầy đủ) vào `planner.agent.md`, `plan.prompt.md`, và `workflow-playbook.md`.

## Scope

- Affected files:
  - `.github/agents/planner.agent.md` — thêm confirmation loop + explicit update-in-place protocol + `## Plan Update <N>` audit section requirement
  - `.github/prompts/plan.prompt.md` — thêm update-in-place rule
  - `.github/copilot/workflow-playbook.md` — clarify step 6 "Create or update"
  - `.github/docs/project-changelog.md` — entry changelog
  - `.github/docs/feature-delivery-log.md` — delivery log entry

- Affected business flows:
  - Plan review cycle (user feedback → update plan → re-confirm → approve)

- Affected data: chỉ governance config files. Không có PII/customer data.

## Non-goals

- Không thay đổi `implementer-pr.agent.md` — đã có confirmation loop đầy đủ.
- Không thay đổi `blocked-rules.md` — không có regex rule phù hợp để enforce điều này.
- Không thay đổi `copilot-instructions.md` — wording "Create/update" đủ ở level đó.
- Không thêm mới agents hoặc skills.

## Risks

| ID | Risk | Mitigation |
| -- | ---- | ---------- |
| R1 | Confirmation loop trong `planner.agent.md` xung đột với cách hoạt động của Copilot chat (stateless) | Sử dụng cùng pattern đã hoạt động trong `implementer-pr.agent.md` — không thay đổi cơ chế, chỉ copy pattern |
| R2 | "Plan Update <N>" section làm 00-overview.md phình to theo thời gian | Đây là behavior mong muốn cho audit trail — document rõ không phải bug |

## Rollback

Revert 3 file về trạng thái trước. Không có migration, không có executable code thay đổi.

```powershell
git checkout HEAD~1 -- .github/agents/planner.agent.md .github/prompts/plan.prompt.md .github/copilot/workflow-playbook.md
```

## Verification commands

```powershell
# Kiểm tra keywords xuất hiện sau edit
Select-String "Plan Update" .github/agents/planner.agent.md
Select-String "update-in-place\|existing folder\|update existing" .github/prompts/plan.prompt.md
Select-String "update existing\|in-place" .github/copilot/workflow-playbook.md

pwsh -File .github/scripts/lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

## Docs updates

- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`

## Approvals needed

- Developer review + `APPROVED` (BR-PLAN-001).

## Unresolved questions

- Không có câu hỏi blocking.
