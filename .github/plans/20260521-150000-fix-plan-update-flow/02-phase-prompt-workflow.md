# Phase 2: Fix plan.prompt.md và workflow-playbook.md

| Field  | Value       |
| ------ | ----------- |
| Phase  | 2 of 2      |
| Status  | completed   |

## Goal

Thêm update-in-place rule vào `plan.prompt.md` và clarify step 6 của `workflow-playbook.md` để người dùng và AI đều hiểu rõ: update plan = edit existing folder, không tạo mới.

## Affected files

| File | Change |
| ---- | ------ |
| `.github/prompts/plan.prompt.md` | Thêm "If updating existing plan" rule |
| `.github/copilot/workflow-playbook.md` | Clarify step 6 "Create or update" |

## Tasks

### Task 2.1 — Update `plan.prompt.md`

Thêm vào cuối file (trước `Follow ...` line) đoạn sau:

```markdown
## Update existing plan

If a plan folder already exists for this task under `.github/plans/`:

- **Do not create a new folder.** Edit files inside the existing folder.
- Update `00-overview.md` for scope, risk, rollback, approvals, or unresolved questions changes.
- Update the appropriate `0N-phase-*.md` for phase-specific task changes.
- Append a `## Plan Update <N> (<UTC-timestamp>)` section to `00-overview.md` listing what changed.
- Never discard existing content.
```

---

### Task 2.2 — Clarify `workflow-playbook.md` step 6

Thay thế dòng hiện tại trong `## Universal Flow`:
```
6. Create or update a plan before editing and wait for review/approval.
```

Bằng:
```
6. Create or update a plan before editing and wait for review/approval. **Update = edit existing plan folder files in-place (00-overview.md + phase files). Never create a new folder for the same task.**
```

---

## Rollback checkpoint

```powershell
git checkout HEAD~1 -- .github/prompts/plan.prompt.md .github/copilot/workflow-playbook.md
```

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |
| `Select-String "Do not create a new folder" .github/prompts/plan.prompt.md` | — | Expect 1 match |
| `Select-String "Plan Update" .github/prompts/plan.prompt.md` | — | Expect 1 match |
| `Select-String "Never create a new folder" .github/copilot/workflow-playbook.md` | — | Expect 1 match |
| `pwsh -File .github/scripts/lint-skills.ps1` | — | Expect no errors |
| `powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn` | — | Expect PASS hoặc WARN |

<!-- Retry sections appended in-place by implementer-pr -->
