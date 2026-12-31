# System Overview — AI_SKILLS cho GitHub Copilot và Claude Code

> **Phiên bản:** 2026-12-31. Gộp từ `introduce/01-system-overview.md` và `governance/copilot-architecture.md`.

---

## 1. Hệ thống là gì? (What is this system?)

**AI_SKILLS** là một **AI development operating layer** có bản gốc trong thư mục `.ai/`, dùng chung cho hai trợ lý. Nó không phải chatbot, không phải model gateway, không phải backend service.

Nó là **bộ luật, quy trình, agent, skill và governance script** giúp GitHub Copilot / Claude Code làm việc như một đồng đội kỹ thuật có kỷ luật trong môi trường regulated (banking-grade).

> **Mục tiêu cuối:** nhận requirement → analyze → plan → implement → review → test → docs → báo cáo kết quả.

### Kiến trúc tầng (8 lớp)

```
Layer 1 — Always-on instructions
         blocked-rules.md + core-instructions.md + AGENTS.md
             ↓
Layer 2 — Conditional instructions
         aspnet / banking / package-knowledge-base
             ↓
Layer 3 — Knowledge base
         .ai/governance/*.md + MCP registry
             ↓
Layer 4 — Agents (7 active)
         planner, system-analyst, code-reviewer, security-reviewer, ...
             ↓
Layer 5 — Skills (36 active, cũng là slash command)
         banking-grade-engineering, secure-code-review, testing-verification, ...
             ↓
Layer 6 — Bản cho từng trợ lý
         .github/ (Copilot) và .claude/ (Claude Code) sinh bởi sync-ai.ps1
             ↓
Layer 7 — Hooks + Scripts + Workflows
         approved-rule, governance-rule, secret-rule; governance-check (CI), lint-skills, sync-ai
             ↓
Layer 8 — Notify channels
         Teams + Discord webhooks (env-gated, silent-skip, PII-redacted)
```

### Package map

```
AGENTS.md                         ← luật chung cho mọi trợ lý
CLAUDE.md                         ← cửa vào của Claude Code, nạp luật từ .ai/
.ai/                              ← DÙNG CHUNG, chỉ sửa ở đây
├── core-instructions.md          ← always-on system prompt
├── instructions/                 ← 3 conditional instruction files
│   ├── aspnet-core.instructions.md
│   ├── banking-grade-engineering.instructions.md   ← áp dụng cho mọi file
│   └── copilot-package-knowledge-base.instructions.md
├── governance/                   ← blocked-rules (HIGHEST PRIORITY), policy, catalog, MCP registry
│   └── templates/                ← mẫu agent
├── agents/                       ← 7 agent, quyền khai báo ở YAML
├── skills/                       ← 36 skill, tài liệu sâu nằm ở references/
├── hooks/                        ← approved-rule, governance-rule, secret-rule
├── scripts/                      ← governance, lint, sync-ai và test
├── settings.json                 ← ngưỡng số: token, maxTurns
├── docs/                         ← technical records (this file)
└── introduce/                    ← developer onboarding (Vietnamese)
.github/                          ← CHỈ COPILOT VÀ GITHUB
├── copilot-instructions.md, instructions/, agents/, skills/   ← sinh tự động
├── hooks/governance-hooks.json   ← viết tay, gọi 3 hook ở .ai/hooks/
├── pull_request_template.md
└── workflows/                    ← 2 GitHub Actions
.claude/                          ← CHỈ CLAUDE CODE
├── rules/ agents/ skills/        ← sinh tự động
└── settings.json                 ← viết tay, gọi 3 hook ở .ai/hooks/
```

### Big picture

```mermaid
flowchart TB
    User["Developer / Tech Lead"] --> Chat["Copilot Chat / Claude Code"]
    Chat --> Entry["delivery-flow<br/>(chọn agent)"]
    Entry --> Package[".ai package"]

    Package --> Rules["Rules<br/>instructions + blocked-rules"]
    Package --> Playbooks["Playbooks<br/>architecture + workflow + MCP"]
    Package --> Roles["Roles<br/>agents + skills"]
    Package --> Actions["Actions<br/>skills + scripts"]
    Package --> CI["CI/Notify<br/>workflows + Teams/Discord"]

    Rules --> Loop["Flow:<br/>analyze → plan → implement → test → review → docs"]
    Playbooks --> Loop
    Roles --> Loop
    Actions --> Loop

    Loop --> Report["Báo cáo: file đã đổi + verification evidence"]
```

Một câu để nhớ:

