# System Overview — AI_SKILLS Copilot Package

> **Phiên bản:** 2026-05-19 · **Tác giả:** Copilot (chat-to-pr) · **Rủi ro:** low (docs only)

---

## 1. Hệ thống là gì? (What is this system?)

**AI_SKILLS** là một **AI development operating layer** nằm hoàn toàn trong thư mục `.github/`. Nó không phải chatbot, không phải model gateway, không phải backend service.

Nó là **bộ luật, quy trình, prompt, agent, skill, hook và governance script** giúp GitHub Copilot / Claude Code làm việc như một đồng đội kỹ thuật có kỷ luật trong môi trường regulated (banking-grade).

> **Mục tiêu cuối:** nhận requirement → analyze → plan → implement → review → test → **dừng tại PR opened, awaiting human review**. Không bao giờ auto-merge.

### Kiến trúc tầng (8 lớp)

```
Layer 1 — Always-on instructions
         copilot-instructions.md + AGENTS.md
             ↓
Layer 2 — Conditional instructions
         aspnet / banking / package-knowledge-base
             ↓
Layer 3 — Knowledge base
         .github/copilot/*.md + MCP registry
             ↓
Layer 4 — Agents (11 active)
         planner, system-analyst, code-reviewer, security-reviewer, ...
             ↓
Layer 5 — Skills (19 active)
         banking-grade-engineering, secure-code-review, testing-verification, ...
             ↓
Layer 6 — Prompts (30 active)
         /chat-to-pr, /plan, /review, /fix, /test, ...
             ↓
Layer 7 — Hooks + Scripts + Workflows
         pre-commit (format), pre-push (governance), validate-command, secret-scan, lint-skills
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
├── copilot/                      ← knowledge base (blocked-rules, ADR, policies)
│   ├── blocked-rules.md          ← HIGHEST PRIORITY policy
│   ├── mcp-server-registry.md
│   ├── agent-catalog.md
│   └── *.md (14 files)
├── agents/                       ← 11 agent personas + 1 template
├── skills/                       ← 19 domain skill modules
├── prompts/                      ← 30 workflow prompts
├── hooks/                        ← pre-commit, pre-push, 5 lifecycle ps1
├── scripts/                      ← setup, format, governance, audit, lint (7 scripts)
├── workflows/                    ← 4 GitHub Actions
├── plans/tasks/                  ← per-task plan files (auto-generated)
├── docs/                         ← technical records (this file)
└── introduce/                    ← developer onboarding (Vietnamese)
```

---

## 2. Luồng chính (`/chat-to-pr`)

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Chat as Copilot Chat
    participant Loop as Local agent loop
    participant Hook as pre-push hook
    participant GH as GitHub
    participant Notify as Teams / Discord

    Dev->>Chat: /chat-to-pr "requirement..."
    Chat->>Loop: 1. Intake + sanitize (strip prompt-injection)
    Loop->>Loop: 2. Analyze (system-analysis + business-logic skill)
    Loop->>Loop: 3. Plan → write PLAN_FILE
    Loop->>Loop: 4. Implement (worktree isolation)
    Loop->>Loop: 5. Review (secure-code-review skill)
    Loop->>Loop: 6. Test (lint-skills + governance-check)
    Loop->>Loop: 7. Commit (code-reviewer agent)
    Loop->>Hook: 8. git push → pre-push governance fires
    Hook-->>Loop: exit 0 (pass) / exit 1 (fail → STOP)
    Loop->>GH: gh pr create (no auto-merge)
    GH-->>Notify: PR URL → Teams + Discord ping
    Notify-->>Dev: ⏳ Pending / ✅ Success / ❌ Fail embed
