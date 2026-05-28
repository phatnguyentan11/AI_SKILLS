# Phase 1: Analysis

| Field  | Value   |
| ------ | ------- |
| Phase  | 1 of 2  |
| Status | planned |

## Goal

Hiểu rõ cấu trúc của package, xác định đúng VS Code User data paths trên các OS/editions khác nhau, và thiết kế contract của `install.ps1`.

## Findings

### VS Code User data paths (Windows)

| Edition          | Path                              |
| ---------------- | --------------------------------- |
| VS Code stable   | `%APPDATA%\Code\User\`            |
| VS Code Insiders | `%APPDATA%\Code - Insiders\User\` |
| VS Code OSS      | `%APPDATA%\Code - OSS\User\`      |

Script sẽ auto-detect edition đang dùng bằng cách kiểm tra path nào tồn tại.

### Copilot global customization paths

Theo VS Code docs (2026), các sub-folders trong `User\` được Copilot đọc:

| Type              | Sub-folder                                   |
| ----------------- | -------------------------------------------- |
| Prompt files      | `User\prompts\`                              |
| Agent files       | `User\agents\`                               |
| Instruction files | `User\instructions\`                         |
| Skills            | `User\skills\` (or referenced within agents) |

### Source artifacts trong repo này

| Type              | Source glob                              |
| ----------------- | ---------------------------------------- |
| Agents            | `.github/agents/*.agent.md`              |
| Prompts           | `.github/prompts/*.prompt.md`            |
| Instructions      | `.github/instructions/*.instructions.md` |
| Skills            | `.github/skills/**` (entire tree)        |
| Hooks scripts     | `.github/scripts/`                       |
| Hooks             | `.github/hooks/`                         |
| Copilot knowledge | `.github/copilot/`                       |

### install.ps1 contract

```
install.ps1
  [-Scope <Global|Local>]    # default: Global
  [-TargetPath <path>]       # for Local scope; default: current dir
  [-RemoveMemory]            # delete old draft/implemented plan folders
  [-Uninstall]               # reverse the install
  [-Force]                   # skip confirmations
  [-WhatIf]                  # dry run, print what would change
```

## Affected files

| File                                 | Change                         |
| ------------------------------------ | ------------------------------ |
| `install.ps1`                        | NEW — entry-point at repo root |
| `.github/scripts/install-global.ps1` | NEW — global install logic     |
| `.github/scripts/install-local.ps1`  | NEW — local scaffold logic     |
| `.github/scripts/remove-memory.ps1`  | NEW — plan cleanup logic       |

## Tasks

1. Read VS Code Copilot docs for exact folder paths (done above)
2. Enumerate all source artifacts to copy
3. Design `install.ps1` parameter contract
4. Identify edge cases: existing files, VS Code edition detection, Windows vs WSL

## Rollback checkpoint

Phase 1 is read-only analysis. No rollback needed.

## Verification (attempt 1)

| Command               | Result | Notes           |
| --------------------- | ------ | --------------- |
| Read VS Code docs     | done   | Paths confirmed |
| List source artifacts | done   | 4 types         |
