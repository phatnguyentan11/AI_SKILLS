# Phase 2: Tạo .copilot-settings.json (C2 — Single Source of Truth)

| Field  | Value       |
| ------ | ----------- |
| Phase  | 2 of 3      |
| Status | planned     |

## Goal

Tạo `.copilot-settings.json` tại root workspace (cùng cấp `.mcp.json`) chứa toàn bộ numeric settings cho AI session. File này là single source of truth — governance docs reference đến đây thay vì hard-code numbers trong markdown.

## Affected files

| File | Change |
| ---- | ------ |
| `.copilot-settings.json` | **Tạo mới** tại root |

## Tasks

1. **Tạo `.copilot-settings.json`** với nội dung:

```json
{
  "$schema": "https://raw.githubusercontent.com/nguyentanphatka/ai-skills/main/.schema/copilot-settings.schema.json",
  "_comment": "Single source of truth for AI session numeric settings. Referenced by .github/copilot-instructions.md and AGENTS.md. NOT a runtime-enforced config — consumed as governance context by AI agents.",

  "contextBudget": {
    "_comment": "Token tier thresholds. See Context Load Order in .github/copilot-instructions.md.",
    "tier1AlwaysLoadMaxTokens": 10000,
    "tier2TaskRelevantMaxTokens": 20000,
    "tier3LazyThresholdPercent": 70,
    "reducedContextModeThresholdPercent": 90
  },

  "agentRuntime": {
    "_comment": "Defaults mirror .github/copilot/agent-runtime-policy.md. Override per-agent in .agent.md files.",
    "maxTurnsDefault": 20,
    "maxTurnsOrchestrator": 60,
    "effortDefault": "medium",
    "effortHighCostApprovalRequired": ["xhigh", "max"],
    "isolationRequiredFileThreshold": 10
  },

  "secretScan": {
    "_comment": "Thresholds for .github/hooks/secret-scan-hook.ps1.",
    "maxFileSizeKbToScan": 512,
    "scanTimeoutSeconds": 30
  },

  "notifications": {
    "_comment": "Payload caps for Teams/Discord notify skills. See EX-003 in blocked-rules.md.",
    "payloadMaxBytes": 4096,
    "webhookTimeoutSeconds": 10
  },

  "mcpRegistry": {
    "_comment": "Review cadence for .github/copilot/mcp-server-registry.md.",
    "reviewCycleDays": 180
  }
}
```

2. **Verify không bị gitignore** — `.gitignore` chỉ ignore `*.local.json` patterns, file này phải được commit:
   ```powershell
   git check-ignore -v .copilot-settings.json   # expect: no output
   ```

3. **Verify valid JSON**:
   ```powershell
   Get-Content .copilot-settings.json | ConvertFrom-Json
   ```

## Rollback checkpoint

```powershell
Remove-Item .copilot-settings.json
```

## Verification (attempt 1)

| Command | Result | Notes |
| ------- | ------ | ----- |
| `Test-Path .copilot-settings.json` | — | Expect `True` |
| `Get-Content .copilot-settings.json \| ConvertFrom-Json` | — | Expect object, no parse error |
| `git check-ignore -v .copilot-settings.json` | — | Expect no output (not ignored) |

<!-- Retry sections appended in-place by implementer-pr -->