```

### Stop conditions (không bao giờ bỏ qua)

| Trigger                               | Hành động                              |
| ------------------------------------- | -------------------------------------- |
| HIGH/CRITICAL review finding (step 5) | STOP → fail-notify `[BLOCKED]`         |
| Test fail sau 3 lần thử (step 6)      | STOP → fail-notify `[FAIL]`            |
| `BR-*` blocked-rules hit              | STOP → fail-notify `[ACTION REQUIRED]` |
| Secret-scan hit                       | STOP → fail-notify `[ACTION REQUIRED]` |
| Pre-push governance fail              | STOP → fail-notify `[FAIL]`            |

---

## 3. Thành phần chi tiết

### 3.1 Agents (11 active)

| Agent                | Vai trò                                                   |
| -------------------- | --------------------------------------------------------- |
| `system-analyst`     | Phân tích architecture, flow, blast radius trước khi plan |
| `planner`            | Viết plan (scope, risks, rollback, verification)          |
| `researcher`         | Tìm context trong codebase / docs                         |
| `tester`             | Xác định verification commands, phân tích failures        |
| `debugger`           | Root cause analysis, minimal fix                          |
| `code-reviewer`      | Review severity-ranked; commit + push + `gh pr create`    |
| `security-reviewer`  | Banking-grade security, privacy, data integrity           |
| `docs-manager`       | Cập nhật docs, changelog, delivery log                    |
| `research-architect` | Evidence-backed research, ADR recommendations             |
| `e2e-tester`         | Playwright MCP → browser tests → artifacts                |
| `cloud-orchestrator` | ⚠️ Deferred — replaced by `/chat-to-pr`                   |

### 3.2 Skills (19 active)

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

### 3.3 Hooks

| Hook                       | Khi nào                  | Làm gì                                                                                                   |
| -------------------------- | ------------------------ | -------------------------------------------------------------------------------------------------------- |
| `pre-commit`               | Trước mỗi commit         | Format staged files (Prettier, PSAnalyzer, dotnet format); secret scan                                   |
| `pre-push`                 | Trước mỗi push           | Full governance check (package validation, frontmatter, secret scan, blocked-rules, lint-skills, dotnet) |
| `validate-command.ps1`     | PreToolUse (Claude Code) | Block destructive commands (`git push --force`, `rm -rf`, `DROP TABLE`); fire pending Discord/Teams ping |
| `secret-scan-hook.ps1`     | PreToolUse               | Scan staged content for PAN/CVV/PIN/OTP/token patterns                                                   |
| `post-tool-use-lint.ps1`   | PostToolUse              | Lint changed files after each tool call                                                                  |
| `subagent-stop-review.ps1` | SubagentStop             | Governance review when subagent finishes                                                                 |
| `session-start-check.ps1`  | Session start            | Environment check                                                                                        |

### 3.4 Scripts

| Script                          | Mục đích                                                         |
| ------------------------------- | ---------------------------------------------------------------- |
| `setup.ps1`                     | Cài hook (`core.hooksPath`), kiểm tra env, tạo thư mục artifacts |
| `pre-push-governance-check.ps1` | Full package validation — chạy độc lập hoặc từ pre-push hook     |
| `lint-skills.ps1`               | Kiểm tra YAML frontmatter của tất cả SKILL.md                    |
| `format-staged-files.ps1`       | Format staged files thủ công                                     |
| `audit-export.ps1`              | Forward GitHub Org audit log tới corporate SIEM (EX-002)         |
| `pre-push-dotnet-check.ps1`     | `dotnet format --verify-no-changes` + `dotnet test`              |
| `install-hooks.ps1`             | Alias của setup.ps1 hook installation step                       |

### 3.5 Prompts chính (30 total)

| Nhóm           | Prompts                                                                                         |
| -------------- | ----------------------------------------------------------------------------------------------- |
| **Auto-loop**  | `/chat-to-pr` _(primary)_, `/auto-loop` _(deferred)_, `/loop-health`                            |
| **Understand** | `/scout`, `/analyze-code`, `/explain-code`, `/ask`                                              |
| **Plan**       | `/plan`, `/banking-plan`, `/architecture-research`, `/deep-research`                            |
| **Build**      | `/implement`, `/fix`, `/devloop`, `/git`                                                        |
| **Verify**     | `/test`, `/line-review`, `/review`                                                              |
| **Notify**     | `/notify-teams`, `/notify-discord`                                                              |
| **Docs**       | `/docs-update`, `/docs-base-update`                                                             |
| **Other**      | `/mcp`, `/mcp-bootstrap`, `/db-schema-context`, `/pr-evidence`, `/autofix-review-comments`, ... |

---

## 4. Chấm điểm hệ thống (System Maturity Score)

> Đánh giá theo 6 chiều, mỗi chiều tối đa 10 điểm. Ngày đánh giá: **2026-05-19**.

### 4.1 Architecture & Design (8.5/10)

| Hạng mục                                  | Điểm | Ghi chú                                             |
| ----------------------------------------- | ---- | --------------------------------------------------- |
| Layered architecture rõ ràng (8 lớp)      | ✅   | Từ instructions → agents → skills → prompts → hooks |
| Separation of concerns                    | ✅   | Agents/skills/prompts tách biệt vai trò             |
| Single source of truth (blocked-rules.md) | ✅   | Mọi policy tập trung                                |
| No parallel patterns                      | ✅   | Blocked-rules ngăn duplicate architecture           |
| Cloud-Agent path deferred cleanly         | ✅   | Artifact giữ nguyên, không xóa                      |
| Worktree isolation chưa mandatory         | ⚠️   | `git worktree add` optional trong /chat-to-pr       |

**Score: 8.5 — Excellent layering; minor gap is optional worktree isolation**

### 4.2 Security & Compliance (9/10)

| Hạng mục                                     | Điểm         | Ghi chú                                                       |
| -------------------------------------------- | ------------ | ------------------------------------------------------------- |
| Blocked-rules (highest-priority policy)      | ✅           | 4 categories: dependencies, security, architecture, MCP/agent |
| Secret-scan hook (PAN/CVV/PIN/OTP)           | ✅           | Fires at PreToolUse + pre-commit                              |
| No auto-merge                                | ✅           | Hard rule in prompt + agents                                  |
| Approved exceptions documented (EX-001–004)  | ✅           | Owner, scope, expiry, rollback                                |
| Validate-command (destructive-command block) | ✅ _(fixed)_ | `$input`→`$rawInput` bug fixed 2026-05-19                     |
| Host allowlists on all outbound HTTP         | ✅           | Discord, Teams, SIEM URLs validated                           |
| Pre-action pending notify                    | ✅           | Discord/Teams ping before significant commands                |
| No production data in code/tests/logs        | ✅           | Enforced by blocked-rules + secret-scan                       |
| MCP least-privilege (read-only mounts)       | ✅           | filesystem-docs: `./docs ./specs ./samples` only              |
| CODEOWNERS                                   | ✅           | Required reviewer on PRs                                      |

**Score: 9 — Strong security posture; key bug (validate-command stdin) corrected this cycle**

### 4.3 Automation & DevEx (8/10)

| Hạng mục                                     | Điểm | Ghi chú                                                                |
| -------------------------------------------- | ---- | ---------------------------------------------------------------------- |
| One-command setup (`setup.ps1`)              | ✅   | Cài hook + kiểm tra env + tạo artifacts                                |
| Pre-commit auto-format                       | ✅   | Prettier + PSAnalyzer + dotnet format                                  |
| Pre-push full governance                     | ✅   | 6-category scan trước mỗi push                                         |
| `/chat-to-pr` single-entry auto-loop         | ✅   | 10-step loop, max 3 retries                                            |
| Teams + Discord notify (parallel, env-gated) | ✅   | Success + Fail + Pending                                               |
| `lint-skills.ps1` skill validation           | ✅   | YAML frontmatter check toàn bộ catalog                                 |
| No PSAnalyzer (Windows CI)                   | ⚠️   | format-staged-files.ps1 skips PS linting khi không có PSScriptAnalyzer |
| E2E evidence attach                          | ⚠️   | Manual (`/pr-evidence`), không auto                                    |

**Score: 8 — Very good automation; PSAnalyzer gap and manual E2E are known trade-offs**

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
| Pre-push governance check (automated) | ✅   | 6 categories, Warn/Error modes                  |
| Lint-skills automated                 | ✅   | 63 files validated                              |
| dotnet testing (if .NET present)      | ✅   | Conditional check in pre-push                   |
| Hook unit tests                       | ❌   | Không có test cho validate-command, secret-scan |
| Skill content correctness             | ❌   | No automated accuracy tests                     |
| E2E optional                          | ⚠️   | Playwright available but not auto-run           |

**Score: 7.5 — Good governance checks; no unit tests for hooks is the primary gap**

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

> **Nhận xét:** Hệ thống ở mức **Production-Ready** với nền tảng governance tốt. Điểm thấp nhất là Testability — không có unit tests cho hooks. Điểm cải thiện ưu tiên: viết Pester tests cho `validate-command.ps1` và `secret-scan-hook.ps1`.

---

## 5. Hướng dẫn sử dụng nhanh (Quick-Start Usage Guide)

### Bước 0 — Yêu cầu

- Windows 10/11 hoặc Windows Server 2019+
- PowerShell 7+ (`pwsh`) + Windows PowerShell 5.1 (`powershell`)
- Git 2.x
- `gh` CLI (GitHub CLI) — khuyến nghị
- VS Code với extension **GitHub Copilot Chat**

### Bước 1 — Cài hook (một lần sau khi clone)

```powershell
cd <repo-root>
.github\scripts\setup.ps1
```

Script sẽ:

1. Set `core.hooksPath = .github/hooks` trong `.git/config`
2. Kiểm tra `pwsh`, `powershell`, `gh` có sẵn
3. Tạo `.artifacts/` nếu chưa có

### Bước 2 — (Tùy chọn) Cấu hình webhook notify

```powershell
# Đặt trong session PowerShell — KHÔNG commit vào code
$env:TEAMS_WEBHOOK_URL   = "<Power Automate Workflow webhook URL>"
$env:DISCORD_WEBHOOK_URL = "<https://discord.com/api/webhooks/ID/TOKEN>"
```

Nếu không đặt → loop silent-skip, không lỗi.

### Bước 3 — Chạy auto-loop

```text
/chat-to-pr requirement="<yêu cầu của bạn>" branch_slug=<ten-branch> risk_class=low
```

Ví dụ:

```text
/chat-to-pr requirement="Add input validation to the CreateAccount endpoint to reject empty names" branch_slug=fix-account-validation risk_class=medium
```

Loop sẽ tự động:

1. Phân tích yêu cầu và tìm file liên quan
2. Viết plan (lưu vào `.github/plans/tasks/`)
3. Implement thay đổi nhỏ nhất
4. Review (block nếu HIGH/CRITICAL security finding)
5. Chạy lint + governance check
6. Commit + push lên `copilot/<branch_slug>`
7. Tạo PR trên GitHub (không auto-merge)
8. Gửi notify tới Teams + Discord (nếu env đặt)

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

### Bước 5 — Kiểm tra governance trước khi push thủ công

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

**Q: Hook không chạy sau khi clone?**  
A: Chạy `.github\scripts\setup.ps1` một lần. Git cần `core.hooksPath` trỏ tới `.github/hooks`.

**Q: `pre-push` báo lỗi ExecutionPolicy?**  
A: Pre-push và pre-commit đã có `-ExecutionPolicy Bypass` (fixed 2026-05-19). Nếu vẫn lỗi, chạy:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
```

