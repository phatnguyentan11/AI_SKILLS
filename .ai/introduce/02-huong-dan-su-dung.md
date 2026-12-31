# Hướng dẫn sử dụng

Tài liệu này dành cho developer dùng Project AI hằng ngày. Đọc xong bạn phải biết ba việc: chạy trọn delivery flow bằng chat bình thường, hỏi AI đúng cách, và biết lúc nào cần plan / verify / docs / notify.

> Workflow mặc định: mô tả việc cần làm trong chat, AI tự chọn agent theo [delivery-flow](../skills/delivery-flow/SKILL.md). Muốn chắc chắn đúng flow thì gõ `/delivery-flow <yêu cầu>`.

> Dùng được với **GitHub Copilot** và **Claude Code**: cùng tên agent, cùng tên lệnh, cùng bộ luật. Lệnh cũ như `/plan`, `/review` đã đổi tên, xem [prompt-catalog.md](../governance/prompt-catalog.md).

## TL;DR

```powershell
# 1. Kiểm tra package
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Warn

# 2. (tuỳ chọn) cấu hình webhook notify — env-only, KHÔNG commit
$env:TEAMS_WEBHOOK_URL   = "<Power Automate Workflow webhook>"
$env:DISCORD_WEBHOOK_URL = "<discord channel webhook>"
```

Sau đó chat bình thường:

```text
# 1. Nêu việc cần làm
Làm CR này theo BRS docs/tasks/abc/BRS/abc.xlsx

# 2. Trả lời câu hỏi cho tới khi không còn chỗ chưa rõ
# 3. Đọc kết quả điều tra và hướng xử lý, đồng ý thì gõ đúng một từ
APPROVED

# 4. Đọc plan, đồng ý thì gõ lần nữa. Từ đây AI mới tạo thư mục task và bắt đầu làm
APPROVED
```

> `APPROVED` phải là tin nhắn cuối. Mọi tin nhắn sau đó đều khoá sửa file lại. Tiếp tục một task ở phiên mới: nhắn "làm tiếp `task/<tóm tắt>`", xem AI báo đã làm tới đâu, rồi gõ `APPROVED`.

Hoặc theo nhịp **manual** (khi muốn kiểm soát từng bước):

```mermaid
flowchart LR
  A["/system-analysis<br/>điều tra hiện trạng"] --> B["bạn duyệt<br/>hướng xử lý"]
  B --> C["/planning-governance<br/>lập plan"]
  C --> D["bạn duyệt plan"]
  D --> E["implement<br/>sửa theo scope"]
  E --> F["/testing-verification<br/>verify"]
  F --> G["/secure-code-review<br/>review"]
  G --> H["/docs-base-maintenance<br/>cập nhật docs"]
  H --> I["/teams-notify hoặc /discord-notify<br/>(tuỳ chọn)"]
```

## Bước 1 — Kiểm tra package

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Warn
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\lint-skills.ps1
```

Governance check đi qua các trạm:

```mermaid
flowchart LR
    A["Required files"] --> B["Skill folders"]
    B --> C["YAML frontmatter"]
    C --> D["Secret scan<br/>(token, private key, mật khẩu)"]
    D --> E["Blocked-rules scan<br/>(BR-*)"]
    E --> F{"Có .NET app?"}
    F -- "Không" --> G["Skip build/test/audit"]
    F -- "Có" --> H["restore/build/format/test/audit"]
