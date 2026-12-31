# System Overview — AI_SKILLS Copilot Package

> **Phiên bản:** 2026-05-19 · **Tác giả:** Copilot · **Rủi ro:** low (docs only)

---

## 1. Hệ thống là gì? (What is this system?)

**AI_SKILLS** là một **AI development operating layer** nằm hoàn toàn trong thư mục `.github/`. Nó không phải chatbot, không phải model gateway, không phải backend service.

Nó là **bộ luật, quy trình, prompt, agent, skill và governance script** giúp GitHub Copilot / Claude Code làm việc như một đồng đội kỹ thuật có kỷ luật trong môi trường regulated (banking-grade).

> **Mục tiêu cuối:** nhận requirement → analyze → plan → implement → review → test → docs → báo cáo kết quả.

### Kiến trúc tầng (8 lớp)

```
Layer 1 — Always-on instructions
         copilot-instructions.md + AGENTS.md
             ↓
Layer 2 — Conditional instructions
         aspnet / banking / package-knowledge-base
             ↓
Layer 3 — Knowledge base
         .github/governance/*.md + MCP registry
             ↓
Layer 4 — Agents (10 active)
         planner, system-analyst, code-reviewer, security-reviewer, ...
             ↓
Layer 5 — Skills (31 active)
         banking-grade-engineering, secure-code-review, testing-verification, ...
             ↓
Layer 6 — Prompts (22 active)
         /plan, /review, /fix, /test, /devloop ...
             ↓
Layer 7 — Hooks + Scripts + Workflows
         approved-rule, governance-rule, secret-rule; governance-check (CI), lint-skills, plan-gate
             ↓
Layer 8 — Notify channels
         Teams + Discord webhooks (env-gated, silent-skip, PII-redacted)
```

### Package map

```
.github/
├── copilot-instructions.md       ← always-on system prompt
├── AGENTS.md (root)              ← open-standard agent contract
├── instructions/                 ← 3 conditional instruction files
│   ├── aspnet-core.instructions.md
│   ├── banking-grade-engineering.instructions.md
│   └── copilot-package-knowledge-base.instructions.md
├── governance/                   ← knowledge base (blocked-rules, ADR, policies)
│   ├── blocked-rules.md          ← HIGHEST PRIORITY policy
│   ├── mcp-server-registry.md
│   ├── agent-catalog.md
│   └── *.md (14 files)
├── agents/                       ← 10 agent personas + 1 template
├── skills/                       ← 31 domain skill modules
├── prompts/                      ← 22 workflow prompts
├── hooks/                        ← approved-rule, governance-rule, secret-rule
├── scripts/                      ← governance, plan-gate, lint
├── workflows/                    ← 2 GitHub Actions
├── plans/                        ← per-task plan folders (auto-generated, 1 folder per task)
├── docs/                         ← technical records (this file)
└── introduce/                    ← developer onboarding (Vietnamese)
```

---

## 2. Luồng chính (Planner → /implement)

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Chat as Copilot Chat
    participant Planner as Planner agent
    participant Impl as /implement

    Dev->>Chat: Planner agent "requirement..."
    Chat->>Planner: 1. Analyze + write plan folder
    Planner-->>Dev: .github/plans/<ts>-<slug>/  (00-overview.md + phase files)
    Dev->>Chat: APPROVED
    Chat->>Impl: 2. plan_file=<path>
    Impl->>Impl: 3. Implement
    Impl->>Impl: 4. Review (secure-code-review skill)
    Impl->>Impl: 5. Test (lint-skills + governance-check)
    Impl-->>Dev: 6. Report changed files + verification evidence