**Q: Loop dừng với `[BLOCKED]` mà không có PR?**  
A: Có HIGH/CRITICAL security finding ở bước Review. Đọc PLAN_FILE → section `## BLOCKED (review)` → fix thủ công → re-run `/chat-to-pr`.

**Q: Notify không gửi Discord/Teams?**  
A: Kiểm tra env var `DISCORD_WEBHOOK_URL` / `TEAMS_WEBHOOK_URL` đã set chưa. Loop silent-skip khi unset — không phải lỗi. Xem `$LASTEXITCODE` của `post-discord.ps1`.

**Q: `validate-command.ps1` trước đây có block command không?**  
A: Không — có bug `$input` (PS automatic variable) khiến stdin không đọc được. Fixed ngày 2026-05-19 (commit 474345e). Kiểm tra bằng cách pipe `{"tool_input":{"command":"git push --force"}}` → phải exit 2.

**Q: Muốn thêm agent mới?**  
A: Copy `.github/agents/_template.agent.md` → fill fields → add entry vào `agent-catalog.md` và `skills-index.md`.

---

## 7. Disaster Recovery & Business Continuity (DR/BCP)

> Phạm vi: local-user foundation phase. Package không lưu dữ liệu sản xuất. DR tập trung vào khả năng phục hồi cấu hình và hook integrity.

