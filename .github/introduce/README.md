# Introduce - Project AI Usage Guide

Day la cua vao chinh thuc cho bo tai lieu huong dan su dung Project AI trong repository nay. Folder nay chi tap trung vao cach developer doc, hoi, dung prompt/agent/skill, va chay local governance check.

## Mo ban HTML

Mo [html/index.html](html/index.html) de xem ban huong dan HTML. Toan bo HTML nam trong folder rieng `html/`; Markdown van giu o root cua `introduce/` de GitHub va local check doc duoc.

## Bo tai lieu dang dung

| Tai lieu                                                       | Danh cho                       | Dung khi                                                            |
| -------------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------------- |
| [html/index.html](html/index.html)                             | Tat ca nguoi doc               | Can luong doc nhanh ve cach su dung Project AI                      |
| [html/overview.html](html/overview.html)                       | Tech lead, architect, reviewer | Can hieu cau truc Project AI, thanh phan, boundary local-only       |
| [html/usage.html](html/usage.html)                             | Developer                      | Can thao tac hang ngay: hoi AI, chon prompt, chon agent, chay check |
| [html/tutorial-agent-flow.html](html/tutorial-agent-flow.html) | Developer, reviewer            | Can xem luong Agent tu request den plan, implement, verify          |
| [html/quick-reference.html](html/quick-reference.html)         | Developer hang ngay            | Can tra nhanh command, prompt, agent, safety rule                   |
| [01-system-overview.md](01-system-overview.md)                 | Tech lead, architect, reviewer | Can doc Markdown ve tong quan he thong                              |
| [02-huong-dan-su-dung.md](02-huong-dan-su-dung.md)             | Developer                      | Can doc Markdown ve cach dung Project AI                            |
| [04-quick-reference.md](04-quick-reference.md)                 | Developer hang ngay            | Can cheat sheet Markdown                                            |

## Cach doc nhanh

```mermaid
flowchart LR
    A["Developer vao repo"] --> B["Mo html/index.html"]
    B --> C{"Can lam gi?"}
    C -->|"Hieu he thong"| D["overview.html hoac 01-system-overview.md"]
    C -->|"Dung hang ngay"| E["usage.html hoac 02-huong-dan-su-dung.md"]
    C -->|"Doc luong Agent"| F["tutorial-agent-flow.html"]
    C -->|"Tra cuu nhanh"| G["quick-reference.html hoac 04-quick-reference.md"]
```

## Nguyen tac su dung Project AI

- Doc scope truoc: Project AI nay la package `.github/`, khong phai application runtime.
- Hoi AI theo viec can lam: plan, analyze, explain, fix, review, test, docs-update.
- Chon agent dung vai: Planner cho plan, System Analyst cho codebase/flow, Code Reviewer/Security Reviewer cho review, Tester cho verification, Docs Manager cho docs.
- Dung skill khi can chuyen mon: banking-grade, system-analysis, secure-code-review, testing-verification, docs-base-maintenance.
- Chay local check truoc khi day thay doi:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn
```

## Gioi han hien tai

- Chi local-only: setup script, local hook, local governance check.
- Khong them PR template, CODEOWNERS, branch protection, GitHub Actions hoac CI/CD enforcement trong giai doan nay.
- Khong dua secret, PII, customer data, card/account data, raw production log vao prompt hoac docs.
- Copilot ho tro phan tich va thuc thi, nhung human review van la buoc quyet dinh cuoi.

## Installation

### May moi — cai 1 lan, co hieu luc tren toan bo may

```powershell
# 1. Clone repo nay ve
git clone <url> D:\tools\ai-governance
cd D:\tools\ai-governance

# 2. Cai global — agents/prompts/instructions/skills vao VS Code + global git hook
.\install.ps1

# 3. Khoi dong lai VS Code de nhan agents va prompts moi
```

Sau khi cai global:

- Moi project tren may tu dong co Copilot agents (`/plan`, `/review`, planner, security-reviewer...)
- Pre-commit hook (format + plan-gate) chay tren moi repo
- Plan-gate tu skip neu repo khong co `.github/plans/` — an toan voi repo khong dung governance

### Cai vao mot project cu the (full enforcement)

```powershell
.\install.ps1 -Scope Local -TargetPath D:\Projects\my-project
```

Them vao project: `.github/` scaffold, `AGENTS.md`, `CLAUDE.md`, `.copilot-settings.json`,
va cai per-repo git hook (plan-gate bat buoc, block commit neu khong co approved plan).

### Reset / nang cap len version moi

```powershell
# Ghi de file cu + xoa plan history cu (draft/implemented)
.\install.ps1 -Force -RemoveMemory
```

### Go cai dat

```powershell
# Go global (VS Code files + git global hook)
.\install.ps1 -Uninstall

# Go local (chi project cu the)
.\install.ps1 -Uninstall -Scope Local -TargetPath D:\Projects\my-project
```

### Xem truoc — khong thay doi gi

```powershell
.\install.ps1 -WhatIf
.\install.ps1 -Scope Local -TargetPath D:\Projects\my-project -WhatIf
```

### Don dep plan history

```powershell
# Xem truoc
.\install.ps1 -RemoveMemory -WhatIf

# Xoa draft/implemented plans (giu approved)
.\install.ps1 -RemoveMemory -Force
```

### Tham so tong hop

| Flag                 | Y nghia                                               |
| -------------------- | ----------------------------------------------------- |
| `-Scope Global`      | (mac dinh) Cai vao VS Code User + global git hook     |
| `-Scope Local`       | Scaffold `.github/` vao target project                |
| `-TargetPath <path>` | Duong dan target project (dung voi Local)             |
| `-RemoveMemory`      | Xoa plan folders cu (draft/implemented), giu approved |
| `-Uninstall`         | Go bo nhung gi da cai                                 |
| `-Force`             | Ghi de file cu khong hoi, tao backup `.bak`           |
| `-WhatIf`            | Dry run — in danh sach thay doi, khong thuc hien      |
