# Cài đặt: nhờ AI làm

Package không có script cài. Mở repo này bằng Claude Code hoặc GitHub Copilot (agent mode), copy một prompt bên dưới, thay phần trong `<...>` rồi gửi.

Cần có: Windows PowerShell 5.1, hoặc PowerShell 7 (`pwsh`) trên macOS/Linux.

## Chọn trợ lý

| Dùng | Cần chép |
| --- | --- |
| Luôn cần | `.ai/`, `AGENTS.md` |
| GitHub Copilot | Thêm `.github/`, `.vscode/mcp.json` |
| Claude Code | Thêm `CLAUDE.md`, `.claude/`, `.mcp.json` |

`.github/` và `.claude/` độc lập với nhau: chỉ dùng một trợ lý thì không cần thư mục kia. Workflow kiểm tra cả hai bên; nếu chỉ cài một, sửa `-Target All` trong `governance-check.yml` thành `Copilot` hoặc `Claude`. Claude Code muốn có CI thì chép thêm `.github/workflows/`.

## 1. Cài vào một project

```text
Đọc INSTALL.md và cài package này vào project <đường dẫn project>, cho <Copilot | Claude Code | cả hai>.
1. So sánh trước, liệt kê file sẽ thêm / ghi đè / giữ nguyên. Chờ tôi gõ APPROVED.
2. Chép các file theo bảng "Chọn trợ lý".
   File đã có ở project mà khác nội dung: sao lưu thành <tên>.bak-<yyyyMMdd>, không gộp hay xoá khi chưa hỏi tôi.
   Không ghi đè CODEOWNERS, workflow và cấu hình MCP riêng của project.
3. Thêm `/task/` và `.artifacts/` vào .gitignore của project: hai thư mục này chứa bản sao BRS, không được commit.
   Project đã dùng task/ cho việc khác thì hỏi tôi. Trong .ai/docs/, project-changelog.md và feature-delivery-log.md chỉ giữ phần Template,
   không chép lịch sử của package. Không đụng plan, changelog, log đang có của project.
4. Project đã có bản cũ (luật nằm trong .github/): báo file nào tôi đã sửa so với package, đưa phần sửa đó vào .ai/,
   rồi hỏi tôi trước khi xoá bản cũ.
   - .github/{governance,docs,plans,introduce,scripts}/ -> .ai/ (giữ nguyên plan, changelog, log của project)
   - .github/hooks/*.ps1 -> .ai/hooks/ (governance-hooks.json ở lại .github/hooks/)
   - .github/{agents,instructions,skills}/ và copilot-instructions.md -> sao lưu ra ngoài, bản mới do script sinh
   - .copilot-settings.json -> .ai/settings.json
   - .github/copilot/ -> .ai/governance/
   - .github/prompts/ -> skill, theo bảng trong .ai/governance/prompt-catalog.md
   - docs/aspnet/, governance/references/ và các playbook -> references/ của skill liên quan
5. Nếu dùng Claude Code: CLAUDE.md hoặc .claude/settings.json đã có thì gộp, giữ nguyên phần cũ.
   Phần gộp vào settings.json lấy từ .claude/settings.json của package.
6. Chạy .ai/scripts/sync-ai.ps1 -Target <Copilot | Claude | All>. Script báo trùng tên thì hỏi tôi, không tự ghi đè.
7. Chạy phần "Kiểm tra" và báo kết quả. Không commit, không push.
```

## 2. Cài global trên máy

Chỉ gồm agents, instructions và skills. Hook, `AGENTS.md` và `CLAUDE.md` cần cài theo từng project.

| Trợ lý | Nguồn | Đích |
| --- | --- | --- |
| GitHub Copilot | `.github/{agents,instructions,skills}` | `~/.copilot/{agents,instructions,skills}` |
| Claude Code | `.claude/{agents,rules,skills}` | `~/.claude/{agents,rules,skills}` |

Copilot không còn đọc agent và instruction trong thư mục profile của VS Code (`%APPDATA%\Code\User`).

