# Phase 1 — Fix BR-IMPL-001 false positives

**Status**: not-started

## Problem

`BR-IMPL-001` trong `blocked-scan` table có glob `*.agent.md,*.prompt.md,*.md`.

Scan script (line 201):
```powershell
if ($glob -eq "*" -or $file.Name -like $glob) {
```

PowerShell `-like "*.md"` **match** `planner.agent.md` và `implementer-pr.agent.md` vì `.agent.md` ends với `.md`. Vì vậy scan fires trên cả governance definition files.

**3 false positive lines:**

| File | Line | Matching text | Pattern |
|------|------|--------------|---------|
| `implementer-pr.agent.md` | 3 | `...APPROVED with no further updates.` | `approved.*with.*update` |
| `implementer-pr.agent.md` | 95 | `"APPROVED but change X"` | `approved.*but.*change` |
| `planner.agent.md` | 160 | `` `APPROVED` with additional text) → **update loop** `` | `approved.*with.*update` |

## Root cause

Rule intent: catch users accidentally typing `"APPROVED with changes..."` in plan confirmation messages.

Actual behavior: fires on `.agent.md` governance definition files that **describe the rule** with examples of patterns to avoid.

## Fix

**File**: `.github/copilot/blocked-rules.md` — `blocked-scan` table

Change `BR-IMPL-001` glob from:
```
*.agent.md,*.prompt.md,*.md
```
To:
```
*.prompt.md
```

**Justification**: 
- `*.agent.md` files = governance infrastructure. Documenting "APPROVED but change X" as a bad example is correct governance authorship, not a violation.
- `*.prompt.md` files = user-written prompts where the real risk exists (accidentally approving with conditions).
- `policyTargets` (line 191 of scan script) does NOT include generic `*.md`, so regular plan files `.md` are already not scanned. Removing `*.md` from glob has no additional impact beyond agent files.

## Changed lines

| File | Change |
|------|--------|
| `.github/copilot/blocked-rules.md` | `BR-IMPL-001` tab-separated row: `*.agent.md,*.prompt.md,*.md` → `*.prompt.md` |

## Verification

After change, re-run:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Strict
```

Expected: BR-IMPL-001 warnings drop from 3 → 0.
