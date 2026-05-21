# Plans

Thư mục lưu kế hoạch (plan) cho mọi feature / fix / migration / security / data / operational change theo `planning-governance` + `banking-grade-engineering`.

## Cấu trúc

- **`<UTC-yyyymmdd-HHMMSS>-<branch-slug>/`** — per-task plan folder do **Planner agent** tạo. Mỗi folder chứa:
  - `00-overview.md` — goal, scope, non-goals, risk, branch, rollback, verification, docs, approvals, unresolved questions
  - `01-phase-<name>.md`, `02-phase-<name>.md`, … — mỗi phase một file
  - Luôn có tối thiểu 2 phase. Sau khi plan tạo xong, dùng **Implementer PR agent** với `plan_file=.github/plans/<ts>-<slug>/` để implement.
- **`tasks/`** — lịch sử (legacy). Các plan file đơn (ᮡng `<ts>-<slug>.md`) từ trước khi đổi sang convention folder-per-task. Giữ nguyên làm audit trail; không tạo file mới ở đây nữa.
- Các plan dài hạn (multi-phase roadmap, ADR-level program plan) đặt trực tiếp ở thư mục này dưới dạng `roadmap-<slug>.md` khi cần.

## Nguyên tắc

- **Plan trước khi code.** Không edit khi chưa có plan được approve (trừ docs-only).
- **Plan là artifact.** File plan được commit cùng working branch và nhúng nguyên văn vào PR body.
- **Reference-first / Component-first / Blocked-rules wins.** Xem `.github/copilot-instructions.md`.
- **No silent code.** Plan phải nêu scope, affected files, security/privacy/data impact, risks, rollback, verification commands, docs impact.

Hiện tại thư mục chưa có roadmap-level plan nào — sẵn sàng cho project mới.