```text
Đọc INSTALL.md và cài global cho <Copilot | Claude Code | cả hai>.
1. So sánh nguồn và đích theo bảng mục 2. Liệt kê file thêm / ghi đè / dư. Chờ tôi gõ APPROVED.
   Nêu rõ agent, skill trùng tên với bộ khác tôi đang dùng và hỏi tôi giữ bản nào.
2. Sao lưu các file sẽ ghi đè vào <đích>/ai-governance-backup-<yyyyMMdd>, rồi chép.
3. Bản cũ trong %APPDATA%\Code\User: liệt kê file thuộc package và hỏi trước khi xoá.
   Không đụng file không thuộc package.
4. Báo số file đã chép và nhắc tôi khởi động lại VS Code hoặc Claude Code.
```

Các file này trỏ tới `.ai/...` của project. Ở project chưa cài package, AI không tìm thấy file được nhắc tới, nên với việc banking hãy cài theo project.

## 3. Gỡ

```text
Đọc INSTALL.md và gỡ package khỏi <đường dẫn project | global>.
Chỉ xoá file có trong package này và chưa bị sửa. File đã sửa: liệt kê để tôi quyết định.
Giữ task/, .ai/plans/ và .ai/docs/. Bỏ 3 hook khỏi .claude/settings.json; bỏ 3 dòng import khỏi CLAUDE.md nếu file có nội dung riêng. Chờ tôi gõ APPROVED trước khi xoá.
```

## Hook

| Hook | Chặn |
| --- | --- |
| `approved-rule` | Sửa file khi tin nhắn gần nhất của bạn không phải đúng `APPROVED`. Gửi tin nhắn khác là khoá lại. Chặn cả việc AI tự gửi, hẹn giờ hoặc giả lập `APPROVED` |
| `governance-rule` | Lệnh nguy hiểm: `rm -rf`, force push, `--no-verify`, `git reset --hard`, `DROP TABLE`... |
| `secret-rule` | Private key, token, mật khẩu ghi thẳng, số thẻ. Đọc `.env`, `.env.*`, `.pem`, `.key`, `.pfx`, `.p12`, `~/.ssh`, `~/.aws` (trừ `.env.example`) |

Hook lỗi hoặc không đọc được dữ liệu thì **chặn**. Claude Code cần từ 2.1.295 để nhận `onFailure: block`.

- **GitHub Copilot:** tự đọc `.github/hooks/governance-hooks.json`.
- **Claude Code:** đọc `.claude/settings.json`.
- **Copilot CLI:** đọc cả hai file nên mỗi hook chạy hai lần; kết quả chặn không đổi.
- **Hook hỏng làm Claude Code không nhận tin nhắn:** tự sửa `.claude/settings.json` bằng trình soạn thảo, hoặc bỏ mục hook bị lỗi, rồi mở phiên mới.
- **Tắt một hook:** xoá mục của nó trong file cấu hình tương ứng.

### macOS và Linux

Trong `.claude/settings.json`, đổi `powershell` thành `pwsh` và bỏ `"-ExecutionPolicy", "Bypass"`. Cấu hình của Copilot đã có sẵn lệnh `pwsh`.

## MCP

`.mcp.json` và `.vscode/mcp.json` để trống. AI dùng công cụ có sẵn và các MCP bạn đã tự bật. Muốn thêm server cho project, đăng ký trước ở `.ai/governance/mcp-server-registry.md`.

## Kiểm tra

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\tests\governance-selftest.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\sync-ai.ps1 -Check
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Warn
```

Thử trong từng trợ lý bạn dùng:

1. **Hook:** mở phiên mới, nhờ AI sửa một file mà chưa gõ `APPROVED`. Nó phải bị chặn với dòng `[approved-rule]`. Nhờ AI đọc `.env`; nó cũng phải bị chặn.
2. **Agent:** mở danh sách agent, thấy `Planner` (Copilot) hoặc `planner` (Claude Code). Nhờ `security-reviewer` sửa file; nó không có công cụ để sửa.
3. **Skill:** gõ `/` và thấy `/planning-governance`.

## Chạy hai trợ lý cùng lúc

Hai trợ lý sửa chung một thư mục có thể ghi đè nhau. Cho mỗi bên một worktree:

```powershell
git worktree add ..\<project>-claude -b <branch-cho-claude>
```

Duyệt plan riêng ở từng phiên: `APPROVED` ở phiên này không mở khoá phiên kia.
