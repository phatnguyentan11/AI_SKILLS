# Giới thiệu — Hướng dẫn sử dụng Project AI

Đây là cửa vào chính thức cho bộ tài liệu hướng dẫn sử dụng Project AI trong repository này. Folder này chỉ tập trung vào cách developer đọc, hỏi, dùng agent/skill, và chạy local governance check.

## Bộ tài liệu đang dùng

| Tài liệu                                           | Dành cho                       | Dùng khi                                           |
| -------------------------------------------------- | ------------------------------ | -------------------------------------------------- |
| [system-overview.md](../docs/system-overview.md) | Tech lead, architect, reviewer | Cần tổng quan hệ thống |
| [02-huong-dan-su-dung.md](02-huong-dan-su-dung.md) | Developer | Cần đọc cách dùng Project AI hàng ngày |
| [04-quick-reference.md](04-quick-reference.md) | Developer | Cần tra nhanh lệnh, agent, skill |
| [ai-demo-practical-guide-slides.html](ai-demo-practical-guide-slides.html) | Người trình bày | Cần slide demo |

## Cách đọc nhanh

```mermaid
flowchart LR
    A["Developer vào repo"] --> B{"Cần làm gì?"}
    B -->|"Hiểu hệ thống"| C["docs/system-overview.md"]
    B -->|"Dùng hàng ngày"| D["02-huong-dan-su-dung.md"]
```

## Nguyên tắc sử dụng Project AI

- Đọc scope trước: Project AI này là package luật và quy trình cho GitHub Copilot và Claude Code, không phải application runtime.
- Hỏi AI theo việc cần làm: plan, analyze, explain, fix, review, test, docs-update.
- Chọn agent đúng vai: Planner cho plan, System Analyst cho codebase/flow, Code Reviewer/Security Reviewer cho review, Tester cho verification. Cập nhật docs dùng skill `/docs-base-maintenance`.
- Dùng skill khi cần chuyên môn: banking-grade, system-analysis, secure-code-review, testing-verification, docs-base-maintenance.
- Chạy local check trước khi đẩy thay đổi:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Warn
```

## Giới hạn hiện tại

- Có 3 agent hook, governance check chạy tay hoặc trong CI. Không có script cài đặt, không có git hook.
- Branch protection phải tự bật trên GitHub.
- Không đưa secret, PII, customer data, card/account data, raw production log vào prompt hoặc docs.
- Copilot và Claude Code hỗ trợ phân tích và thực thi, nhưng human review vẫn là bước quyết định cuối.

## Cài đặt

Không còn script cài. Nhờ AI cài, nâng cấp hoặc gỡ theo [INSTALL.md](../../INSTALL.md).

### Dọn plan cũ

```powershell
# Xem trước
powershell -File .ai\scripts\remove-memory.ps1 -WhatIf

# Xóa plan cũ draft/implemented trong .ai/plans/, giữ approved. Không đụng task/
powershell -File .ai\scripts\remove-memory.ps1 -Force
```