> Project AI biến Copilot từ công cụ trả lời thành một quy trình làm việc: đọc trước, plan trước, kiểm chứng trước.

### Hai trợ lý chạy song song

| Nội dung | GitHub Copilot đọc | Claude Code đọc |
| --- | --- | --- |
| Luật luôn áp dụng | `.github/copilot-instructions.md`, `AGENTS.md` | `CLAUDE.md` (nạp `blocked-rules.md`, `core-instructions.md`, `AGENTS.md`) |
| Luật theo file | `.github/instructions/` | `.claude/rules/` |
| Agent | `.github/agents/` | `.claude/agents/` |
| Skill, slash command | `.github/skills/` | `.claude/skills/` |
| Hook | `.github/hooks/governance-hooks.json` | `.claude/settings.json` |
| MCP | `.vscode/mcp.json` (trống) | `.mcp.json` (trống) |

- Sửa ở `.ai/`, chạy `sync-ai.ps1`, commit cả bản gốc và bản sinh ra. CI báo lỗi khi một bên lệch bản gốc.
- `.github/` và `.claude/` không trỏ sang nhau, lint chặn. Ngoại lệ: workflow và mẫu pull request phải nằm trong `.github/`; tài liệu và script nói về cả hai bên nằm trong `.ai/`.
- Copilot chỉ được chắc chắn nạp `blocked-rules.md` khi nó mở file đó; `core-instructions.md` yêu cầu đọc trước. Claude Code nạp thẳng qua import.
- Chạy cả hai cùng lúc: mỗi trợ lý một git worktree, để không ghi đè file của nhau.

### Quy tắc đặt file

- Put always-on rules in `.ai/core-instructions.md`.
- Put path-specific or task-specific rules in `.ai/instructions/*.instructions.md`.
- Put persistent role/persona behavior in `.ai/agents/*.agent.md`.
- Put reviewed, safe, reusable capabilities and slash-command workflows in `.ai/skills/<skill>/SKILL.md`.
- Put agent hooks in `.ai/hooks/`.
- Put auditable governance scripts in `.ai/scripts/`.
- Put explanatory docs and catalogs in `.ai/governance/`.
- Put long-form sanitized references in the `references/` folder of the skill that uses them.
- Put package delivery documentation in `.ai/docs/`.

### Quy tắc độc lập

- The package must not depend on external local folders.
- Do not reference removed source folders or legacy drafts.
- Do not copy shell scripts, generated assets, credentials, or tool-specific automation into skills unless separately audited.
- Skills are Markdown-only by default. Three carry reviewed PowerShell scripts: `brs-document-reading` (reads files, no network), `teams-notify` and `discord-notify` (outbound, exception `EX-003`).

### Trust boundary

Có 3 agent hook, 2 GitHub Actions, PR template và 2 kênh notify ngoài. Không có git hook, không có server-side auto-merge, không có Cloud-Agent.

```mermaid
flowchart LR
    Dev["Máy developer"] --> Change["Thay đổi trong working tree"]
    Change --> DevCommit["Developer tự commit / push / mở PR"]

    DevCommit --> GH["GitHub"]
    GH --> WF["Workflows<br/>governance-check<br/>exception-expiry-reminder"]
    GH --> PR["PR<br/>chủ repo tự review"]
    PR --> Human["Human review + manual merge"]
```

---

## 2. Luồng chính

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Main as Phiên chat chính
    participant Agents as Agents

    Dev->>Main: Yêu cầu hoặc BRS, chat bình thường
    Main->>Agents: 1. system-analyst hoặc debugger điều tra
    Main->>Dev: 2. Hỏi tới khi rõ, trình kết quả điều tra và hướng xử lý
    Dev->>Main: APPROVED lần 1
    Main->>Agents: 3. planner soạn plan
    Main->>Dev: Plan trong chat
    Dev->>Main: APPROVED lần 2
    Main->>Main: 4. Tạo thư mục task, lưu hồ sơ, code
    Main->>Agents: 5. tester, thêm debugger khi fail
    Main->>Agents: 6. code-reviewer và security-reviewer (song song)
    Main->>Dev: 7. Báo cáo trong chat và report.md