### 7.1 RPO / RTO targets (local)

| Tình huống | RPO | RTO | Phương án phục hồi |
|---|---|---|---|
| Mất hook files | 0 (git) | < 5 phút | `git checkout HEAD .github/hooks/` |
| Hook bị tamper (T10) | 0 (manifest) | < 5 phút | Phát hiện tự động; `git diff .github/hooks/`; revert + `setup.ps1 -UpdateHashes` |
| MCP server unreachable | N/A | < 10 phút | Session-start-check warn; fallback: manual governance checklist từ `blocked-rules.md` |
| AI platform down | N/A | Manual | Pre-push hooks vẫn chạy độc lập; dùng prompts như checklist thủ công |
| Mất toàn bộ repo local | n * commit-freq | < 15 phút | Clone lại từ remote (GitHub); `setup.ps1` restore config |

### 7.2 Backup policy

- **Source of truth:** GitHub remote (remote = backup).
- **Hooks & config:** Version-controlled; không có state ngoài git.
- **Plans:** `.github/plans/tasks/*.md` — commit thường xuyên, không để local-only > 1 ngày.
- **Secrets / env vars:** Không backup — lưu trong Secret Manager hoặc local `.env` (không commit).

### 7.3 Fallback workflow khi AI không khả dụng

```
1. git pull origin main
2. pwsh .github/scripts/pre-push-governance-check.ps1 -Mode Warn   # kiểm tra cục bộ
3. Dùng .github/copilot/blocked-rules.md làm checklist review thủ công
4. git commit + git push (hook pre-push vẫn chạy bình thường)
5. Khi AI trở lại: /loop-health để kiểm tra state
```

