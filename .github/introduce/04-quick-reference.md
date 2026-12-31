# Quick reference

Cheat sheet cho developer dùng Project AI hằng ngày, với GitHub Copilot hoặc Claude Code.

## One-liner (Planner → /implement)

```text
# Bước 1: Planner agent
Create a plan for: <yêu cầu> risk_class=<low|medium|high|regulated>

# Bước 2: Sau khi duyệt
/implement plan_file=.github/plans/<timestamp>-<slug>/
```

Flow: analyze → plan → **APPROVED** → implement → review → test → docs → báo cáo.

## Setup commands

| Việc                                  | Lệnh                                                                                                           |
| ------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Cài / nâng cấp / gỡ | Nhờ AI theo `INSTALL.md` |
| Chạy governance check                 | `powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn` |
| Lint skill và agent | `powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\lint-skills.ps1` |
| Sinh lại bản Claude Code | `powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\sync-claude.ps1` |
| Đóng dấu plan đã duyệt | `powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\approve-plan.ps1 -PlanSlug <slug>` |
| Test 3 agent hook | `powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\tests\governance-selftest.ps1` |

## Env vars (webhook notify — optional)

| Env var               | Bắt buộc | Dùng cho                                                                                                               |
| --------------------- | -------- | ---------------------------------------------------------------------------------------------------------------------- |
| `TEAMS_WEBHOOK_URL`   | Không    | Power Automate Workflow webhook (Logic Apps / powerautomate.com). Không dùng classic O365 connector (deprecated 2024). |
| `DISCORD_WEBHOOK_URL` | Không    | `discord.com/api/webhooks/<id>/<token>` từ channel Integrations.                                                       |

Cả hai webhook env cùng bỏ trống → notify silent-skip (không lỗi).

## Command map

```mermaid
mindmap
  root((Lệnh))
    Delivery
      Planner agent
      /devloop
    Understand
      /system-analysis
    Plan
      /planning-governance
      /deep-research-governance
    Build
      /implement
      /root-cause-debugging
    Verify
      /testing-verification
      /business-logic-analysis
    Review
      /secure-code-review
    Docs
      /docs-base-maintenance
    MCP
      /mcp-integration-governance
      /db-schema-context
      /azure-devops-intake
    Notify
      /teams-notify
      /discord-notify
```

## Agent map (10 agents)

| Nhu cầu                                       | Agent                  |
| --------------------------------------------- | ---------------------- |
| Hiểu kiến trúc, dependency, blast radius      | `system-analyst`       |
| Lập kế hoạch, phase, risk, rollback           | `planner`              |
| Tìm context, file, symbol                     | `researcher`           |
| Chọn check/test, phân tích test fail          | `tester`               |
| E2E browser test + artifact `.artifacts/e2e/` | `e2e-tester`           |
| Trace bug, root cause, fix tối thiểu          | `debugger`             |
| Review code quality                           | `code-reviewer`        |
| Review security/privacy/audit                 | `security-reviewer`    |
| Cập nhật docs / changelog / log               | `docs-manager`         |
| Nghiên cứu kiến trúc có nguồn                 | `research-architect`   |
| Điều phối toàn luồng                          | Planner → `/implement` |

## Skill map (35 skills, Anthropic 3-level)

| Domain              | Skills                                                                                            |
| ------------------- | ------------------------------------------------------------------------------------------------- |
| Governance          | `banking-grade-engineering`, `planning-governance`, `secure-code-review`, `docs-base-maintenance` |
| Code & architecture | `aspnet-core-governance`, `backend-api-governance`, `system-analysis`, `business-logic-analysis`  |
| Data                | `database-data-integrity`                                                                         |
| Test & verification | `dotnet-testing`, `testing-verification`, `root-cause-debugging`                                  |
| Release & ops       | `release-devops-governance`                                                                       |
| Delivery | `implement`, `devloop` |
| Integration | `mcp-integration-governance`, `deep-research-governance`, `azure-devops-intake`, `db-schema-context` |
| E2E + notify        | `e2e-evidence`, `teams-notify`, `discord-notify`                                                  |
| .NET | `csharp-refactoring`, `csharp-async`, `dotnet-best-practices`, `dotnet-design-pattern-review` |
| SQL | `sql-code-review`, `sql-optimization`, `postgresql-code-review`, `postgresql-optimization` |
| BRS & docs | `brs-document-reading`, `brs-gap-analysis`, `create-specification`, `markdown-report-charts`, `architecture-blueprint-generator` |

## Decision tree

