# Plans

Thư mục lưu kế hoạch (plan) cho mọi feature / fix / migration / security / data / operational change theo `planning-governance` + `banking-grade-engineering`.

## Cấu trúc

- `tasks/` — plan per-task do `/chat-to-pr` (hoặc agent `planner`) tạo. Mỗi file đặt tên `<UTC-yyyymmdd-HHMMSS>-<branch-slug>.md`. Xem [tasks/README.md](tasks/README.md) để biết template.
- Các plan dài hạn (multi-phase roadmap, ADR-level program plan) đặt trực tiếp ở thư mục này dưới dạng `phase-NN-<slug>.md` hoặc `roadmap-<slug>.md` khi cần.

## Nguyên tắc

- **Plan trước khi code.** Không edit khi chưa có plan được approve (trừ docs-only).
- **Plan là artifact.** File plan được commit cùng working branch và nhúng nguyên văn vào PR body.
- **Reference-first / Component-first / Blocked-rules wins.** Xem `.github/copilot-instructions.md`.
- **No silent code.** Plan phải nêu scope, affected files, security/privacy/data impact, risks, rollback, verification commands, docs impact.

Hiện tại thư mục chưa có roadmap-level plan nào — sẵn sàng cho project mới.
