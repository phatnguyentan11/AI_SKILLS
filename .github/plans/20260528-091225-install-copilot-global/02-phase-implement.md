# Phase 2: Implement

| Field  | Value   |
| ------ | ------- |
| Phase  | 2 of 2  |
| Status | planned |

## Goal

Viết 4 script files và entry-point `install.ps1`.

## Affected files

| File                                 | Change                                                                |
| ------------------------------------ | --------------------------------------------------------------------- |
| `install.ps1`                        | NEW — repo root entry-point, delegates to sub-scripts                 |
| `.github/scripts/install-global.ps1` | NEW — copy agents/prompts/instructions/skills to VS Code User folder  |
| `.github/scripts/install-local.ps1`  | NEW — scaffold `.github/` + root governance files into target project |
| `.github/scripts/remove-memory.ps1`  | NEW — delete plan folders with Status=draft or Status=implemented     |

## Tasks

### T1 — `remove-memory.ps1`

- Scan `.github/plans/*/00-overview.md` (and `plans/*/00-overview.md`)
- Read Status field from each file
- Delete plan folder if Status = `draft` or `implemented`
- Skip (keep) if Status = `approved`
- Print summary: N deleted, M kept
- Support `-WhatIf` (print without deleting)
- Support `-Scope Global` to also remove files from VS Code User folder
- Support `-Force` to skip confirmation prompt

### T2 — `install-global.ps1`

- Auto-detect VS Code User path (stable → Insiders → OSS)
- Create sub-folders if missing: `agents/`, `prompts/`, `instructions/`, `skills/`
- Copy `.github/agents/*.agent.md` → `User\agents\`
- Copy `.github/prompts/*.prompt.md` → `User\prompts\`
- Copy `.github/instructions/*.instructions.md` → `User\instructions\`
- Copy `.github/skills\` (recursive) → `User\skills\`
- Backup existing files with `.bak` suffix before overwrite (unless `-Force`)
- Write manifest `User\agents\.ai-governance-install.json` (version, source, timestamp)
- **Global git hooks (format + plan-gate):**
  - Copy `format-staged-files.ps1` + `plan-gate-check.ps1` → `~\.ai-governance\scripts\`
  - Write `~\.ai-governance\hooks\pre-commit` (sh) gọi cả 2 scripts từ `~\.ai-governance\scripts\`
  - `plan-gate-check.ps1` tự skip nếu repo không có `.github/plans/` → an toàn cho repo không dùng governance
  - Run `git config --global core.hooksPath "$HOME\.ai-governance\hooks"`
  - Note: `approve-plan.ps1` vẫn phải có trong từng repo (per-repo script, không copy global)
- Support `-WhatIf` and `-Uninstall`
- Uninstall: `git config --global --unset core.hooksPath`, xóa `~\.ai-governance\`

### T3 — `install-local.ps1`

- Accept `-TargetPath` (default: current directory)
- Verify target is a git repo (or create one)
- Merge-copy `.github/` to `<target>\.github\` (skip existing files unless `-Force`)
- Copy `AGENTS.md`, `CLAUDE.md`, `.copilot-settings.json` to target root (skip if exists unless `-Force`)
- Auto-run `.github/scripts/install-hooks.ps1` in target repo to set `core.hooksPath`
- Support `-WhatIf` and `-Uninstall`

### T4 — `install.ps1` (entry-point)

- Parse parameters
- Route to sub-scripts based on `-Scope`
- `-RemoveMemory` flag calls `remove-memory.ps1` before or after install
- Print final summary with Next Steps

### T5 — Update `.github/introduce/README.md`

Thêm section **## Installation** ngay sau phần "Gioi han hien tai", bao gồm:

```markdown
## Installation

### Máy mới (1 lần duy nhất)

# 1. Clone repo

git clone <url> d:\tools\ai-governance
cd d:\tools\ai-governance

# 2. Cài global — áp dụng cho mọi project trên máy

.\install.ps1 -Scope Global

### Cài vào một project cụ thể (full governance)

.\install.ps1 -Scope Local -TargetPath D:\Projects\my-project

### Reset / nâng cấp lên version mới

.\install.ps1 -Scope Global -Force -RemoveMemory

### Gỡ cài đặt

.\install.ps1 -Uninstall -Scope Global

### Xem trước (không thay đổi gì)

.\install.ps1 -Scope Global -WhatIf
```

Giải thích ngắn cho từng flag ở cuối section.

## Rollback checkpoint

All 4 new files. If needed: delete them. No existing files are modified.

## Verification (attempt 1)

| Command                                                      | Result | Notes                           |
| ------------------------------------------------------------ | ------ | ------------------------------- |
| `.\install.ps1 -WhatIf`                                      | TBD    | Dry run prints expected changes |
| `.\install.ps1 -Scope Global -WhatIf`                        | TBD    | Shows files to copy             |
| `.\install.ps1 -RemoveMemory -WhatIf`                        | TBD    | Shows plans to delete           |
| `Test-Path "$env:APPDATA\Code\User\agents\planner.agent.md"` | TBD    | After global install            |
| `plan-gate.Tests.ps1`                                        | TBD    | Must still pass (11/11)         |
