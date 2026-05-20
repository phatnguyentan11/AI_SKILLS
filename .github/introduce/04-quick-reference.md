# Quick reference

Cheat sheet cho developer dùng Project AI hằng ngày.

## One-liner

```text
/chat-to-pr requirement="<paste hoặc path/to/req.md>" branch_slug=<short-kebab> risk_class=<low|medium|high|regulated>
```

Loop chạy: intake → analyze → plan → implement → review → test → commit → push → PR → notify (Teams + Discord, env-gated) → **STOP** (no auto-merge).

## Setup commands

| Việc                                  | Lệnh                                                                                                           |
| ------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Cài hook local                        | `.github\scripts\setup.ps1`                                                                                    |
| Cài strict local mode                 | `.github\scripts\setup.ps1 -Strict`                                                                            |
| Chạy governance check                 | `powershell -NoProfile -ExecutionPolicy Bypass -File .github\scripts\pre-push-governance-check.ps1 -Mode Warn` |
| Lint skill catalog                    | `pwsh -File .github\scripts\lint-skills.ps1`                                                                   |
| Verify MCP servers                    | `pwsh -File .github\skills\mcp-integration-governance\scripts\verify-mcp.ps1`                                  |
| Export audit log (governance forward) | `pwsh -File .github\scripts\audit-export.ps1`                                                                  |
| Format staged files (manual)          | `pwsh -File .github\scripts\format-staged-files.ps1`                                                           |

## Env vars (webhook notify — optional)

| Env var               | Bắt buộc    | Dùng cho                                                                                                               |
| --------------------- | ----------- | ---------------------------------------------------------------------------------------------------------------------- |
| `TEAMS_WEBHOOK_URL`   | Không       | Power Automate Workflow webhook (Logic Apps / powerautomate.com). Không dùng classic O365 connector (deprecated 2024). |
| `DISCORD_WEBHOOK_URL` | Không       | `discord.com/api/webhooks/<id>/<token>` từ channel Integrations.                                                       |
| `GH_TOKEN`            | Khuyến nghị | `gh` CLI; hoặc dùng `gh auth login`.                                                                                   |

Cả hai webhook env cùng bỏ trống → loop silent-skip notify (không lỗi).

## Prompt map (30 prompts)

```mermaid
mindmap
  root((Prompts))
    Auto-loop
      /chat-to-pr (default)
      /auto-loop (deferred)
      /loop-health
    Understand
      /scout
      /analyze-code
      /explain-code
      /ask
    Plan
      /plan
      /banking-plan
      /architecture-research
      /deep-research
    Build
      /implement
      /fix
      /devloop
      /git
    Verify
      /test
      /logic-check
    Review
      /review
      /line-review
      /autofix-review-comments
    Docs
      /docs-update
      /docs-base-update
    Evidence + MCP
      /pr-evidence
      /mcp-bootstrap
      /mcp
      /db-schema-context
      /azure-devops-intake
    Notify
      /notify-teams
      /notify-discord
```

## Agent map (11 agents + `_template`)

| Nhu cầu                                       | Agent                             |
| --------------------------------------------- | --------------------------------- |
| Hiểu kiến trúc, dependency, blast radius      | `system-analyst`                  |
| Lập kế hoạch, phase, risk, rollback           | `planner`                         |
| Tìm context, file, symbol                     | `researcher`                      |
| Chọn check/test, phân tích test fail          | `tester`                          |
| E2E browser test + artifact `.artifacts/e2e/` | `e2e-tester`                      |
| Trace bug, root cause, fix tối thiểu          | `debugger`                        |
| Review code quality                           | `code-reviewer`                   |
| Review security/privacy/audit                 | `security-reviewer`               |
| Cập nhật docs / changelog / log               | `docs-manager`                    |
| Nghiên cứu kiến trúc có nguồn                 | `research-architect`              |
| Điều phối cloud-loop                          | `cloud-orchestrator` _(deferred)_ |

## Skill map (19 skills, Anthropic 3-level)

| Domain              | Skills                                                                                            |
| ------------------- | ------------------------------------------------------------------------------------------------- |
| Governance          | `banking-grade-engineering`, `planning-governance`, `secure-code-review`, `docs-base-maintenance` |
| Code & architecture | `aspnet-core-governance`, `backend-api-governance`, `system-analysis`, `business-logic-analysis`  |
| Data                | `database-data-integrity`                                                                         |
| Test & verification | `dotnet-testing`, `testing-verification`, `root-cause-debugging`                                  |
| Release & ops       | `release-devops-governance`, `cloud-agent-runbook`                                                |
| Integration         | `mcp-integration-governance`, `deep-research-governance`                                          |
| E2E + notify        | `e2e-evidence`, `teams-notify`, `discord-notify`                                                  |