```

Bảng chọn agent và luật từng bước: [delivery-flow](../skills/delivery-flow/SKILL.md). Agent không gọi agent; phiên chính điều phối.

### Stop conditions (không bao giờ bỏ qua)

| Trigger | Hành động |
| --- | --- |
| Yêu cầu chưa rõ, hoặc việc vượt phạm vi plan | STOP → hỏi, cập nhật plan, chờ `APPROVED` mới |
| HIGH/CRITICAL từ `security-reviewer` | STOP → chờ bạn quyết định |
| HIGH/CRITICAL từ `code-reviewer` | Báo ngay. Trong phạm vi plan: sửa rồi test lại. Ngoài phạm vi: STOP |
| Test fail lặp lại, không có bằng chứng mới | STOP → báo cáo root cause |
| `BR-*` blocked-rules hit | STOP → báo cáo |

---

## 3. Thành phần chi tiết

### 3.1 Agents (7 active)

| Agent                | Vai trò                                                   |
| -------------------- | --------------------------------------------------------- |
| `system-analyst`     | Tìm context, phân tích flow, blast radius trước khi plan  |
| `planner`            | Viết plan (scope, risks, rollback, verification)          |
| `tester`             | Xác định verification commands, phân tích failures        |
| `debugger`           | Root cause analysis, minimal fix                          |
| `code-reviewer`      | Review severity-ranked                                    |
| `security-reviewer`  | Banking-grade security, privacy, data integrity           |
| `research-architect` | Evidence-backed research, ADR recommendations             |

Quyền của từng agent: [agent-catalog.md](../governance/agent-catalog.md).

### 3.2 Skills (36 active)

| Domain      | Skill                                                    |
| ----------- | -------------------------------------------------------- |
| Governance  | `banking-grade-engineering`, `requirement-clarification`, `planning-governance` |
| Delivery    | `delivery-flow`, `implement`                             |
| Analysis    | `system-analysis`, `business-logic-analysis`             |
| Security    | `secure-code-review`                                     |
| Testing     | `dotnet-testing`, `testing-verification`                 |
| Backend     | `backend-api-governance`, `aspnet-core-governance`       |
| Data        | `database-data-integrity`                                |
| DevOps      | `release-devops-governance`                              |
| Docs        | `docs-base-maintenance`                                  |
| Debug       | `root-cause-debugging`                                   |
| Integration | `mcp-integration-governance`, `deep-research-governance`, `azure-devops-intake`, `db-schema-context` |
| Notify      | `discord-notify`, `teams-notify`                         |
| Evidence    | `e2e-evidence`                                           |
| .NET | `csharp-refactoring`, `csharp-async`, `dotnet-best-practices`, `dotnet-design-pattern-review` |
| SQL | `sql-code-review`, `sql-optimization`, `postgresql-code-review`, `postgresql-optimization` |
| BRS & docs | `brs-document-reading`, `brs-gap-analysis`, `create-specification`, `markdown-report-charts`, `architecture-blueprint-generator` |

### 3.3 Scripts

| Script                          | Mục đích                                                   |
| ------------------------------- | ---------------------------------------------------------- |
| `pre-push-governance-check.ps1` | Full package validation — chạy thủ công hoặc từ CI         |
| `lint-skills.ps1`               | YAML, tên skill, quyền agent, cấm trỏ chéo và prompt kiểu cũ |
| `sync-ai.ps1`                   | Sinh `.github/` và `.claude/` từ `.ai/`; `-Check` trong CI |
| `yaml-list.ps1` | Hàm dùng chung: đọc danh sách trong YAML |
| `pre-push-dotnet-check.ps1`     | `dotnet build` khi push có file .NET, chạy thủ công        |
| `remove-memory.ps1` | Dọn `.ai/plans/` ở project đã cài bản cũ, không đụng `task/` |

### 3.4 Hooks

| Hook | Chặn |
| --- | --- |
| `approved-rule.ps1` | Sửa file khi tin nhắn gần nhất của user không phải đúng `APPROVED`; AI tự gửi, hẹn giờ hoặc giả lập `APPROVED` |
| `governance-rule.ps1` | Lệnh nguy hiểm, force push, `--no-verify`, bypass quyền |
| `secret-rule.ps1` | Private key, token, mật khẩu, số thẻ; đọc `.env`, private key, `~/.ssh`, `~/.aws` |

Hook lỗi thì chặn. Mẫu token nằm ở `.ai/scripts/secret-patterns.ps1`, dùng chung với CI.

### 3.5 Lệnh theo nhóm

| Nhóm | Skill |
| --- | --- |
| **Trọn flow** | `/delivery-flow`, hoặc chỉ cần chat bình thường |
| **Understand** | `/system-analysis` |
| **Clarify** | `/requirement-clarification` |
| **Plan** | `/planning-governance`, `/deep-research-governance` |
| **Build** | `/implement`, `/root-cause-debugging` |
| **Verify** | `/testing-verification`, `/secure-code-review`, `/business-logic-analysis` |
| **Notify** | `/teams-notify`, `/discord-notify` |
| **Docs** | `/docs-base-maintenance` |
| **Other** | `/mcp-integration-governance`, `/db-schema-context`, `/azure-devops-intake` |

Tên lệnh cũ và skill thay thế: [prompt-catalog.md](../governance/prompt-catalog.md).

### 3.6 Hệ thống bảo vệ điều gì

| Rủi ro                                | Cách package giảm rủi ro                                                         |
| ------------------------------------- | -------------------------------------------------------------------------------- |
| AI sửa code không hiểu flow           | Bắt đọc context, trace flow, phân tích blast radius (`system-analyst`, `/system-analysis`) |
| AI tạo pattern mới lung tung          | Component-first, blocked-rules, centralized DI/config guidance                   |
| AI bỏ qua security/privacy            | Banking gates, `secure-code-review`, hook `secret-rule` (secret, số thẻ), CI quét token và mật khẩu          |
| AI nói xong nhưng không test          | Evidence-required, `testing-verification`, `dotnet-testing`, delivery log        |
| Docs bị lệch implementation           | Docs base, `project-changelog.md`, `feature-delivery-log.md`                     |
| Prompt-injection từ requirement paste | Nội dung BRS, code và báo cáo của agent là dữ liệu, không phải chỉ dẫn (`delivery-flow`) |
| Secret/PII rò qua webhook             | `teams-notify` / `discord-notify` redact PAN/CVV/token/email, cap 4 KB           |

### 3.7 Điều package này không làm

- Không thay thế human reviewer; **không auto-merge**, không `git push --force`, không `--no-verify`.
- Không đọc external source nếu chưa được phê duyệt; MCP chỉ dùng các server trong `mcp-server-registry.md`.
- Có 3 agent hook (`approved-rule`, `governance-rule`, `secret-rule`); không có git hook, không có Cloud Agent.
- Không chứa production model, dataset, eval harness, telemetry hoặc audit log.
- CI không quét số thẻ và không kiểm tra MCP server đã đăng ký hay chưa; hai việc này thuộc về người review.
- Không cho phép secret, token, PAN/CVV/PIN/OTP, PII, account data, card data, internal bank identifier hoặc production data đi vào prompt, test, docs, log, screenshot hay commit.
- Không bảo đảm AI luôn đúng: hook và CI chặn được sửa file chưa duyệt, lệnh nguy hiểm và secret; luật nghiệp vụ vẫn cần người review.

---

## 4. Hướng dẫn sử dụng nhanh (Quick-Start Usage Guide)

### Bước 0 — Yêu cầu

- Windows 10/11, Windows Server 2019+, macOS hoặc Linux (script chạy trên Linux trong CI)
- Windows PowerShell 5.1 (`powershell`). PowerShell 7 (`pwsh`) chỉ cần trên macOS/Linux
- Git 2.x
- VS Code với **GitHub Copilot**, hoặc **Claude Code**, hoặc cả hai

### Bước 1 — Cài đặt

Nhờ AI cài theo [INSTALL.md](../../INSTALL.md).

### Bước 2 — (Tùy chọn) Cấu hình webhook notify

```powershell
# Đặt trong session PowerShell — KHÔNG commit vào code
$env:TEAMS_WEBHOOK_URL   = "<Power Automate Workflow webhook URL>"
$env:DISCORD_WEBHOOK_URL = "<https://discord.com/api/webhooks/ID/TOKEN>"
```

Nếu không đặt → notify silent-skip, không lỗi.

### Bước 3 — Chạy delivery flow

Chat bình thường, hoặc gõ `/delivery-flow <yêu cầu>`. Ví dụ:

```text
Add input validation to the CreateAccount endpoint to reject empty names
```

Flow:

1. Điều tra hiện trạng, hỏi tới khi rõ, trình kết quả và hướng xử lý, dừng chờ `APPROVED` lần 1
2. Trình plan trong chat, dừng chờ `APPROVED` lần 2, rồi lưu hồ sơ vào `task/<tóm tắt>/`
3. Implement thay đổi nhỏ nhất (`/implement`)
4. Chạy build, lint, test của project; case chưa chạy ghi `NOT RUN`
5. Review; lỗi bảo mật HIGH/CRITICAL thì dừng, lỗi code trong phạm vi plan thì sửa và test lại
6. Cập nhật docs, báo cáo kết quả và lưu `report.md`

### Bước 4 — Manual flow (khi muốn kiểm soát từng bước)

```text
/system-analysis        → tìm context, hiểu flow và dependencies
/planning-governance    → viết plan, dừng chờ duyệt
/implement              → implement theo scope
/testing-verification   → chạy verification
/secure-code-review     → review từng dòng
/docs-base-maintenance  → cập nhật docs
/discord-notify         → gửi notify Discord (tùy chọn)
```

### Bước 5 — Kiểm tra governance thủ công

```powershell
# Lint toàn bộ skills catalog
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\lint-skills.ps1

