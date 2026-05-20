# Plan: Remove Jira/Atlassian references from project

**Branch:** `copilot/remove-jira-references`  
**Timestamp:** 2026-05-19T12:00:00Z  
**Risk class:** low  
**Attempt:** 1 / 3

---

## Goal

The project no longer targets Jira / Atlassian as an integration target. All references to Jira, Atlassian Rovo MCP (MCP-001), Confluence, `jira-intake` skill/agent/prompt, `/jira-to-pr` prompt, `JIRA_PROJECT_KEY`, `ATLASSIAN_CLOUD_ID`, `CONFLUENCE_SPACE_KEY`, and `atlassian-rovo` must be removed from the codebase.

## Scope

- Remove entirely (file deletion): 5 files that exist solely to support the Jira integration path.
- Edit (partial removal): 20+ files where Jira appears as a reference, note, deferred entry, or diagram node.
- No functionality changes to the active chat-driven local loop.

## Non-goals

- Not removing the `cloud-orchestrator.agent.md` or `auto-loop.prompt.md` files (they are still relevant for the general cloud-agent concept, just with Jira-specific content cleaned).
- Not altering `blocked-rules.md` or security policy.
- Not touching active skills or prompts that do not reference Jira.

## Affected files

### Delete (5 files)

| File                                                          | Reason                                                           |
| ------------------------------------------------------------- | ---------------------------------------------------------------- |
| `.github/agents/jira-intake.agent.md`                         | Entire file is the Jira Intake agent — not relevant without Jira |
| `.github/prompts/jira-to-pr.prompt.md`                        | Entire file is the `/jira-to-pr` deferred prompt                 |
| `.github/skills/jira-intake/SKILL.md`                         | Entire skill is Jira intake — no longer needed                   |
| `.github/skills/jira-intake/reference/plan-input-template.md` | Jira-specific plan input template                                |
| `.github/copilot/cloud-agent-jira-setup.md`                   | Jira + Atlassian setup instructions, no longer relevant          |

### Edit (22 files)

| File                                                               | Changes                                                                               |
| ------------------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| `.mcp.json`                                                        | Remove "Phase 7 note" comment about Jira                                              |
| `.vscode/mcp.json`                                                 | Same comment removal                                                                  |
| `.github/introduce/01-system-overview.md`                          | Remove Jira diagram node, "deferred" items, and "Jira/Atlassian" bullet               |
| `.github/introduce/02-huong-dan-su-dung.md`                        | Remove `/jira-to-pr (deferred)` flowchart node and `jira-intake` table row            |
| `.github/introduce/04-quick-reference.md`                          | Remove mindmap `/jira-to-pr` node and two `jira-intake` table rows                    |
| `.github/agents/cloud-orchestrator.agent.md`                       | Remove `jira-intake` from tools list in description and runtime metadata              |
| `.github/prompts/auto-loop.prompt.md`                              | Remove Jira-specific description, `jira_key` input, and `@jira-intake` step           |
| `.github/prompts/loop-health.prompt.md`                            | Replace "file Jira sub-task" with generic escalation text                             |
| `.github/prompts/mcp-bootstrap.prompt.md`                          | Remove Atlassian env vars from description and step 3                                 |
| `.github/copilot/agent-runtime-policy.md`                          | Remove `jira-intake` row from permission matrix                                       |
| `.github/copilot/agent-catalog.md`                                 | Remove `jira-intake.agent.md` entry row                                               |
| `.github/copilot/mcp-server-registry.md`                           | Remove MCP-001 atlassian-rovo row and the entire "Deferred entries" re-enable section |
| `.github/copilot/mcp-setup-guide.md`                               | Remove MCP-001 atlassian-rovo section                                                 |
| `.github/copilot/skills-index.md`                                  | Remove `jira-intake` row from promoted skills table                                   |
| `.github/copilot/prompt-catalog.md`                                | Remove `jira-to-pr.prompt.md` row from prompt table                                   |
| `.github/copilot/mcp-gateway-policy.md`                            | Remove `jira-intake` references in RBAC and tool-allowlist examples                   |
| `.github/skills/cloud-agent-runbook/SKILL.md`                      | Remove `jira_key` trigger example and Atlassian auth escalation bullet                |
| `.github/skills/mcp-integration-governance/scripts/verify-mcp.ps1` | Remove MCP-001 atlassian block and Atlassian env-var checks                           |
| `.github/docs/adr/ADR-0001-adopt-mcp-skills-cloud-agent.md`        | Remove / update Jira/Atlassian references to reflect removal                          |
| `.github/docs/adr/ADR-0002-mcp-gateway.md`                         | Remove Atlassian Rovo as an example direct-MCP client                                 |
| `.github/docs/threat-model.md`                                     | Update T14 to remove Jira webhook vector mention                                      |
| `.github/copilot/cloud-agent-config.yml`                           | Remove atlassian-rovo deferred comment                                                |

## Business logic / data flow impact

- No active runtime paths are affected. Jira/Atlassian was already DEFERRED and `atlassian-rovo` was not in any active `.mcp.json` server configuration.
- The `verify-mcp.ps1` script currently pings `https://mcp.atlassian.com/v1/mcp` and checks three Atlassian env vars. Removing this is safe; it reduces noise for developers without Atlassian access.
- The `mcp-bootstrap.prompt.md` check for `ATLASSIAN_CLOUD_ID`, `JIRA_PROJECT_KEY`, `CONFLUENCE_SPACE_KEY` is removed — no replacement needed (these env vars no longer apply).
- `EX-001` exception in `blocked-rules.md` covers `verify-mcp.ps1` outbound HTTP — after removing the Atlassian check, the script still performs outbound HTTP for no remaining MCP-001 call, so no change to EX-001 is needed (other checks are local).

## Security / privacy risk

- Low: documentation-only and script cleanup. No code logic changes, no auth changes, no data contracts modified.
- Removing the Atlassian endpoint ping from `verify-mcp.ps1` slightly reduces the outbound network surface.

## Rollback

All deletions and edits are in version control. To revert: `git revert <commit>` or `git checkout AI_AGENT_LOOP -- <file>`.

## Verification commands (attempt 1)

```powershell
pwsh -File .github/scripts/lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

Also confirm no remaining Jira references exist:

```powershell
Select-String -Path .\.github -Recurse -Include "*.md","*.yml","*.yaml","*.json","*.jsonc","*.ps1" -Pattern "jira|atlassian|rovo|confluence|JIRA_PROJECT_KEY" -CaseSensitive:$false | Where-Object { $_.Path -notmatch "plans\\tasks" } | Select-Object Path, LineNumber, Line
```

## Docs impact

- `.github/copilot/mcp-server-registry.md` — MCP-001 row removed; remaining 3 servers unchanged.
- `.github/copilot/mcp-setup-guide.md` — MCP-001 setup section removed.
- ADRs updated to reflect current state (Atlassian no longer in scope).

## Unresolved questions

None.

---

## Verification (attempt 1)

| Check                                              | Result                                                                                     |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `pwsh -File .github/scripts/lint-skills.ps1`       | OK (63 files)                                                                              |
| `pre-push-governance-check.ps1 -Mode Warn`         | 3 warnings — all pre-existing approved exceptions (EX-001, EX-002, EX-003); 0 new warnings |
| Residual Jira/Atlassian scan (`.github/**`)        | 0 matches                                                                                  |
| Residual Jira/Atlassian scan (root JSON/MCP files) | 0 matches                                                                                  |

**Security review findings:** None. All changes are documentation/configuration cleanup. No active runtime paths affected. No auth, data, or secrets changes. LOW severity residual risk only (approved exceptions).
