# Phase 1: Fix planner.agent.md — thêm confirmation loop và update-in-place protocol

| Field  | Value       |
| ------ | ----------- |
| Phase  | 1 of 2      |
| Status  | completed   |

## Goal

Thêm vào `planner.agent.md` một confirmation loop rõ ràng sau khi viết plan files, xử lý đúng 3 trường hợp: `APPROVED`, `CANCEL`, và user yêu cầu thay đổi. Khi user yêu cầu thay đổi → update-in-place vào folder hiện tại, không tạo folder mới.

## Affected files

| File | Change |
| ---- | ------ |
| `.github/agents/planner.agent.md` | Thay phần "After writing all files..." bằng confirmation loop đầy đủ; expand "Retries" rule thành "Updates" rule |

## Tasks

### Task 1.1 — Expand "One folder per task" rule

Thay thế dòng hiện tại:
```
- One folder per task. Retries append to existing files — do not create new folders.
```

Bằng đoạn rõ hơn:
```
- One folder per task. Do not create a new folder for the same task — whether retrying after failure or updating after user feedback. All updates append to or edit files inside the original folder.
```

---

### Task 1.2 — Thêm `## Plan Update` audit requirement

Trong section mô tả `00-overview.md`, thêm entry vào "Files to write" sau phần phase files:

```markdown
**`00-overview.md` Plan Update sections** — appended in-place when user requests changes:

## Plan Update <N> (<UTC-timestamp>)

| Changed | Detail |
| ------- | ------ |
| <field> | <what changed and why> |
```

---

### Task 1.3 — Thêm confirmation loop

Thay thế đoạn hiện tại:
```
After writing all files, display the folder path and phase list to the user and ask for `APPROVED`.
```

Bằng confirmation loop đầy đủ (mirror pattern của `implementer-pr.agent.md`):

```markdown
## Confirmation loop

After writing all files, display to the user:

```
── PLAN READY ──
Folder  : <plan_folder_path>
Phases  : <list of 0N-phase-*.md>
Goal    : <goal — max 1 line>
Risk    : <risk_class>

Type APPROVED to hand off to implementer-pr.
Type CANCEL to discard.
Or describe any changes needed — the plan will be updated in-place.
```

**HALT** — wait for user response:

- `APPROVED` (exact, case-sensitive, trimmed, no other words) → done. Hand off plan folder path to implementer-pr.
- `CANCEL` → append `## CANCELLED (<UTC-timestamp>)` to `00-overview.md`, stop.
- Anything else (including `APPROVED` with additional text) → **update loop**:
  1. Extract requested changes from user message.
  2. Edit the relevant file inside the existing plan folder:
     - Scope/risk/rollback/approvals/questions → `00-overview.md`
     - Phase-specific tasks → the appropriate `0N-phase-*.md`
  3. Never discard existing content. Append a `## Plan Update <N> (<UTC-timestamp>)` section to `00-overview.md` recording what changed and why.
  4. Re-display the summary above.
  5. **HALT** — repeat until a clean `APPROVED` is received.
  6. Do **not** create a new folder. The original folder and timestamp are preserved.
```

## Rollback checkpoint

```powershell
git checkout HEAD~1 -- .github/agents/planner.agent.md
```

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |
| `Select-String "APPROVED" .github/agents/planner.agent.md` | — | Expect ≥ 3 matches (confirmation loop) |
| `Select-String "Plan Update" .github/agents/planner.agent.md` | — | Expect ≥ 1 match |
| `Select-String "do not create a new folder" .github/agents/planner.agent.md` | — | Expect 1 match |
| `Select-String "update loop" .github/agents/planner.agent.md` | — | Expect ≥ 1 match |

<!-- Retry sections appended in-place by implementer-pr -->