```

Bước này **không** quét số thẻ hay CVV trong file. Số thẻ chỉ bị hook `secret-rule` chặn lúc AI ghi; phần còn lại người review phải xem.

Kết quả "OK" mong đợi (cho phép warning **EX-003** đã approved: post-teams/post-discord).

## Bước 2 — Chạy delivery flow

Đây là entry chính:

```mermaid
flowchart TB
    Req["Đọc yêu cầu, BRS"] --> Ana["Điều tra hiện trạng<br/>system-analyst hoặc debugger"]
    Ana --> Ask{"Còn chỗ chưa rõ?"}
    Ask -- "có: hỏi bạn" --> Ana
    Ask -- "không" --> Inv["Trình kết quả điều tra<br/>và hướng xử lý"]
    Inv --> G1["DỪNG: APPROVED lần 1"]
    G1 --> Plan["Trình plan trong chat<br/>planner"]
    Plan --> G2["DỪNG: APPROVED lần 2"]
    G2 --> Save["Tạo task/tóm-tắt/<br/>lưu tài liệu, yêu cầu, plan"]
    Save --> Impl["Code từng phase"]
    Impl --> Test["Unit, integration, E2E<br/>tester"]
    Test -- "fail" --> Fix["Tìm nguyên nhân, sửa<br/>debugger"]
    Fix --> Test
    Test -- "đạt" --> Rev["Review<br/>code-reviewer + security-reviewer"]
    Rev -- "lỗi code: sửa" --> Test
    Rev -- "lỗi bảo mật HIGH/CRITICAL" --> Halt["DỪNG: bạn quyết định"]
    Rev -- "ổn" --> Report["Docs, báo cáo, report.md<br/>kết thúc"]
```

- **Trước lần duyệt 2** chưa có file nào được ghi. Phiên bị ngắt lúc này thì chỉ còn lịch sử chat.
- **Áp dụng cho mọi việc có sửa code**, gồm sửa bug và viết test. Hỏi đáp, phân tích, review chỉ trả lời trong chat, không cần duyệt.
- **Lần duyệt 1 đã mở khoá sửa file ở hook.** Việc chưa sửa gì tới lần 2 là luật cho AI; thấy AI sửa sớm thì dừng nó lại.

### Thư mục task

| File trong `task/<tóm tắt>/` | Nội dung |
| --- | --- |
| `input/` | Bản sao tài liệu bạn gửi |
| `requirement.md` | Yêu cầu đã chốt, câu hỏi và trả lời |
| `investigation.md` | Hiện trạng, bằng chứng, hướng xử lý |
| `plan.md` | Plan đã duyệt |
| `progress.md` | Nhật ký từng bước: ai làm, kết quả, bằng chứng |
| `report.md` | Kết quả cuối |

Thư mục nằm trong `.gitignore`: chỉ có trên máy bạn, không backup, không có ở worktree khác. Package không xoá nó. `input/` có thể chứa dữ liệu khách hàng, đừng gửi đi nơi khác.

> **Chỉ sửa tài liệu:** không cần plan đầy đủ, nhưng hook vẫn chờ `APPROVED` trước khi AI sửa file.

## Bước 3 — Chọn lệnh theo tình huống (manual mode)

```mermaid
flowchart TD
    Need["Bạn cần gì?"] --> A{"Hiểu repo?"}
    Need --> B{"Lập plan?"}
    Need --> C{"Sửa code?"}
    Need --> D{"Review?"}
    Need --> E{"Cập nhật docs?"}
    Need --> F{"Chạy trọn flow?"}
    Need --> G{"Notify / Evidence?"}

  A --> A1["/system-analysis<br/>tìm file, giải thích code, hỏi đáp"]
  B --> B1["/planning-governance"]
  B --> B2["/deep-research-governance"]
  C --> C1["/implement"]
  C --> C2["/root-cause-debugging"]
  D --> D1["/secure-code-review"]
  D --> D2["/business-logic-analysis"]
  E --> E1["/docs-base-maintenance"]
  F --> F1["Chat bình thường<br/>hoặc /delivery-flow"]
  G --> G1["/teams-notify"]
  G --> G2["/discord-notify"]
