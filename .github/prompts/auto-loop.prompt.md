---
name: auto-loop
description: "[DEFERRED] End-to-end orchestrated loop for the cloud-agent path (intake -> plan -> human approval gate -> implement -> reviewers -> tests -> e2e -> evidence -> PR). Not used in chat-driven local-loop mode; superseded by /chat-to-pr. Only the cloud-orchestrator agent should run this prompt."
---

> **Status: DEFERRED.** The current default entry point is `/chat-to-pr` (single non-spawning prompt, no mid-loop HALT). This `/auto-loop` is retained for future cloud-agent enablement.

# /auto-loop

Inputs: `current_task` (required — a requirement description or path to a requirements file).

## Mandatory gates (orchestrator must enforce)

1. **STOP after planner** until human approval is recorded.
2. **STOP** on any `BR-*` blocked-rules hit.
3. **STOP** on secret-scan or PII heuristic hit.
4. **STOP** after 3 unsuccessful implement-review-test loops.
5. **No auto-merge.** End at "PR opened, awaiting human review".

## Sequence

1. `@planner` — produce `plan-input-template.md`. If risk class is `regulated`, require an extra security reviewer approval before step 2 starts.
2. `@planner` — produce a plan per `.github/agents/planner.agent.md` output schema. **HALT.** Wait for human to type `approve` (case-sensitive) in chat or PR comment.
3. `@debugger` (implementer mode) — apply the smallest codebase-fit change in a worktree (`isolation: worktree`). Single-threaded writes.
4. In parallel (read-only): `@code-reviewer`, `@security-reviewer`. If either reports BLOCKING findings, loop back to step 3.
5. `@tester` — unit/integration. If fail, loop back to step 3 (debugger first).
6. `@e2e-tester` — Playwright via MCP-002. Artifacts to `.artifacts/e2e/`.
7. `@docs-manager` — update `.github/docs/project-changelog.md` and `feature-delivery-log.md`.
8. Commit + push (pre-push hook enforces blocked-rules + secret scan + governance).
9. `gh pr create` on a branch `copilot/<task_slug>` against the default branch.
10. Invoke `/pr-evidence` to attach screenshots.
11. **End.** Output: PR URL + evidence comment URL + per-step audit table.

## Output (per loop)

| Step | Agent | Model | Tokens | Hooks fired | Exit |
| ---- | ----- | ----- | ------ | ----------- | ---- |

## References

- `.github/agents/cloud-orchestrator.agent.md`
- `.github/copilot/agent-runtime-policy.md`
- `.github/copilot/blocked-rules.md`
- `.github/prompts/pr-evidence.prompt.md`
- `.github/prompts/autofix-review-comments.prompt.md`
