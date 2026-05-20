# Hướng dẫn sử dụng

Tài liệu này dành cho developer dùng Project AI hằng ngày. Đọc xong bạn phải biết bốn việc: bật local hook, chạy auto-loop bằng `/chat-to-pr`, hỏi AI đúng cách, và biết lúc nào cần plan / verify / docs / notify.

> Entry chính: `/chat-to-pr`. Cloud-Agent path đang **deferred**.

## TL;DR

```powershell
# 1. Cài hook local (chạy một lần)
.github\scripts\setup.ps1

# 2. Kiểm tra package trước khi push
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn

# 3. (tuỳ chọn) cấu hình webhook notify — env-only, KHÔNG commit
$env:TEAMS_WEBHOOK_URL   = "<Power Automate Workflow webhook>"
$env:DISCORD_WEBHOOK_URL = "<discord channel webhook>"
```

Sau đó dùng AI theo nhịp **một lệnh duy nhất**:

```text
/chat-to-pr requirement="<paste requirement, hoặc path/to/req.md>" branch_slug=<short-kebab> risk_class=<low|medium|high|regulated>
```

Hoặc theo nhịp **manual** (khi muốn kiểm soát từng bước):

```mermaid
flowchart LR
    A["/scout<br/>tìm context"] --> B["/analyze-code<br/>hiểu flow"]
    B --> C["/banking-plan<br/>lập plan"]
    C --> D["duyệt plan"]
    D --> E["/implement<br/>sửa theo scope"]
    E --> F["/test<br/>verify"]
    F --> G["/line-review<br/>review"]
    G --> H["/docs-base-update<br/>cập nhật docs"]
    H --> I["/notify-teams hoặc /notify-discord<br/>(tuỳ chọn)"]
```

## Bước 1 — Cài local hook

Chạy một lần sau khi clone:

```powershell
.github\scripts\setup.ps1
```

Script sẽ:

```mermaid
flowchart TB
    A["Run setup.ps1"] --> B["Find repo root"]
    B --> C["Set core.hooksPath = .github/hooks"]
    C --> D["Check required package files"]
    D --> E["Count prompts, agents, skills"]
    E --> F["Print next steps"]
```

Nếu muốn local hook **chặn** push khi governance fail:

```powershell
.github\scripts\setup.ps1 -Strict
```

Giai đoạn hiện tại ưu tiên `Warn` mode; `-Strict` là tùy chọn cho repo đã ổn định.

## Bước 2 — Kiểm tra package

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\lint-skills.ps1
```

Governance check đi qua các trạm:

```mermaid
flowchart LR
    A["Required files"] --> B["Skill folders"]
    B --> C["YAML frontmatter"]
    C --> D["Secret scan<br/>(PAN/CVV/token/webhook URL)"]
    D --> E["Blocked-rules scan<br/>(BR-*)"]
    E --> F{"Có .NET app?"}
    F -- "Không" --> G["Skip build/test/audit"]
    F -- "Có" --> H["restore/build/format/test/audit"]
```

Kết quả "OK" mong đợi (cho phép tối đa **3–4 warning EX-\*** đã approved: EX-001 verify-mcp, EX-002 audit-export, EX-003 post-teams/post-discord).

## Bước 3 — Chạy auto-loop `/chat-to-pr`

Đây là entry chính. Một lệnh chạy toàn bộ luồng:

```mermaid
flowchart TB
    Req["1. Intake + sanitize<br/>strip prompt-injection"] --> Ana["2. Analyze<br/>system + business-logic"]
    Ana --> Plan["3. Plan<br/>banking-grade, ghi vào PR body"]
    Plan --> Impl["4. Implement<br/>worktree khi có"]
    Impl --> Rev["5. Review<br/>secure-code-review + banking lens"]
    Rev --> Test["6. Test<br/>dotnet + lint + governance"]
    Test --> Commit["7. Commit<br/>Conventional Commits"]
    Commit --> Push["8a. git push copilot/<slug>"]
    Push --> PR["8b. gh pr create"]
    PR --> Notify["9. Teams + Discord<br/>env-gated, silent-skip"]
    Notify --> Stop["10. STOP — chờ human review"]
