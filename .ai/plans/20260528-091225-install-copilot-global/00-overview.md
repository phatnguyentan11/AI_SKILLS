# Add install.ps1 — global & local install for GitHub Copilot governance package

| Field        | Value                                               |
| ------------ | --------------------------------------------------- |
| Run ID       | 20260528-091225-install-copilot-global              |
| Status       | implemented                                         |
| Branch       | copilot/install-copilot-global                      |
| Risk class   | low                                                 |
| Requested by | local                                               |
| Max attempts | 3                                                   |
| Phases       | 2 — `01-phase-analysis.md`, `02-phase-implement.md` |

## Goal

Thêm một script cài đặt (`install.ps1`) ở root của repo này để người dùng có thể:

1. **Cài global** (`-Scope Global`): copy agents, prompts, instructions, skills vào VS Code User data folder (`%APPDATA%\Code\User\`) — có hiệu lực trên toàn bộ máy không phụ thuộc project.
2. **Cài local** (`-Scope Local`): scaffold `.github/` folder và governance files vào một target project.
3. **Option `-RemoveMemory`**: xóa plan files cũ (draft/implemented) và state cũ để "reset" bộ nhớ governance.
4. **Option `-Uninstall`**: gỡ bỏ những gì đã cài (global hoặc local).

## Scope

- **New files:**
  - `install.ps1` — entry-point script ở repo root
  - `.github/scripts/install-global.ps1` — logic cài global vào VS Code User folder
  - `.github/scripts/install-local.ps1` — logic scaffold vào target project
  - `.github/scripts/remove-memory.ps1` — xóa plan files cũ + state cũ
- **Modified files:** none
- **Affected business flows:** onboarding mới, clean-up governance state
- **Affected data:** plan files trong `.github/plans/`, VS Code User data folder

## Non-goals

- Không publish lên VS Code Marketplace hay npm
- Không tự động restart VS Code sau khi cài
- Không modify `settings.json` của VS Code (người dùng tự bật extensions)
- Không cài MCP servers (đã có `.mcp.json.example` riêng)

## Global install paths (VS Code User data)

| Artifact     | Source                                   | Destination                         |
| ------------ | ---------------------------------------- | ----------------------------------- |
| Agents       | `.github/agents/*.agent.md`              | `%APPDATA%\Code\User\agents\`       |
| Prompts      | `.github/prompts/*.prompt.md`            | `%APPDATA%\Code\User\prompts\`      |
| Instructions | `.github/instructions/*.instructions.md` | `%APPDATA%\Code\User\instructions\` |
| Skills       | `.github/skills\` (whole folder)         | `%APPDATA%\Code\User\skills\`       |

## Local install paths (target project)

| Artifact          | Source                                             | Destination                                |
| ----------------- | -------------------------------------------------- | ------------------------------------------ |
| Governance folder | `.github/`                                         | `<target>\.github\` (merge, not overwrite) |
| Root files        | `AGENTS.md`, `CLAUDE.md`, `.copilot-settings.json` | `<target>\`                                |
| Hook install      | auto-run `install-hooks.ps1`                       | target repo git config                     |

## Global git hooks scope

**Cả format/lint và plan-gate** đều được cài global.

`plan-gate-check.ps1` dùng `git rev-parse --show-toplevel` để tìm repo root của repo đang commit — không hardcode path nào. **Tự skip nếu repo không có `.github/plans/`** → an toàn cho mọi repo.

| Hook                      | Global? | Lý do                                                                     |
| ------------------------- | ------- | ------------------------------------------------------------------------- |
| `format-staged-files.ps1` | ✅      | Dùng PATH tools, không cần repo structure                                 |
| `plan-gate-check.ps1`     | ✅      | Tự skip nếu repo không có plans folder; tìm repo root qua `git rev-parse` |

Cơ chế:

1. Copy `format-staged-files.ps1` + `plan-gate-check.ps1` → `~\.ai-governance\scripts\`
2. Copy `pre-commit` (gọi cả 2 scripts, dùng path `~\.ai-governance\scripts\`) → `~\.ai-governance\hooks\`
3. `git config --global core.hooksPath ~\.ai-governance\hooks`
4. Uninstall: `git config --global --unset core.hooksPath` + xóa folder

## Remove memory scope

| Item                                                        | Action                            |
| ----------------------------------------------------------- | --------------------------------- |
| `.github/plans/*/00-overview.md` with `Status: draft`       | Delete entire plan folder         |
| `.github/plans/*/00-overview.md` with `Status: implemented` | Delete entire plan folder         |
| `.github/plans/*/00-overview.md` with `Status: approved`    | **Keep** (still active)           |
| VS Code User folder files (if `-Scope Global`)              | Remove copied files only          |
| Local `.github/` scaffold (if `-Scope Local`)               | Offer removal of scaffolded files |

## Risks

| ID   | Risk                                                             | Mitigation                                                     |
| ---- | ---------------------------------------------------------------- | -------------------------------------------------------------- |
| R-01 | Overwrite user's existing custom agents/prompts in global folder | Prompt confirmation; backup old files with `.bak` suffix       |
| R-02 | `Code\User\agents\` / `instructions\` folder may not exist yet   | Script creates folders if missing                              |
| R-03 | Local install stomps on target project's existing `.github\`     | `--Merge` mode: only add files that don't exist; skip existing |
| R-04 | RemoveMemory accidentally deletes approved active plan           | Guard: only delete `draft` and `implemented` status            |
| R-05 | VS Code Insiders / different install path                        | Auto-detect: check `Code`, `Code - Insiders`, `Code - OSS`     |

## Rollback

Script không tự commit gì. Rollback toàn bộ là xóa các file đã copy:

- Global: xóa `%APPDATA%\Code\User\agents\`, `prompts\`, `instructions\`, `skills\` mà script đã tạo
- Local: `git checkout -- .github/` trong target project
- Memory: không rollback được (plan files đã xóa không có git undo trừ khi dùng `git stash`)

Để an toàn, script in danh sách file sẽ thay đổi trước khi thực hiện (`-WhatIf` support).

## Verification commands

```powershell
# Sau khi cài global, kiểm tra file đã copy
Test-Path "$env:APPDATA\Code\User\agents\planner.agent.md"
Test-Path "$env:APPDATA\Code\User\prompts\plan.prompt.md"

# Sau khi remove memory, kiểm tra chỉ còn approved plans
Get-ChildItem .github\plans -Filter "00-overview.md" -Recurse | Select-String "Status.*draft|Status.*implemented"

# Chạy existing tests
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/tests/plan-gate.Tests.ps1
```

## Docs updates

- `.github/docs/project-changelog.md`
- `.github/docs/feature-delivery-log.md`
- `.github/introduce/README.md` — thêm section **Installation** (máy mới, reset, uninstall)
- `README.md` hoặc `AGENTS.md` — thêm hướng dẫn install

## Approvals needed

- Local user (bạn)

## Unresolved questions

- none
