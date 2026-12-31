# Cài đặt: nhờ AI làm

Package không có script cài. Mở repo này bằng Claude Code hoặc GitHub Copilot (agent mode), copy một prompt bên dưới, thay phần trong `<...>` rồi gửi.

Cần có: Windows PowerShell 5.1, hoặc PowerShell 7 (`pwsh`) trên macOS/Linux.

## 1. Cài vào một project

```text
Đọc INSTALL.md và cài package này vào project <đường dẫn project>.
1. So sánh trước, liệt kê file sẽ thêm / ghi đè / giữ nguyên. Chờ tôi gõ APPROVED.
2. Chép .github/ (trừ plans/ và docs/), AGENTS.md, .copilot-settings.json, .mcp.json, .vscode/mcp.json.
   File đã có ở project mà khác nội dung: sao lưu thành <tên>.bak-<yyyyMMdd>, không gộp hay xoá khi chưa hỏi tôi.
   Không ghi đè CODEOWNERS, workflow và cấu hình MCP riêng của project.
3. Tạo .github/plans/ và .github/docs/ nếu chưa có. Không đụng plan, changelog, log đang có.
   Bản cũ có .github/copilot/: đã đổi tên thành .github/governance/. Báo file nào trong đó tôi đã sửa,
   chép folder mới, sửa các đường dẫn cũ, rồi hỏi tôi trước khi xoá folder cũ.
4. Nếu dùng Claude Code: gộp mục "Hook cho Claude Code" vào .claude/settings.json, giữ nguyên cấu hình cũ.
5. Chạy phần "Kiểm tra" và báo kết quả. Không commit, không push.
```

## 2. Cài global cho VS Code

Chỉ gồm agents, prompts, instructions và skills. Hook và `AGENTS.md` cần cài theo từng project.

```text
Đọc INSTALL.md và cài global cho VS Code.
1. So sánh .github/{agents,prompts,instructions,skills} với thư mục User của VS Code
   (Windows: %APPDATA%\Code\User). Liệt kê file thêm / ghi đè / dư. Chờ tôi gõ APPROVED.
2. Sao lưu các file sẽ ghi đè vào một thư mục <User>\ai-governance-backup-<yyyyMMdd>, rồi chép.
3. File dư do bản cũ để lại: liệt kê và hỏi trước khi xoá. Không đụng file không thuộc package.
4. Báo số file đã chép và nhắc tôi khởi động lại VS Code.
```

## 3. Gỡ

```text
Đọc INSTALL.md và gỡ package khỏi <đường dẫn project | VS Code global>.
Chỉ xoá file có trong package này và chưa bị sửa. File đã sửa: liệt kê để tôi quyết định.
Giữ .github/plans/ và .github/docs/. Bỏ 3 hook khỏi .claude/settings.json. Chờ tôi gõ APPROVED trước khi xoá.
```

## Hook

| Hook | Chặn |
| --- | --- |
| `approved-rule` | Sửa file khi tin nhắn gần nhất của bạn không phải đúng `APPROVED`. Gửi tin nhắn khác là khoá lại |
| `governance-rule` | Lệnh nguy hiểm: `rm -rf`, force push, `--no-verify`, `git reset --hard`, `DROP TABLE`... |
| `secret-rule` | Private key, token, mật khẩu ghi thẳng, số thẻ |

- **GitHub Copilot:** tự đọc `.github/hooks/governance-hooks.json`.
- **Claude Code:** cần thêm phần dưới đây.
- **Tắt một hook:** xoá mục của nó trong file cấu hình tương ứng.

### Hook cho Claude Code

Gộp vào `.claude/settings.json` của project. Trên macOS/Linux, đổi `powershell` thành `pwsh` và bỏ `"-ExecutionPolicy", "Bypass"`.

```json
{
  "hooks": {
    "UserPromptSubmit": [
      {
        "hooks": [
          { "type": "command", "command": "powershell", "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "${CLAUDE_PROJECT_DIR}/.github/hooks/approved-rule.ps1"], "timeout": 30 }
        ]
      }
    ],
    "PreToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit|NotebookEdit",
        "hooks": [
          { "type": "command", "command": "powershell", "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "${CLAUDE_PROJECT_DIR}/.github/hooks/approved-rule.ps1"], "timeout": 30 }
        ]
      },
      {
        "matcher": "Bash|PowerShell",
        "hooks": [
          { "type": "command", "command": "powershell", "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "${CLAUDE_PROJECT_DIR}/.github/hooks/governance-rule.ps1"], "timeout": 30 }
        ]
      },
      {
        "matcher": "Bash|PowerShell|Edit|Write|MultiEdit|NotebookEdit",
        "hooks": [
          { "type": "command", "command": "powershell", "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "${CLAUDE_PROJECT_DIR}/.github/hooks/secret-rule.ps1"], "timeout": 30 }
        ]
      }
    ]
  }
}
```

## MCP

`.mcp.json` và `.vscode/mcp.json` để trống. AI dùng công cụ có sẵn và các MCP bạn đã tự bật. Muốn thêm server cho project, đăng ký trước ở `.github/governance/mcp-server-registry.md`.

## Kiểm tra

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\tests\governance-selftest.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn
```

Thử hook thật: mở phiên mới, nhờ AI sửa một file mà chưa gõ `APPROVED`. Nó phải bị chặn với dòng `[approved-rule]`.