```

Đặc điểm cần nhớ:

- **Single non-interactive pass** — không có gate `approve` giữa loop; plan được nhúng vào PR body để review bất đồng bộ lúc merge.
- **Không auto-merge**, không `--reviewer`, không label `auto-merge`. Người duyệt vẫn là con người.
- **Hooks vẫn fire bình thường**: `PreToolUse: validate-command + secret-scan`, `PostToolUse: post-tool-use-lint`.
- **Branch slug** không được là `main` / `master` / `release/*` / `prod*` — `BR-CLOUD-002` chặn.
- **STOP** khi gặp `BR-*` hit, secret-scan hit, hoặc finding HIGH/CRITICAL — báo lên, không tự fix.

## Bước 4 — Chọn prompt theo tình huống (manual mode)

```mermaid
flowchart TD
    Need["Bạn cần gì?"] --> A{"Hiểu repo?"}
    Need --> B{"Lập plan?"}
    Need --> C{"Sửa code?"}
    Need --> D{"Review?"}
    Need --> E{"Cập nhật docs?"}
    Need --> F{"Loop tự động?"}
    Need --> G{"Notify / Evidence?"}

    A --> A1["/scout"]
    A --> A2["/analyze-code"]
    A --> A3["/explain-code"]
    A --> A4["/ask"]
    B --> B1["/plan"]
    B --> B2["/banking-plan"]
    B --> B3["/architecture-research"]
    B --> B4["/deep-research"]
    C --> C1["/implement"]
    C --> C2["/fix"]
    C --> C3["/devloop"]
    C --> C4["/git"]
    D --> D1["/review"]
    D --> D2["/line-review"]
    D --> D3["/logic-check"]
    D --> D4["/autofix-review-comments"]
    E --> E1["/docs-update"]
    E --> E2["/docs-base-update"]
    F --> F1["/chat-to-pr (default)"]
    F --> F2["/auto-loop (deferred)"]
    F --> F4["/loop-health"]
    G --> G1["/notify-teams"]
    G --> G2["/notify-discord"]
    G --> G3["/pr-evidence"]
    G --> G4["/mcp-bootstrap"]
```

## Bước 5 — Chọn agent theo vai

| Tình huống                  | Agent nên dùng                    |
| --------------------------- | --------------------------------- |
| Chưa hiểu module            | `system-analyst`                  |
| Cần kế hoạch rõ scope/risk  | `planner`                         |
| Cần tìm file hoặc context   | `researcher`                      |
| Test fail hoặc cần verify   | `tester`                          |
| E2E browser test + evidence | `e2e-tester`                      |
| Bug khó trace               | `debugger`                        |
| Review chất lượng code      | `code-reviewer`                   |
| Review security/privacy     | `security-reviewer`               |
| Cập nhật docs               | `docs-manager`                    |
| Nghiên cứu kiến trúc        | `research-architect`              |
| Điều phối cloud-loop        | `cloud-orchestrator` _(deferred)_ |

## Prompt mẫu dùng ngay

### Chạy auto-loop end-to-end

```text
/chat-to-pr requirement="Thêm validation server-side cho endpoint Foo: kiểm tra amount > 0, currency ISO-4217, idempotency key bắt buộc." branch_slug=foo-validation risk_class=medium
```

### Phân tích flow

```text
/analyze-code Hãy đọc flow hiện tại, liệt kê entry point, service, repository, data contract, integration, side effect, test và blast radius.
```

### Lập plan banking-grade

```text
/banking-plan Tôi cần thay đổi rule xử lý nghiệp vụ. Hãy lập plan gồm scope, affected files, security/privacy risk, data impact, rollback, verification và docs impact. Không implement trước khi tôi duyệt.
```

### Review sau thay đổi

```text
/line-review Review từng dòng thay đổi. Ưu tiên correctness, security, privacy, logging, data integrity, exception handling, missing tests và docs impact.
```

### Cập nhật docs

```text
/docs-base-update Cập nhật project-docs-base, project-changelog và feature-delivery-log. Ghi rõ verification, rollback và residual risk.
```

### Gửi notify thủ công

```text
/notify-teams pr_url=https://github.com/o/r/pull/123 title="feat(foo): server-side validation" risk_class=medium summary="Thêm validation amount/currency/idempotency cho endpoint Foo."
```

## Luồng một task chuẩn (manual mode)

```mermaid
flowchart TB
    T["Task mới"] --> S["/scout hoặc /analyze-code"]
    S --> P["/banking-plan"]
    P --> A{"Developer duyệt?"}
    A -- "Chưa" --> P
    A -- "Rồi" --> I["/implement hoặc /fix"]
    I --> V["/test"]
    V --> R["/line-review"]
    R --> D["/docs-base-update"]
    D --> N{"Có webhook?"}
    N -- "Có" --> N1["/notify-teams · /notify-discord"]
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
- Webhook URL **chỉ** đọc từ env `TEAMS_WEBHOOK_URL` / `DISCORD_WEBHOOK_URL`; cả hai cùng bỏ trống cũng được — loop sẽ silent-skip notify.

## Troubleshooting

| Vấn đề                              | Cách xử lý                                                                                |
| ----------------------------------- | ----------------------------------------------------------------------------------------- |
| Hook không chạy                     | Chạy lại `.github\scripts\setup.ps1`, kiểm tra `git config core.hooksPath`                |
| PowerShell policy chặn script       | Dùng `powershell -NoProfile -ExecutionPolicy Bypass -File <path>`                         |
| Pre-push hook báo policy/secret hit | Đọc dòng được báo; sanitize hoặc đăng ký exception EX-\* có owner/reason/scope            |
| Governance báo thiếu file           | Kiểm tra required files trong `pre-push-governance-check.ps1`                             |
| `lint-skills.ps1` fail              | Skill thiếu frontmatter / body quá 5k token → xem `skills-index.md` để biết schema        |
| .NET check không chạy               | Repo không có `.sln`/`.csproj` — bỏ qua là đúng                                           |
| `/chat-to-pr` không gửi notify      | Env `TEAMS_WEBHOOK_URL` / `DISCORD_WEBHOOK_URL` chưa set — silent-skip, không phải lỗi    |
| MCP server không lên                | Chạy `pwsh -File .github\skills\mcp-integration-governance\scripts\verify-mcp.ps1`        |
| Webhook trả 4xx / 5xx               | Loop non-blocking; xem output table; nếu 429 là rate-limit Discord, đợi rồi gửi `/notify` |

## Khi nào cập nhật docs

Cập nhật `.github/docs/` (đặc biệt `project-changelog.md` và `feature-delivery-log.md`) khi thay đổi:

- Setup, hook, script, workflow.
- Prompt, agent, skill, instruction.
- Blocked rule, MCP registry, hoặc governance policy.
- Workflow / luồng delivery / verification / rollback.
- Nội dung onboarding trong `.github/introduce/`.
- Cấu hình notify (webhook, redactor, host-allowlist).

## Tài liệu liên quan

- [chat-to-pr.prompt.md](../prompts/chat-to-pr.prompt.md) — entry point chính
- [how-to-trigger-auto-loop.md](../copilot/how-to-trigger-auto-loop.md) — 3 path trigger (A/B/C)
- [blocked-rules.md](../copilot/blocked-rules.md) — rule cấm trung tâm
- [agent-runtime-policy.md](../copilot/agent-runtime-policy.md) — runtime policy cho subagent
- [mcp-server-registry.md](../copilot/mcp-server-registry.md) — danh sách MCP được duyệt
- [project-changelog.md](../docs/project-changelog.md) — release notes (semver).
- [04-quick-reference.md](04-quick-reference.md) — cheat sheet