```

## Bước 4 — Chọn agent theo vai

| Tình huống                   | Agent nên dùng           |
| ---------------------------- | ------------------------ |
| Chưa hiểu module, cần tìm file | `system-analyst`         |
| Cần kế hoạch rõ scope/risk   | `planner`                |
| Test fail hoặc cần verify    | `tester`                 |
| Bug khó trace                | `debugger`               |
| Review chất lượng code       | `code-reviewer`          |
| Review security/privacy      | `security-reviewer`      |
| Nghiên cứu kiến trúc         | `research-architect`     |
| Điều phối toàn luồng         | Phiên chat chính, theo `/delivery-flow` |

## Prompt mẫu dùng ngay

### Chạy delivery flow

```text
Thêm validation server-side cho endpoint Foo: kiểm tra amount > 0, currency ISO-4217, idempotency key bắt buộc.

# Trả lời câu hỏi, đọc kết quả điều tra và hướng xử lý, rồi:
APPROVED

# Đọc plan, rồi:
APPROVED
```

### Phân tích flow

```text
/system-analysis Hãy đọc flow hiện tại, liệt kê entry point, service, repository, data contract, integration, side effect, test và blast radius.
```

### Lập plan banking-grade

```text
/planning-governance Tôi cần thay đổi rule xử lý nghiệp vụ. Hãy lập plan gồm scope, affected files, security/privacy risk, data impact, rollback, verification và docs impact. Không implement trước khi tôi duyệt.
```

### Review sau thay đổi

```text
/secure-code-review Review từng dòng thay đổi. Ưu tiên correctness, security, privacy, logging, data integrity, exception handling, missing tests và docs impact.
```

### Cập nhật docs

```text
/docs-base-maintenance Cập nhật project-docs-base, project-changelog và feature-delivery-log. Ghi rõ verification, rollback và residual risk.
```

### Gửi notify thủ công

```text
/teams-notify pr_url=https://github.com/o/r/pull/123 title="feat(foo): server-side validation" risk_class=medium summary="Thêm validation amount/currency/idempotency cho endpoint Foo."
```

## Luồng một task chuẩn (manual mode)

```mermaid
flowchart TB
    T["Task mới"] --> S["/system-analysis"]
    S --> P["/planning-governance"]
    P --> A{"Developer duyệt?"}
    A -- "Chưa" --> P
    A -- "Rồi" --> I["/implement hoặc /root-cause-debugging"]
    I --> V["/testing-verification"]
    V --> R["/secure-code-review"]
    R --> D["/docs-base-maintenance"]
    D --> N{"Có webhook?"}
    N -- "Có" --> N1["/teams-notify · /discord-notify"]
    N -- "Không" --> Done
    N1 --> Done["Summary: changes + evidence + residual risk"]
```

## Rule an toàn

```mermaid
flowchart LR
    X["KHÔNG đưa vào prompt / docs / test / log / commit / screenshot"] --> A["Secrets · Tokens · API keys"]
    X --> B["Webhook URL (Teams/Discord)"]
    X --> C["PII"]
    X --> D["PAN / CVV / PIN / OTP"]
    X --> E["Account / Card / Customer ID"]
    X --> F["Production data"]
    X --> G["Internal bank identifier"]
