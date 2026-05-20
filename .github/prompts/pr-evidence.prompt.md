---
name: pr-evidence
description: Attach E2E artifacts (screenshots, traces) from .artifacts/e2e to a GitHub PR using the e2e-evidence skill. Aborts on PII heuristic hit. No auto-merge.
---

# /pr-evidence

Inputs: `pr_number` (required), `artifact_dir` (default `.artifacts/e2e`).

## Steps

1. Verify `.artifacts/e2e/` exists and contains at least one screenshot.
2. Run PII heuristic via `.github/skills/e2e-evidence/scripts/attach-to-pr.ps1 -DryRun` first; abort if any pattern hits.
3. If clean, run the script without `-DryRun`:
   ```powershell
   powershell -File .github/skills/e2e-evidence/scripts/attach-to-pr.ps1 -PrNumber {{pr_number}}
   ```
4. Confirm the comment was posted via `gh pr view {{pr_number}} --json comments`.
5. Return: comment URL + count of screenshots + count of traces.

## Hard rules

- Never upload if PII heuristic fires (BR-LOG-002 / BR-LOG-003).
- Never call `gh pr merge`.
- Never edit PR body or branch protection rules.