```

### Stop conditions (không bao giờ bỏ qua)

| Trigger                               | Hành động                 |
| ------------------------------------- | ------------------------- |
| HIGH/CRITICAL review finding (step 4) | STOP → báo cáo findings   |
| Test fail không sửa được (step 5)     | STOP → báo cáo root cause |
| `BR-*` blocked-rules hit              | STOP → báo cáo            |

---

## 3. Thành phần chi tiết

### 3.1 Agents (10 active)

| Agent                | Vai trò                                                   |
| -------------------- | --------------------------------------------------------- |
| `system-analyst`     | Phân tích architecture, flow, blast radius trước khi plan |
| `planner`            | Viết plan (scope, risks, rollback, verification)          |
| `researcher`         | Tìm context trong codebase / docs                         |
| `tester`             | Xác định verification commands, phân tích failures        |
| `debugger`           | Root cause analysis, minimal fix                          |
| `code-reviewer`      | Review severity-ranked                                    |
| `security-reviewer`  | Banking-grade security, privacy, data integrity           |
| `docs-manager`       | Cập nhật docs, changelog, delivery log                    |
| `research-architect` | Evidence-backed research, ADR recommendations             |
| `e2e-tester`         | Playwright MCP → browser tests → artifacts                |

### 3.2 Skills (31 active)

| Domain      | Skill                                                    |
| ----------- | -------------------------------------------------------- |
| Governance  | `banking-grade-engineering`, `planning-governance`       |
| Analysis    | `system-analysis`, `business-logic-analysis`             |
| Security    | `secure-code-review`                                     |
| Testing     | `dotnet-testing`, `testing-verification`                 |
| Backend     | `backend-api-governance`, `aspnet-core-governance`       |
| Data        | `database-data-integrity`                                |
| DevOps      | `release-devops-governance`                              |
| Docs        | `docs-base-maintenance`                                  |
| Debug       | `root-cause-debugging`                                   |
| Integration | `mcp-integration-governance`, `deep-research-governance` |
| Notify      | `discord-notify`, `teams-notify`                         |
| Evidence    | `e2e-evidence`                                           |
| .NET | `csharp-refactoring`, `csharp-async`, `dotnet-best-practices`, `dotnet-design-pattern-review` |
| SQL | `sql-code-review`, `sql-optimization`, `postgresql-code-review`, `postgresql-optimization` |
| BRS & docs | `brs-document-reading`, `brs-gap-analysis`, `create-specification`, `markdown-report-charts`, `architecture-blueprint-generator` |

### 3.3 Scripts

| Script                          | Mục đích                                                   |
| ------------------------------- | ---------------------------------------------------------- |
| `pre-push-governance-check.ps1` | Full package validation — chạy thủ công hoặc từ CI         |
| `plan-gate-check.ps1`           | Kiểm tra plan approved (CI `governance-check.yml`)         |
| `approve-plan.ps1`              | Stamp plan approved (reviewer, timestamp, hash)            |
| `lint-skills.ps1`               | Kiểm tra YAML frontmatter của tất cả SKILL.md              |
| `pre-push-dotnet-check.ps1`     | `dotnet format --verify-no-changes` + `dotnet test`        |

### 3.4 Hooks

| Hook | Chặn |
| --- | --- |
| `approved-rule.ps1` | Sửa file khi tin nhắn gần nhất của user không phải đúng `APPROVED` |
| `governance-rule.ps1` | Lệnh nguy hiểm, force push, `--no-verify`, bypass quyền |
| `secret-rule.ps1` | Private key, token, mật khẩu, số thẻ |

### 3.5 Prompts chính (22 total)

| Nhóm           | Prompts                                                              |
| -------------- | -------------------------------------------------------------------- |
| **Loop**       | `/devloop`                                                           |
| **Understand** | `/scout`, `/analyze-code`, `/explain-code`, `/ask`                   |
| **Plan**       | `/plan`, `/banking-plan`, `/architecture-research`, `/deep-research` |
| **Build**      | `/implement`, `/fix`                                                 |
| **Verify**     | `/test`, `/line-review`, `/review`, `/logic-check`                   |
| **Notify**     | `/notify-teams`, `/notify-discord`                                   |
| **Docs**       | `/docs-update`, `/docs-base-update`                                  |
| **Other**      | `/mcp`, `/db-schema-context`, `/azure-devops-intake` |

---

## 4. Chấm điểm hệ thống (System Maturity Score)

> Đánh giá theo 6 chiều, mỗi chiều tối đa 10 điểm. Ngày đánh giá: **2026-05-19**.

### 4.1 Architecture & Design (8.5/10)

| Hạng mục                                  | Điểm | Ghi chú                                             |
| ----------------------------------------- | ---- | --------------------------------------------------- |
| Layered architecture rõ ràng (8 lớp)      | ✅   | Từ instructions → agents → skills → prompts → scripts |
| Separation of concerns                    | ✅   | Agents/skills/prompts tách biệt vai trò             |
| Single source of truth (blocked-rules.md) | ✅   | Mọi policy tập trung                                |
| No parallel patterns                      | ✅   | Blocked-rules ngăn duplicate architecture           |
| Cloud-Agent + PR path removed             | ✅   | Active path: Planner + /implement                   |

**Score: 8.5 — Excellent layering**

### 4.2 Security & Compliance (9/10)

| Hạng mục                                     | Điểm         | Ghi chú                                                       |
| -------------------------------------------- | ------------ | ------------------------------------------------------------- |
| Blocked-rules (highest-priority policy)      | ✅           | 4 categories: dependencies, security, architecture, MCP/agent |
| Secret scan (PAN/CVV/PIN/OTP)                | ✅           | CI governance-check                                           |
| No auto-merge                                | ✅           | Hard rule in blocked-rules                                    |
| Approved exception documented (EX-003) | ✅           | Owner, scope, expiry, rollback                                |
| Agent-side hooks | ✅ | `approved-rule`, `governance-rule`, `secret-rule` (2026-12-31) |
| Host allowlists on all outbound HTTP         | ✅           | Discord, Teams URLs validated                           |
| No production data in code/tests/logs        | ✅           | Enforced by blocked-rules + CI secret scan                    |
| MCP least-privilege | ✅ | Không cấu hình server nào mặc định |
| CODEOWNERS                                   | ✅           | Required reviewer on PRs                                      |

**Score: 9 — Strong security posture (scored 2026-05-19)**

### 4.3 Automation & DevEx (8/10)

| Hạng mục                                     | Điểm | Ghi chú                                                                |
| -------------------------------------------- | ---- | ---------------------------------------------------------------------- |
| CI full governance                           | ✅   | 6-category scan trên mỗi PR (`governance-check.yml`)                   |
| Planner + /implement flow                    | ✅   | Plan folder lưu tại `.github/plans/<ts>-<slug>/` (00-overview + phase files), implement có hard gate  |
| Teams + Discord notify (parallel, env-gated) | ✅   | Success + Fail + Pending                                               |
| `lint-skills.ps1` skill validation           | ✅   | YAML frontmatter check toàn bộ catalog                                 |
| E2E evidence                                 | ⚠️   | Local only (`e2e-evidence` skill), không auto                          |

**Score: 8 — Very good automation; manual E2E is a known trade-off**

### 4.4 Documentation (8.5/10)

| Hạng mục                                 | Điểm | Ghi chú                            |
| ---------------------------------------- | ---- | ---------------------------------- |
| docs-base-maintenance skill              | ✅   | Cập nhật docs sau mỗi change       |
| `project-docs-base.md`                   | ✅   | Living architecture record         |
| `threat-model.md`                        | ✅   | Risk và trust boundary documented  |
| 2 ADRs (MCP, gateway)                    | ✅   | Decision records                   |
| `introduce/` Vietnamese onboarding       | ✅   | Overview + usage guide + quick ref |
| `pull_request_template.md`               | ✅   | Verification checklist             |
| feature-delivery-log + project-changelog | ✅   | Re-created after purge 2026-05-19  |
| No API contract docs                     | ⚠️   | N/A for this package type          |

**Score: 8.5 — Comprehensive; gap noted: this `system-overview.md` file was missing until now**

### 4.5 Testability & Verification (7.5/10)

| Hạng mục                              | Điểm | Ghi chú                                         |
| ------------------------------------- | ---- | ----------------------------------------------- |
| Governance check (CI + manual)        | ✅   | 6 categories, Warn/Strict modes                 |
| Lint-skills automated                 | ✅   | All skills/agents/prompts validated             |
| dotnet testing (if .NET present)      | ✅   | Conditional check in governance-check           |
| Plan-gate Pester tests                | ✅   | `scripts/tests/plan-gate.Tests.ps1`             |
| Hook tests | ✅ | `governance-selftest.ps1` (CI) + Pester |
| Skill content correctness             | ❌   | No automated accuracy tests                     |
| E2E optional                          | ⚠️   | Playwright available but not auto-run           |

**Score: 7.5 — Good governance checks; skill accuracy tests are the primary gap**

### 4.6 Extensibility & Maintainability (8.5/10)

| Hạng mục                              | Điểm | Ghi chú                                  |
| ------------------------------------- | ---- | ---------------------------------------- |
| `_template.agent.md`                  | ✅   | Mở rộng agent dễ                         |
| Skills 3-level progressive disclosure | ✅   | SKILL.md + reference/ + scripts/ pattern |
| Blocked-rules exception pattern       | ✅   | Documented, dated, scoped                |
| Skills index (`skills-index.md`)      | ✅   | Central catalog                          |
| Prompt catalog                        | ✅   | Searchable                               |
| MCP registry single source            | ✅   | Không cần search nhiều nơi               |
| New skill onboarding (manual steps)   | ⚠️   | Chưa có generator/scaffold script        |

**Score: 8.5 — Very extensible; scaffold tooling would help**

### Tổng kết (Summary Score)

| Chiều                           | Điểm         |
| ------------------------------- | ------------ |
| Architecture & Design           | 8.5          |
| Security & Compliance           | 9.0          |
| Automation & DevEx              | 8.0          |
| Documentation                   | 8.5          |
| Testability & Verification      | 7.5          |
| Extensibility & Maintainability | 8.5          |
| **Trung bình (Average)**        | **8.3 / 10** |

> **Nhận xét:** Hệ thống ở mức **Production-Ready** với nền tảng governance tốt. Điểm thấp nhất là Testability — chưa có test kiểm tra độ chính xác của skill.

---

## 5. Hướng dẫn sử dụng nhanh (Quick-Start Usage Guide)

### Bước 0 — Yêu cầu

- Windows 10/11 hoặc Windows Server 2019+
- PowerShell 7+ (`pwsh`) + Windows PowerShell 5.1 (`powershell`)
- Git 2.x
- VS Code với extension **GitHub Copilot Chat**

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

Dùng **Planner agent** trong Copilot Chat:

```text
Create a plan for: <yêu cầu của bạn>
risk_class=low
```

Ví dụ:

```text
Create a plan for: Add input validation to the CreateAccount endpoint to reject empty names
risk_class=medium
```

Flow:

1. Phân tích yêu cầu và tìm file liên quan
2. Viết plan (lưu vào `.github/plans/<ts>-<slug>/` — `00-overview.md` + một file per phase), dừng chờ `APPROVED`
3. Implement thay đổi nhỏ nhất (`/implement`)
4. Review (block nếu HIGH/CRITICAL security finding)
5. Chạy lint + governance check
6. Cập nhật docs và báo cáo kết quả

### Bước 4 — Manual flow (khi muốn kiểm soát từng bước)

```text
/scout          → tìm context, file liên quan
/analyze-code   → hiểu flow và dependencies
/banking-plan   → viết plan, dừng chờ duyệt
/implement      → implement theo scope
/test           → chạy verification
/line-review    → review từng dòng
/docs-base-update → cập nhật docs
/notify-discord → gửi notify Discord (tùy chọn)
```

### Bước 5 — Kiểm tra governance thủ công

```powershell
# Lint toàn bộ skills catalog
pwsh -File .github\scripts\lint-skills.ps1