```

Ngoài ra:

- Không tạo helper, serializer, DI/config pattern, logging wrapper, HTTP client hoặc dependency mới trước khi tìm component sẵn có (`agent-catalog`, `skills-index`, `prompt-catalog`).
- Không trả stack trace, connection string, SQL text hoặc downstream raw payload cho client.
- Không claim done nếu chưa có verification, hoặc chưa nói rõ check nào chưa chạy.
- Không bật MCP server ngoài `mcp-server-registry.md`; không dùng `--allow-unrestricted-file-access`, không `bypassPermissions`.
- Không `git push --force`, không `--no-verify`, không auto-merge PR.
- Webhook URL **chỉ** đọc từ env `TEAMS_WEBHOOK_URL` / `DISCORD_WEBHOOK_URL`; cả hai cùng bỏ trống cũng được — notify sẽ silent-skip.

## Troubleshooting

| Vấn đề                              | Cách xử lý                                                                                |
| ----------------------------------- | ----------------------------------------------------------------------------------------- |
| PowerShell policy chặn script       | Dùng `powershell -NoProfile -ExecutionPolicy Bypass -File <path>`                         |
| Governance báo policy/secret hit    | Đọc dòng được báo; sanitize hoặc đăng ký exception EX-\* có owner/reason/scope            |
| Governance báo thiếu file           | Kiểm tra required files trong `pre-push-governance-check.ps1`                             |
| `lint-skills.ps1` fail | Skill thiếu frontmatter, sai tên thư mục, body quá 5k token, hoặc agent thiếu `tools` → đọc dòng báo lỗi |
| `sync-ai.ps1 -Check` fail | `.github/` hoặc `.claude/` lệch bản gốc `.ai/`. Chạy `powershell -File .ai\scripts\sync-ai.ps1` rồi commit tất cả |
| Lệnh hoặc agent hiện hai lần trong Copilot | Copilot có thể đọc cả `.claude/`. Hai bản giống nhau, chọn bản nào cũng được |
| .NET check không chạy               | Repo không có `.sln`/`.csproj` — bỏ qua là đúng                                           |
| Notify không gửi                    | Env `TEAMS_WEBHOOK_URL` / `DISCORD_WEBHOOK_URL` chưa set — silent-skip, không phải lỗi    |
| MCP server không có | Package để trống cấu hình MCP. Tự bật trong client, hoặc đăng ký ở `mcp-server-registry.md` rồi thêm vào `.mcp.json` |
| Hook báo `[approved-rule]` | Chưa có `APPROVED`, hoặc đã gửi tin nhắn khác sau đó. Xem plan rồi gõ đúng `APPROVED`. Chỉ bạn được gõ; AI không gửi hoặc hẹn giờ được |
| Hook báo `[governance-rule]` | Lệnh nguy hiểm. Dùng cách an toàn hơn, hoặc tự chạy trong terminal |
| Hook báo `[secret-rule]` | Thay secret/số thẻ bằng biến môi trường hoặc dữ liệu giả. AI không đọc được `.env` và private key: đưa tên biến trong `.env.example` |
| Claude Code không nhận tin nhắn | Hook hỏng nên chặn luôn. Xem mục Hook trong `INSTALL.md` |
| AI hỏi lại nhiều vòng | Đúng quy định: chưa rõ thì hỏi tới khi bạn xác nhận. Phần nghiệp vụ AI chỉ nêu chỗ thiếu, bạn lấy câu trả lời từ bên nghiệp vụ |
| Case test ghi `NOT RUN` | Chưa chạy thật nên chưa có kết luận. Xem lý do và lệnh kèm theo |
| Webhook trả 4xx / 5xx               | Notify non-blocking; xem output table; nếu 429 là rate-limit Discord, đợi rồi gửi lại `/teams-notify` hoặc `/discord-notify` |

## Khi nào cập nhật docs

Cập nhật `.ai/docs/` (đặc biệt `project-changelog.md` và `feature-delivery-log.md`) khi thay đổi:

- Setup, script, workflow.
- Agent, skill, instruction (chạy `sync-ai.ps1` sau khi sửa).
- Blocked rule, MCP registry, hoặc governance policy.
- Workflow / luồng delivery / verification / rollback.
- Nội dung onboarding trong `.ai/introduce/`.
- Cấu hình notify (webhook, redactor, host-allowlist).

## Tài liệu liên quan

- [blocked-rules.md](../governance/blocked-rules.md) — rule cấm trung tâm
- [agent-runtime-policy.md](../governance/agent-runtime-policy.md) — runtime policy cho subagent
- [mcp-server-registry.md](../governance/mcp-server-registry.md) — danh sách MCP được duyệt
- [project-changelog.md](../docs/project-changelog.md) — release notes (semver).
- [04-quick-reference.md](04-quick-reference.md) — cheat sheet
