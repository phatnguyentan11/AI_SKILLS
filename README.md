# AI_SKILLS

Bộ luật, agent, skill và hook giúp **GitHub Copilot** và **Claude Code** làm việc theo chuẩn banking-grade: đọc trước, lập plan, chờ duyệt, rồi mới sửa và kiểm chứng.

## Có gì

- **Một bộ luật cho hai trợ lý.** Bản gốc ở `.github/`; bản cho Claude Code ở `.claude/` được sinh tự động.
- **3 hook** chặn sửa file khi chưa gõ `APPROVED`, lệnh nguy hiểm, và secret hoặc số thẻ.
- **10 agent** với quyền giới hạn theo vai và **35 skill**, dùng luôn như slash command.
- **CI** kiểm tra plan đã duyệt, bản Claude khớp bản gốc, hook còn chặn đúng, và quét secret.

## Bắt đầu

| Bạn muốn | Đọc |
| --- | --- |
| Cài vào project | [INSTALL.md](INSTALL.md) |
| Dùng hằng ngày | [Hướng dẫn sử dụng](.github/introduce/02-huong-dan-su-dung.md), [Tra nhanh](.github/introduce/04-quick-reference.md) |
| Hiểu kiến trúc | [System overview](.github/docs/system-overview.md) |
| Xem luật cấm | [Blocked rules](.github/governance/blocked-rules.md) |
| Tìm tên mới của lệnh cũ | [Command catalog](.github/governance/prompt-catalog.md) |

## Sửa package

1. Sửa ở `.github/`. Không sửa tay `.claude/rules`, `.claude/agents`, `.claude/skills`.
2. Chạy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\sync-claude.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Strict
```

3. Đóng dấu plan bằng `approve-plan.ps1`, commit cả hai thư mục và cập nhật [changelog](.github/docs/project-changelog.md).

## Giới hạn

Hook và CI không thay người review. Chúng không chặn được file ghi qua lệnh shell và không biết luật nghiệp vụ đúng hay sai.