### 7.4 Hook integrity recovery (T10)

Nếu `subagent-stop-review.ps1` báo tamper:

```powershell
# 1. Xem diff
git diff .github/hooks/

# 2a. Nếu thay đổi hợp lệ (bạn tự sửa):
pwsh .github/scripts/setup.ps1 -UpdateHashes

# 2b. Nếu thay đổi không rõ nguồn gốc:
git checkout HEAD -- .github/hooks/
pwsh .github/scripts/setup.ps1 -UpdateHashes
```

---

## 8. Tài liệu liên quan

| Tài liệu                                                                  | Mô tả                           |
| ------------------------------------------------------------------------- | ------------------------------- |
| [copilot-instructions.md](../copilot-instructions.md)                     | Always-on system prompt         |
| [blocked-rules.md](../copilot/blocked-rules.md)                           | Highest-priority policy         |
| [agent-catalog.md](../copilot/agent-catalog.md)                           | Danh sách agents                |
| [mcp-server-registry.md](../copilot/mcp-server-registry.md)               | Approved MCP servers            |
| [introduce/01-system-overview.md](../introduce/01-system-overview.md)     | Kiến trúc chi tiết (Vietnamese) |
| [introduce/02-huong-dan-su-dung.md](../introduce/02-huong-dan-su-dung.md) | Usage guide (Vietnamese)        |
| [introduce/04-quick-reference.md](../introduce/04-quick-reference.md)     | Daily cheat sheet               |
| [threat-model.md](threat-model.md)                                        | Trust boundary + risk model     |
| [plans/tasks/README.md](../plans/tasks/README.md)                         | Plan file naming + template     |