## Decision tree

```mermaid
flowchart TD
    A["Bạn đang làm gì?"] --> B{"Muốn chạy một lệnh<br/>từ requirement → PR?"}
    A --> C{"Chưa hiểu code?"}
    A --> D{"Cần sửa thủ công?"}
    A --> E{"Đã sửa xong?"}
    A --> F{"Cần docs?"}
    A --> G{"Cần ping / evidence?"}

    B -- "Có" --> B1["/chat-to-pr"]
    C --> C1["/scout + system-analyst"]
    C --> C2["/analyze-code"]
    D --> D1["/banking-plan trước"]
    D1 --> D2["/implement sau khi duyệt"]
    E --> E1["/test"]
    E1 --> E2["/line-review"]
    F --> F1["/docs-update hoặc /docs-base-update"]
    G --> G1["/notify-teams · /notify-discord"]
    G --> G2["/pr-evidence (Playwright)"]
```

## Good request templates

End-to-end auto-loop:

```text
/chat-to-pr requirement="Thêm rate-limit 60 req/min cho POST /v1/transfers, fail-closed, ghi audit log không leak PII." branch_slug=transfers-rate-limit risk_class=high
```

Analyze:

```text
/analyze-code Hãy đọc flow hiện tại, liệt kê entry point, service, repository, data contract, side effect, test và blast radius.
```

Plan:

```text
/banking-plan Hãy lập plan thay đổi. Bao gồm scope, files, risk, rollback, verification và docs impact. Không implement trước khi tôi duyệt.
```

Review:

```text
/line-review Review từng dòng thay đổi. Ưu tiên security, privacy, data integrity, logging, exception, missing tests và docs impact.
```

Docs:

```text
/docs-base-update Cập nhật docs base, changelog và delivery log cho thay đổi này. Ghi rõ verification, rollback và residual risk.
```

Notify thủ công:

```text
/notify-teams pr_url=https://github.com/o/r/pull/123 title="feat(transfers): rate-limit" risk_class=high summary="60 req/min, fail-closed."
/notify-discord pr_url=https://github.com/o/r/pull/123 title="feat(transfers): rate-limit" risk_class=high summary="60 req/min, fail-closed."
```

## Safety checklist

- Read before plan · Plan before edit · Verify before done · Review changed lines before summary · Update docs after behavior/setup/policy changes.
- **Never auto-merge.** Never `git push --force`. Never `--no-verify`. Never `bypassPermissions`.
- **Never expose** secrets, tokens, webhook URLs, PAN/CVV/PIN/OTP, PII, account/card/customer IDs, internal bank identifiers, hoặc production data — trong code, log, prompt, test, screenshot, commit.
- **Never** tạo helper / serializer / DI-config pattern / logging wrapper / HTTP client mới trước khi search component đã được duyệt (`agent-catalog`, `skills-index`, `prompt-catalog`).
- **Never** bật MCP server ngoài `mcp-server-registry.md`; không `--allow-unrestricted-file-access`.
- Webhook URL chỉ đọc từ env; redactor `teams-notify` / `discord-notify` tự cắt PAN/CVV/token/email, cap 4 KB.
- STOP loop khi gặp BR-\* hit, secret-scan hit, HIGH/CRITICAL finding — báo lên, không tự fix.

## Must-read files

| File                                                                             | Vai trò                                  |
| -------------------------------------------------------------------------------- | ---------------------------------------- |
| `.github/copilot-instructions.md` + `AGENTS.md`                                  | Luật nền always-on                       |
| `.github/copilot/blocked-rules.md`                                               | Rule cấm trung tâm (BR-\*)               |
| `.github/copilot/copilot-architecture.md`                                        | Kiến trúc package                        |
| `.github/copilot/workflow-playbook.md`                                           | Delivery flow                            |
| `.github/copilot/how-to-trigger-auto-loop.md`                                    | Path A/B/C trigger                       |
| `.github/copilot/agent-runtime-policy.md`                                        | Runtime policy cho subagent              |
| `.github/copilot/mcp-server-registry.md`                                         | MCP server được duyệt                    |
| `.github/copilot/agent-catalog.md` · `prompt-catalog.md` · `skills-index.md`     | Catalog 3 loại component                 |
| `.github/prompts/chat-to-pr.prompt.md`                                           | Entry point chính                        |
| `.github/scripts/pre-push-governance-check.ps1` · `lint-skills.ps1`              | Local governance                         |
| `.github/docs/project-docs-base.md` · `project-changelog.md` · `threat-model.md` | Technical docs base + changelog          |
| `.github/plans/README.md`                                                        | Plan-folder conventions + per-task index |