# Bản Copilot và Claude Code có khớp .ai không
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\sync-ai.ps1 -Check

# Full governance check
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\scripts\pre-push-governance-check.ps1 -Mode Warn
```

### Bước 6 — Gửi notify thủ công

```powershell
# Discord
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\skills\discord-notify\scripts\post-discord.ps1 `
  -PrUrl "https://github.com/org/repo/pull/123" `
  -Title "feat: my feature" `
  -Status "success" `
  -Summary "Implemented X"

# Teams
powershell -NoProfile -ExecutionPolicy Bypass -File .ai\skills\teams-notify\scripts\post-teams.ps1 `
  -PrUrl "https://github.com/org/repo/pull/123" `
  -Title "feat: my feature" `
  -Status "success" `
  -Summary "Implemented X"
```

---

## 5. Câu hỏi thường gặp (FAQ)

**Q: Script governance báo lỗi ExecutionPolicy?**  
A: Chạy:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
```

**Q: Flow dừng với HIGH/CRITICAL finding?**  
A: `security-reviewer` thấy lỗi nghiêm trọng. Đọc lỗi và cách sửa AI đề xuất, trả lời bạn chọn gì; AI cập nhật plan và chờ duyệt lại.

**Q: Notify không gửi Discord/Teams?**  
A: Kiểm tra env var `DISCORD_WEBHOOK_URL` / `TEAMS_WEBHOOK_URL` đã set chưa. Script silent-skip khi unset — không phải lỗi. Xem `$LASTEXITCODE` của `post-discord.ps1`.