# Full governance check
powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn
```

### Bước 6 — Gửi notify thủ công

```powershell
# Discord
pwsh -File .github\skills\discord-notify\scripts\post-discord.ps1 `
  -PrUrl "https://github.com/org/repo/pull/123" `
  -Title "feat: my feature" `
  -Status "success" `
  -Summary "Implemented X"

# Teams
pwsh -File .github\skills\teams-notify\scripts\post-teams.ps1 `
  -PrUrl "https://github.com/org/repo/pull/123" `
  -Title "feat: my feature" `
  -Status "success" `
  -Summary "Implemented X"
```

---

## 6. Câu hỏi thường gặp (FAQ)

**Q: Script governance báo lỗi ExecutionPolicy?**  
A: Chạy:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
```

**Q: Flow dừng với HIGH/CRITICAL finding?**  
A: Có HIGH/CRITICAL security finding ở bước Review. Đọc plan folder → fix thủ công → chạy lại `/implement`.

**Q: Notify không gửi Discord/Teams?**  
A: Kiểm tra env var `DISCORD_WEBHOOK_URL` / `TEAMS_WEBHOOK_URL` đã set chưa. Script silent-skip khi unset — không phải lỗi. Xem `$LASTEXITCODE` của `post-discord.ps1`.

**Q: Muốn thêm agent mới?**  
A: Copy `.github/agents/_template.agent.md` → fill fields → add entry vào `agent-catalog.md` và `skills-index.md`.

---

## 7. Tài liệu liên quan

| Tài liệu                                                                  | Mô tả                           |
| ------------------------------------------------------------------------- | ------------------------------- |
| [copilot-instructions.md](../copilot-instructions.md)                     | Always-on system prompt         |
| [blocked-rules.md](../governance/blocked-rules.md)                           | Highest-priority policy         |
| [agent-catalog.md](../governance/agent-catalog.md)                           | Danh sách agents                |
| [mcp-server-registry.md](../governance/mcp-server-registry.md)               | Approved MCP servers            |
| [introduce/01-system-overview.md](../introduce/01-system-overview.md)     | Kiến trúc chi tiết (Vietnamese) |
| [introduce/02-huong-dan-su-dung.md](../introduce/02-huong-dan-su-dung.md) | Usage guide (Vietnamese)        |
| [introduce/04-quick-reference.md](../introduce/04-quick-reference.md)     | Daily cheat sheet               |
| [threat-model.md](threat-model.md)                                        | Trust boundary + risk model     |
| `.github/plans/` | Plan folder theo task (format trong `planner.agent.md`) |
