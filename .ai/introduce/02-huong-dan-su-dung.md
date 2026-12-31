# Hướng dẫn sử dụng

Tài liệu này dành cho developer dùng Project AI hằng ngày. Đọc xong bạn phải biết ba việc: chạy delivery flow bằng **Planner agent + `/implement`**, hỏi AI đúng cách, và biết lúc nào cần plan / verify / docs / notify.

> Workflow mặc định: **Planner agent** → `/implement`.

> Dùng được với **GitHub Copilot** và **Claude Code**: cùng tên agent, cùng tên lệnh, cùng bộ luật. Lệnh cũ như `/plan`, `/review` đã đổi tên, xem [prompt-catalog.md](../governance/prompt-catalog.md).

## TL;DR

```powershell
# 1. Kiểm tra package
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Warn

# 2. (tuỳ chọn) cấu hình webhook notify — env-only, KHÔNG commit
$env:TEAMS_WEBHOOK_URL   = "<Power Automate Workflow webhook>"
$env:DISCORD_WEBHOOK_URL = "<discord channel webhook>"
```

Sau đó dùng AI theo nhịp **Planner → /implement** (có plan file lưu lại):

```text
# Bước 1: Planner agent
"Create a plan for: <requirement>" risk_class=<low|medium|high|regulated>

# Sau khi duyệt plan:
/implement plan_file=.ai/plans/<timestamp>-<slug>/
```

Hoặc theo nhịp **manual** (khi muốn kiểm soát từng bước):

```mermaid
flowchart LR
  A["/system-analysis<br/>tìm context, hiểu flow"] --> C["/planning-governance<br/>lập plan"]
  C --> D["duyệt plan"]
  D --> E["/implement<br/>sửa theo scope"]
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

## Bước 2 — Chạy delivery flow (Planner → /implement)

Đây là entry chính:

```mermaid
flowchart TB
    Req["1. Intake + sanitize<br/>strip prompt-injection"] --> Ana["2. Analyze<br/>system + business-logic"]
    Ana --> Plan["3. Plan<br/>.ai/plans/&lt;ts&gt;-&lt;slug&gt;/"]
    Plan --> Gate["4. Chờ APPROVED"]
    Gate --> Impl["5. Implement"]
    Impl --> Rev["6. Review<br/>secure-code-review + banking lens"]
    Rev --> Test["7. Test<br/>dotnet + lint + governance"]
    Test --> Docs["8. Docs update"]
    Docs --> Report["9. Báo cáo: changes + evidence + residual risk"]
    Report --> Stamp["10. Đóng dấu plan<br/>approve-plan.ps1, rồi commit và mở PR"]
```

Ba bước:

- **Bước 1 (Planner)**: Tạo plan file → user review → gõ `APPROVED` (đúng một từ; gửi tin nhắn khác sau đó sẽ khoá sửa file lại)
- **Bước 2 (`/implement`)**: Implement → review → test → docs → báo cáo
- **Bước 3 (đóng dấu, trước khi mở PR)**: đọc lại plan, chạy lệnh dưới rồi commit file plan cùng code. Gõ `APPROVED` trong chat chưa đóng dấu; thiếu bước này CI chặn PR (`BR-GATE-001`). Sửa `00-overview.md` sau đó thì phải đóng dấu lại.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\approve-plan.ps1 -PlanSlug <timestamp>-<slug>
```

> **Chỉ sửa tài liệu:** không cần plan đầy đủ hay đóng dấu, nhưng hook vẫn chờ `APPROVED` trước khi AI sửa file.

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
  F --> F1["Planner → /implement"]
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
| Điều phối toàn luồng         | Planner → `/implement`   |

## Prompt mẫu dùng ngay

### Chạy delivery flow

```text
# Bước 1: Planner agent
Create a plan for: Thêm validation server-side cho endpoint Foo: kiểm tra amount > 0, currency ISO-4217, idempotency key bắt buộc.
risk_class=medium

# Bước 2: Sau khi duyệt
/implement plan_file=.ai/plans/<timestamp>-foo-validation/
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
| CI báo `BR-GATE-001` | Plan chưa được đóng dấu, không nằm trong PR, hoặc đã sửa sau khi duyệt. Chạy `approve-plan.ps1` rồi commit |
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