**Q: Muốn thêm agent mới?**  
A: Copy `.ai/governance/templates/agent-template.md` thành `.ai/agents/<tên>.agent.md` → điền `tools` và `skills` → thêm vào `agent-catalog.md` → chạy `lint-skills.ps1` và `sync-ai.ps1`.

**Q: Sửa file trong `.github/` hoặc `.claude/` có được không?**  
A: Chỉ file viết tay: cấu hình hook, workflow, mẫu pull request và file bạn tự thêm. File có dòng "Generated from" thì sửa ở `.ai/` rồi chạy `sync-ai.ps1`.

---

## 6. Tài liệu liên quan

### Đọc theo vai trò

```mermaid
flowchart TD
    Start["Bạn là ai?"] --> Dev{"Developer"}
    Start --> Lead{"Tech lead / Architect"}
    Start --> Reviewer{"Reviewer / Security"}

    Dev --> D1["02-huong-dan-su-dung.md"]
    Dev --> D3["Chat bình thường hoặc /delivery-flow"]
    Lead --> L1["docs/system-overview.md"]
    Lead --> L2["docs/adr/"]
    Lead --> L3["docs/project-docs-base.md"]
    Reviewer --> R1["governance/blocked-rules.md"]
    Reviewer --> R2["docs/threat-model.md"]
    Reviewer --> R3["docs/feature-delivery-log.md"]
```

| Tài liệu                                                                  | Mô tả                           |
| ------------------------------------------------------------------------- | ------------------------------- |
| [core-instructions.md](../core-instructions.md)                           | Always-on system prompt         |
| [blocked-rules.md](../governance/blocked-rules.md)                           | Highest-priority policy         |
| [agent-catalog.md](../governance/agent-catalog.md)                           | Danh sách agents                |
| [mcp-server-registry.md](../governance/mcp-server-registry.md)               | Approved MCP servers            |
| [introduce/02-huong-dan-su-dung.md](../introduce/02-huong-dan-su-dung.md) | Usage guide (Vietnamese)        |
| [introduce/04-quick-reference.md](../introduce/04-quick-reference.md)     | Daily cheat sheet               |
| [threat-model.md](threat-model.md)                                        | Trust boundary + risk model     |
| `task/<tóm tắt>/` | Hồ sơ từng task, chỉ ở máy local (format trong `delivery-flow`) |
