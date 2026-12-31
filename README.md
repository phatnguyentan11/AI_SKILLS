# AI_SKILLS

Bộ luật, agent, skill và hook giúp **GitHub Copilot** và **Claude Code** làm việc theo chuẩn banking-grade: đọc trước, lập plan, chờ duyệt, rồi mới sửa và kiểm chứng.

## Có gì

- **Một bộ luật cho hai trợ lý.** Phần dùng chung ở `.ai/`; bản cho Copilot (`.github/`) và Claude Code (`.claude/`) được sinh tự động.
- **3 hook** chặn sửa file khi chưa gõ `APPROVED`, AI tự gửi hoặc hẹn giờ `APPROVED`, lệnh nguy hiểm, ghi secret hoặc số thẻ, và đọc file secret. Hook lỗi thì chặn.
- **Chat bình thường, AI tự chọn agent:** feature, CR hoặc BRS chạy trọn flow từ phân tích đến test, review và báo cáo ([delivery-flow](.ai/skills/delivery-flow/SKILL.md)).
- **Hai lần duyệt:** duyệt hướng xử lý, rồi duyệt plan. Hồ sơ từng task lưu ở `task/`, chỉ trên máy bạn.
- **Hỏi tới khi đúng ý:** AI trình bày lại yêu cầu cho tới khi bạn xác nhận, không gợi ý nghiệp vụ, và chỉ báo kết quả test đã chạy thật.
- **7 agent** với quyền giới hạn theo vai và **36 skill**, dùng luôn như slash command.
- **CI** kiểm tra bản Copilot và Claude khớp bản gốc, hook còn chặn đúng, và quét secret.

## Cấu trúc

| Thư mục | Chứa |
| --- | --- |
| `.ai/` | Dùng chung: luật, agent, skill, hook, script, docs, plan. **Chỉ sửa ở đây** |
| `.github/` | Bản cho Copilot, cấu hình hook của Copilot, workflow và mẫu pull request |
| `.claude/` | Bản cho Claude Code và cấu hình hook của Claude Code |

`.github/` và `.claude/` không trỏ sang nhau; lint và CI báo lỗi nếu có.

## Bắt đầu

| Bạn muốn | Đọc |
| --- | --- |
| Cài vào project | [INSTALL.md](INSTALL.md) |
| Dùng hằng ngày | [Hướng dẫn sử dụng](.ai/introduce/02-huong-dan-su-dung.md), [Tra nhanh](.ai/introduce/04-quick-reference.md) |
| Hiểu kiến trúc | [System overview](.ai/docs/system-overview.md) |
| Xem luật cấm | [Blocked rules](.ai/governance/blocked-rules.md) |
| Tìm tên mới của lệnh cũ | [Command catalog](.ai/governance/prompt-catalog.md) |

## Sửa package

1. Sửa ở `.ai/`. Không sửa tay file có dòng "Generated from".
2. Chạy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\sync-ai.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Strict
```

3. Cập nhật [changelog](.ai/docs/project-changelog.md), rồi commit cả bản gốc và bản sinh ra.

## Giới hạn

Hook và CI không thay người review. Chúng không chặn được file ghi qua lệnh shell và không biết luật nghiệp vụ đúng hay sai. Package không ghi audit log, CI không quét số thẻ.

Skill .NET và SQL giả định project dùng .NET 8 và Dapper. Project khác stack: sửa phần "Local overrides" ở đầu các skill đó.