```mermaid
flowchart TD
    A["Bạn đang làm gì?"] --> B{"Muốn chạy trọn flow<br/>từ requirement?"}
    A --> C{"Chưa hiểu code?"}
    A --> D{"Cần sửa thủ công?"}
    A --> E{"Đã sửa xong?"}
    A --> F{"Cần docs?"}
    A --> G{"Cần ping?"}

    B -- "Có" --> B1["Planner → /implement"]
    C --> C1["/system-analysis + system-analyst"]
    D --> D1["/planning-governance trước"]
    D1 --> D2["/implement sau khi duyệt"]
    E --> E1["/testing-verification"]
    E1 --> E2["/secure-code-review"]
    F --> F1["/docs-base-maintenance"]
    G --> G1["/teams-notify · /discord-notify"]
```

## Good request templates

End-to-end delivery:

```text
# Planner agent
Create a plan for: Thêm rate-limit 60 req/min cho POST /v1/transfers, fail-closed, ghi audit log không leak PII.
risk_class=high

# Sau khi duyệt
/implement plan_file=.github/plans/<timestamp>-transfers-rate-limit/
```

Analyze:

```text
/system-analysis Hãy đọc flow hiện tại, liệt kê entry point, service, repository, data contract, side effect, test và blast radius.
```

Plan:

```text
/planning-governance Hãy lập plan thay đổi. Bao gồm scope, files, risk, rollback, verification và docs impact. Không implement trước khi tôi duyệt.
```

Review:

```text
/secure-code-review Review từng dòng thay đổi. Ưu tiên security, privacy, data integrity, logging, exception, missing tests và docs impact.
```

Docs:

```text
/docs-base-maintenance Cập nhật docs base, changelog và delivery log cho thay đổi này. Ghi rõ verification, rollback và residual risk.
```

Notify thủ công:

```text
/teams-notify pr_url=https://github.com/o/r/pull/123 title="feat(transfers): rate-limit" risk_class=high summary="60 req/min, fail-closed."
/discord-notify pr_url=https://github.com/o/r/pull/123 title="feat(transfers): rate-limit" risk_class=high summary="60 req/min, fail-closed."
```

## Safety checklist

- Read before plan · Plan before edit · Verify before done · Review changed lines before summary · Update docs after behavior/setup/policy changes.
- **Never auto-merge.** Never `git push --force`. Never `--no-verify`. Never `bypassPermissions`.
- **Never expose** secrets, tokens, webhook URLs, PAN/CVV/PIN/OTP, PII, account/card/customer IDs, internal bank identifiers, hoặc production data — trong code, log, prompt, test, screenshot, commit.
- **Never** tạo helper / serializer / DI-config pattern / logging wrapper / HTTP client mới trước khi search component đã được duyệt (`agent-catalog`, `skills-index`, `prompt-catalog`).
- **Never** bật MCP server ngoài `mcp-server-registry.md`; không `--allow-unrestricted-file-access`.
- Webhook URL chỉ đọc từ env; redactor `teams-notify` / `discord-notify` tự cắt PAN/CVV/token/email, cap 4 KB.
- STOP khi gặp BR-\* hit, secret hit, HIGH/CRITICAL finding — báo lên, không tự fix.

## Must-read files

| File                                                                             | Vai trò                                  |
| -------------------------------------------------------------------------------- | ---------------------------------------- |
| `.github/copilot-instructions.md` + `AGENTS.md`                                  | Luật nền always-on                       |
| `.github/governance/blocked-rules.md`                                               | Rule cấm trung tâm (BR-\*)               |
| `CLAUDE.md`, `.claude/settings.json` | Cửa vào và hook của Claude Code |
| `.github/docs/system-overview.md`                                        | Kiến trúc package                        |
| `.github/skills/planning-governance/references/workflow-playbook.md`                                           | Delivery flow                            |
| `.github/governance/agent-runtime-policy.md`                                        | Runtime policy cho subagent              |
| `.github/governance/mcp-server-registry.md`                                         | MCP server được duyệt                    |
| `.github/governance/agent-catalog.md` · `prompt-catalog.md` · `skills-index.md`     | Catalog 3 loại component                 |
| `.github/agents/planner.agent.md` · `.github/skills/implement/SKILL.md`        | Delivery chính                           |
| `.github/scripts/pre-push-governance-check.ps1` · `lint-skills.ps1`              | Governance check                         |
| `.github/docs/project-docs-base.md` · `project-changelog.md` · `threat-model.md` | Technical docs base + changelog          |
| `.github/hooks/governance-hooks.json` | Cấu hình 3 agent hook |
