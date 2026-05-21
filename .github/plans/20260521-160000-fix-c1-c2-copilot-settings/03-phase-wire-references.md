# Phase 3: Wire references vào governance files

| Field  | Value       |
| ------ | ----------- |
| Phase  | 3 of 3      |
| Status | planned     |

## Goal

Update 4 governance files để reference `.copilot-settings.json` và thêm Context Load Order directive vào `copilot-instructions.md` — giải quyết C2 token budget bằng load-priority rõ ràng.

## Affected files

| File | Change |
| ---- | ------ |
| `.github/copilot-instructions.md` | Thêm `## Context Load Order` section (≤8 lines) + reference `.copilot-settings.json` vào Package Map |
| `AGENTS.md` | Thêm settings file vào Project identity |
| `.github/copilot/agent-runtime-policy.md` | Thêm source-of-truth footnote |
| `.github/docs/project-docs-base.md` | Thêm `.copilot-settings.json` vào Current Scope |

## Tasks

### Task 3.1 — Update `copilot-instructions.md`

**a)** Thêm `## Context Load Order` ngay sau dòng title `# GitHub Copilot Repository Instructions`:

```markdown
## Context Load Order

When context window is under pressure, load in this priority order and stop when budget is exhausted:
1. **Tier 1 (always — ≤10k tokens)**: `blocked-rules.md` → this file
2. **Tier 2 (task-relevant — ≤20k tokens)**: active agent/skill + `workflow-playbook.md` + `banking-grade-engineering.md`
3. **Tier 3 (on-demand)**: `references/`, `docs/aspnet/`, `plans/`, `introduce/`

Numeric thresholds: see `.copilot-settings.json` at workspace root. If only Tier 1 fits, note "reduced context mode" in the response.
```

**b)** Trong `## Package Map`, append "`; settings: .copilot-settings.json (token limits, agent runtime defaults — single source of truth for all numeric thresholds)`" vào cuối dòng hiện tại.

---

### Task 3.2 — Update `AGENTS.md`

Trong `## Project identity`, thêm dòng sau `plans`:
```markdown
- Numeric settings (token limits, max turns, effort caps): `.copilot-settings.json` (root, same level as `.mcp.json`).
```

---

### Task 3.3 — Update `agent-runtime-policy.md`

Thêm note ngay sau title `# Agent Runtime Policy`:
```markdown
> **Numeric source of truth**: `.copilot-settings.json` at workspace root. Values in tables below are defaults; the settings file is the canonical reference.
```

---

### Task 3.4 — Update `project-docs-base.md`

Trong `## Current Scope`, thêm:
```markdown
- `.copilot-settings.json` — root-level numeric settings (token tier limits, agent runtime defaults, secret scan thresholds, notification payload caps, MCP review cadence). Cùng cấp với `.mcp.json`.
```

## Rollback checkpoint

```powershell
git checkout HEAD~1 -- .github/copilot-instructions.md AGENTS.md .github/copilot/agent-runtime-policy.md .github/docs/project-docs-base.md
```

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |
| `Select-String "Context Load Order" .github/copilot-instructions.md` | — | Expect 1 match |
| `Select-String "copilot-settings.json" .github/copilot-instructions.md` | — | Expect 2 matches (section + Package Map) |
| `Select-String "copilot-settings.json" AGENTS.md` | — | Expect 1 match |
| `Select-String "copilot-settings.json" .github/copilot/agent-runtime-policy.md` | — | Expect 1 match |
| `Select-String "copilot-settings.json" .github/docs/project-docs-base.md` | — | Expect 1 match |
| `pwsh -File .github/scripts/lint-skills.ps1` | — | Expect no errors |
| `powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn` | — | Expect PASS hoặc WARN |

<!-- Retry sections appended in-place by implementer-pr -->
