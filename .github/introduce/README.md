# Giới thiệu — Hướng dẫn sử dụng Project AI

Đây là cửa vào chính thức cho bộ tài liệu hướng dẫn sử dụng Project AI trong repository này. Folder này chỉ tập trung vào cách developer đọc, hỏi, dùng prompt/agent/skill, và chạy local governance check.

## Bộ tài liệu đang dùng

| Tài liệu                                           | Dành cho                       | Dùng khi                                           |
| -------------------------------------------------- | ------------------------------ | -------------------------------------------------- |
| [01-system-overview.md](01-system-overview.md)     | Tech lead, architect, reviewer | Cần đọc Markdown về tổng quan hệ thống             |
| [02-huong-dan-su-dung.md](02-huong-dan-su-dung.md) | Developer                      | Cần đọc Markdown về cách dùng Project AI hàng ngày |

## Cách đọc nhanh

```mermaid
flowchart LR
    A["Developer vào repo"] --> B{"Cần làm gì?"}
    B -->|"Hiểu hệ thống"| C["01-system-overview.md"]
    B -->|"Dùng hàng ngày"| D["02-huong-dan-su-dung.md"]
```

## Nguyên tắc sử dụng Project AI

- Đọc scope trước: Project AI này là package `.github/`, không phải application runtime.
- Hỏi AI theo việc cần làm: plan, analyze, explain, fix, review, test, docs-update.
- Chọn agent đúng vai: Planner cho plan, System Analyst cho codebase/flow, Code Reviewer/Security Reviewer cho review, Tester cho verification, Docs Manager cho docs.
- Dùng skill khi cần chuyên môn: banking-grade, system-analysis, secure-code-review, testing-verification, docs-base-maintenance.
- Chạy local check trước khi đẩy thay đổi:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn
```

## Giới hạn hiện tại

- Chỉ local-only: setup script, local hook, local governance check.
- Không thêm PR template, CODEOWNERS, branch protection, GitHub Actions hoặc CI/CD enforcement trong giai đoạn này.
- Không đưa secret, PII, customer data, card/account data, raw production log vào prompt hoặc docs.
- Copilot hỗ trợ phân tích và thực thi, nhưng human review vẫn là bước quyết định cuối.

## Cài đặt

### Máy mới — cài 1 lần, có hiệu lực trên toàn bộ máy

```powershell
# 1. Clone repo này về
git clone <url> D:\tools\ai-governance
cd D:\tools\ai-governance

# 2. Cài global — agents/prompts/instructions/skills vào VS Code + global git hook
.\install.ps1

# 3. Khởi động lại VS Code để nhận agents và prompts mới
```

Sau khi cài global:

- Mọi project trên máy tự động có Copilot agents (`/plan`, `/review`, planner, security-reviewer…)
- Pre-commit hook (format + plan-gate) chạy trên mọi repo
- Plan-gate tự skip nếu repo không có `.github/plans/` — an toàn với repo không dùng governance

### Cài vào một project cụ thể (full enforcement)

```powershell
.\install.ps1 -Scope Local -TargetPath D:\Projects\my-project
```

Thêm vào project: `.github/` scaffold, `AGENTS.md`, `CLAUDE.md`, `.copilot-settings.json`,
và cài per-repo git hook (plan-gate bắt buộc, block commit nếu không có approved plan).

### Reset / nâng cấp lên version mới

```powershell
# Ghi đè file cũ + xóa plan history cũ (draft/implemented)
.\install.ps1 -Force -RemoveMemory
```

### Gỡ cài đặt

```powershell
# Gỡ global (VS Code files + git global hook)
.\install.ps1 -Uninstall

# Gỡ local (chỉ project cụ thể)
.\install.ps1 -Uninstall -Scope Local -TargetPath D:\Projects\my-project
```

### Xem trước — không thay đổi gì

```powershell
.\install.ps1 -WhatIf
.\install.ps1 -Scope Local -TargetPath D:\Projects\my-project -WhatIf
```

### Dọn dẹp plan history

```powershell
# Xem trước
.\install.ps1 -RemoveMemory -WhatIf

# Xóa draft/implemented plans (giữ approved)
.\install.ps1 -RemoveMemory -Force
```

### Tham số tổng hợp

| Flag                 | Ý nghĩa                                               |
| -------------------- | ----------------------------------------------------- |
| `-Scope Global`      | (mặc định) Cài vào VS Code User + global git hook     |
| `-Scope Local`       | Scaffold `.github/` vào target project                |
| `-TargetPath <path>` | Đường dẫn target project (dùng với Local)             |
| `-RemoveMemory`      | Xóa plan folders cũ (draft/implemented), giữ approved |
| `-Uninstall`         | Gỡ bỏ những gì đã cài                                 |
| `-Force`             | Ghi đè file cũ không hỏi, tạo backup `.bak`           |
| `-WhatIf`            | Dry run — in danh sách thay đổi, không thực hiện      |
