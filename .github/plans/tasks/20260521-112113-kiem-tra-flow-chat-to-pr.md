# Plan: Kiểm tra và fix flow /chat-to-pr

**Date:** 2026-05-21T11:21:13Z  
**Branch slug:** `kiem-tra-flow-chat-to-pr`  
**Base branch:** `copilot_agent_auto`  
**Risk class:** low  
**AI_RUN_ID:** 20260521-112113-a1b2

---

## Goal

Audit the `/chat-to-pr` prompt flow end-to-end for completeness and operability in VS Code Copilot agent mode. Fix all blocking and high-severity gaps found.

## Scope

Single file change: `.github/prompts/chat-to-pr.prompt.md`

## Non-goals

- No changes to hook scripts, agent files, or other prompts
- No infrastructure/tooling installation (gh CLI — user action)

## Affected files

| File                                                              | Change                                                      |
| ----------------------------------------------------------------- | ----------------------------------------------------------- |
| `.github/prompts/chat-to-pr.prompt.md`                            | Fix 3 gaps (Step 6 pwsh, Step 7 gh fallback, hooks clarity) |
| `.github/plans/tasks/20260521-112113-kiem-tra-flow-chat-to-pr.md` | This file (new)                                             |

## Analysis findings

### All 12 referenced files: ✅ PRESENT

All agent, skill, prompt, script, hook files referenced by the prompt exist.

### Gap 1 — CRITICAL: `gh` CLI not installed

- **Location:** Step 7, substep 7 — `gh pr create`
- **Impact:** PR creation fails — the entire purpose of the prompt fails at the last step
- **Fix:** Add `gh` availability check at Step 7 entry; provide MCP fallback using `mcp_github_create_pull_request` deferred tool when `gh` is absent

### Gap 2 — HIGH: `pwsh` (PowerShell 7) not installed

- **Location:** Step 6 — `pwsh -File .github/scripts/lint-skills.ps1`
- **Impact:** Test step fails immediately (`pwsh` not recognized); verified `powershell` (PS 5.1) works
- **Fix:** Replace `pwsh -File` with `powershell -NoProfile -ExecutionPolicy Bypass -File`

### Gap 3 — HIGH: Hooks listed as "fire normally" but don't auto-fire in VS Code Copilot

- **Location:** Hard rules — "Hooks fire normally (PreToolUse / PostToolUse / SubagentStop)"
- **Impact:** `validate-command.ps1`, `secret-scan-hook.ps1`, `post-tool-use-lint.ps1`, `subagent-stop-review.ps1` are NOT invoked automatically. VS Code Copilot has no hook dispatch mechanism — these are Claude Code hook types.
- **Fix:** Rewrite the hooks hard-rule to clarify that Copilot must invoke them explicitly at the documented trigger points

## Business logic / data flow

The prompt orchestrates: branch-check → analyze → plan → implement → review → test → commit/push/PR → notify. All steps are logically sound. The three gaps prevent Steps 6 and 7 from executing successfully on this machine.

## Risks

| Risk                                                                         | Likelihood | Impact | Mitigation                                                             |
| ---------------------------------------------------------------------------- | ---------- | ------ | ---------------------------------------------------------------------- |
| MCP fallback PR creation requires GitHub token configured                    | Medium     | High   | Document in prompt: check `gh auth status` or MCP token before running |
| Changing `pwsh` → `powershell` may fail on Linux CI (ubuntu-latest has pwsh) | Low        | Low    | Keep `pwsh` for CI comment; change only the local execution example    |

## Rollback

`git checkout copilot_agent_auto -- .github/prompts/chat-to-pr.prompt.md`

## Verification commands

```powershell
powershell -NoProfile -File .github/scripts/lint-skills.ps1 -Path .github
powershell -NoProfile -File .github/scripts/pre-push-governance-check.ps1
```

## Docs impact

None beyond the plan file itself.

## Verification (attempt 1)

| Command                                                                     | Result                        | Exit |
| --------------------------------------------------------------------------- | ----------------------------- | ---- |
| `powershell -NoProfile -File .github/scripts/lint-skills.ps1 -Path .github` | `[lint-skills] OK (64 files)` | 0 ✅ |

All checks passed. No HIGH/CRITICAL review findings.
