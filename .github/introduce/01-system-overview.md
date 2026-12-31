# System overview

Project AI là một **AI development operating layer** nằm trong `.github/`. Nó không phải chatbot service, không phải model gateway, không phải runtime backend. Nó là bộ luật, workflow, prompt, agent, skill, docs và governance script để Copilot/Claude Code làm việc như một đồng đội kỹ thuật có kỷ luật.

> Workflow mặc định: **Planner agent** (tạo plan) → `/implement` hoặc `/devloop` (implement + review + test + docs).

## Big picture

```mermaid
flowchart TB
    User["Developer / Tech Lead"] --> Chat["Copilot Chat / Claude Code"]
    Chat --> Entry["Planner agent<br/>(create plan)"]
    Entry --> Package[".github package"]

    Package --> Rules["Rules<br/>instructions + blocked-rules"]
    Package --> Playbooks["Playbooks<br/>architecture + workflow + MCP"]
    Package --> Roles["Roles<br/>agents + skills"]
    Package --> Actions["Actions<br/>prompts + scripts"]
    Package --> CI["CI/Notify<br/>workflows + Teams/Discord"]

    Rules --> Loop["Flow:<br/>analyze → plan → implement → review → test → docs"]
    Playbooks --> Loop
    Roles --> Loop
    Actions --> Loop

    Loop --> Report["Báo cáo: file đã đổi + verification evidence"]
```

Một câu để nhớ:

> Project AI biến Copilot từ công cụ trả lời thành một quy trình làm việc: đọc trước, plan trước, kiểm chứng trước.

## Package map

```mermaid
flowchart LR
    Root[".github/"] --> I["instructions/<br/>3 files"]
    Root --> C["governance/<br/>knowledge base + MCP registry"]
    Root --> P["prompts/<br/>22 workflows"]
    Root --> A["agents/<br/>10 personas + _template"]
    Root --> S["skills/<br/>31 domain modules"]
    Root --> PS["scripts/<br/>governance, plan-gate, lint"]
    Root --> HK["hooks/<br/>approved · governance · secret"]
    Root --> W["workflows/<br/>2 GitHub Actions"]
    Root --> PL["plans/<br/>per-task plan files"]
    Root --> D["docs/<br/>technical records + ADR + threat model"]
    Root --> IN["introduce/<br/>usage guide, overview, HTML slides"]
    Root --> MCP[".mcp.json + .vscode/mcp.json<br/>trống mặc định"]
```

## Tầng kiến trúc

```mermaid
flowchart TB
    L1["Layer 1<br/>Always-on instructions<br/>copilot-instructions.md + AGENTS.md"] --> L2["Layer 2<br/>Conditional instructions<br/>aspnet / banking / package-kb"]
    L2 --> L3["Layer 3<br/>Knowledge base<br/>governance/*.md + MCP registry"]
    L3 --> L4["Layer 4<br/>Agents (10)<br/>planner, system-analyst, reviewer..."]
    L4 --> L5["Layer 5<br/>Skills (18)<br/>banking-grade, secure-review, testing..."]
    L5 --> L6["Layer 6<br/>Prompts (23)<br/>/plan, /review, /devloop..."]
    L6 --> L7["Layer 7<br/>Scripts + workflows<br/>lint, governance-check, plan-gate"]
    L7 --> L8["Layer 8<br/>Notify channels<br/>Teams + Discord webhooks"]

    L1 -.-> G1["Banking gates + blocked-rules"]
    L4 -.-> G4["Component-first, no parallel patterns"]
    L7 -.-> G7["secret-scan + policy + lint-skills (CI)"]
    L8 -.-> G8["env-gated, silent-skip, redacted"]
```

## Trust boundary

Có 3 agent hook, 2 GitHub Actions, CODEOWNERS, PR template và 2 kênh notify ngoài. Không có git hook, không có server-side auto-merge, không có Cloud-Agent.

```mermaid
flowchart LR
    Dev["Máy developer"] --> Change["Thay đổi trong working tree"]
    Change --> DevCommit["Developer tự commit / push / mở PR"]

    DevCommit --> GH["GitHub"]
    GH --> WF["Workflows<br/>governance-check<br/>exception-expiry-reminder"]
    GH --> PR["PR<br/>CODEOWNERS review required"]
    PR --> Human["Human review + manual merge"]
```

## Luồng delivery chuẩn (Planner → /implement)

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Chat as Copilot Chat / Claude Code
    participant Agent as Local agent

    Dev->>Chat: Planner agent "requirement..."
    Chat->>Agent: intake + sanitize (strip prompt-injection)
    Agent->>Agent: analyze (system + business-logic skill)
    Agent->>Agent: plan (.github/plans/<ts>-<slug>/)
    Agent-->>Dev: chờ APPROVED
    Dev->>Chat: APPROVED → /implement
    Agent->>Agent: implement
    Agent->>Agent: review (secure-code-review)
    Agent->>Agent: test (dotnet + lint + governance)
    Agent->>Agent: docs update
    Agent-->>Dev: báo cáo file đã đổi + evidence
```

## Hệ thống bảo vệ điều gì

| Rủi ro                                | Cách package giảm rủi ro                                                         |
| ------------------------------------- | -------------------------------------------------------------------------------- |
| AI sửa code không hiểu flow           | Bắt đọc context, trace flow, phân tích blast radius (`system-analyst`, `/scout`) |
| AI tạo pattern mới lung tung          | Component-first, blocked-rules, centralized DI/config guidance                   |
| AI bỏ qua security/privacy            | Banking gates, `secure-code-review`, CI secret scan, blocked data rules          |
| AI nói xong nhưng không test          | Evidence-required, `testing-verification`, `dotnet-testing`, delivery log        |
| Docs bị lệch implementation           | Docs base, `project-changelog.md`, `feature-delivery-log.md`                     |
| Prompt-injection từ requirement paste | Planner agent strip control chars + injection markers, treat as data             |
| Secret/PII rò qua webhook             | `teams-notify` / `discord-notify` redact PAN/CVV/token/email, cap 4 KB           |

## Đọc theo vai trò

```mermaid
flowchart TD
    Start["Bạn là ai?"] --> Dev{"Developer"}
    Start --> Lead{"Tech lead / Architect"}
    Start --> Reviewer{"Reviewer / Security"}

    Dev --> D1["02-huong-dan-su-dung.md"]
    Dev --> D3["Planner agent + /implement"]
    Lead --> L1["01-system-overview.md"]
    Lead --> L2["governance/copilot-architecture.md"]
    Lead --> L3["docs/project-docs-base.md"]
    Reviewer --> R1["governance/blocked-rules.md"]
    Reviewer --> R2["docs/threat-model.md"]
    Reviewer --> R3["docs/feature-delivery-log.md"]
```

## Thành phần chính

| Thành phần                                      | Vai trò                                                              |
| ----------------------------------------------- | -------------------------------------------------------------------- |
| `.github/copilot-instructions.md` + `AGENTS.md` | Luật nền always-on cho Copilot, Claude Code, Cursor, Codex CLI       |
| `.github/governance/blocked-rules.md`              | Rule cấm trung tâm (BR-\*) — ưu tiên cao nhất                        |
| `.github/governance/*.md`                          | Playbook, MCP registry, agent/prompt/skill catalog, assessment       |
| `.github/instructions/*.instructions.md`        | Rule có `applyTo` theo path (ASP.NET, banking, package-kb)           |
| `.github/prompts/*.prompt.md` (23)              | Slash-command workflows; dùng `/devloop` cho full flow               |
| `.github/agents/*.agent.md` (10)                | Persona chuyên biệt (planner, system-analyst, reviewer, tester, …)   |
| `.github/skills/*/SKILL.md` (18)                | Năng lực domain theo Anthropic Agent Skills 3-level                  |
| `.github/scripts/*.ps1`                         | `pre-push-governance-check`, `plan-gate-check`, `lint-skills`                           |
| `.github/workflows/*.yml`                       | governance-check · exception-expiry-reminder         |
| `.github/plans/`                                | Per-task plan folders                                                |
| `.github/docs/`                                 | Docs base · changelog · delivery log · ADR · threat model            |
| `.github/introduce/`                            | Usage guide, system overview, HTML slides                            |
| `.mcp.json` + `.vscode/mcp.json`                | Trống mặc định; agent dùng công cụ và MCP user tự bật           |
| `.github/CODEOWNERS` + `pull_request_template`  | Server-side review khi PR mở                                         |

## Điều package này không làm

- Không thay thế human reviewer; **không auto-merge**, không `git push --force`, không `--no-verify`.
- Không đọc external source nếu chưa được phê duyệt; MCP chỉ dùng các server trong `mcp-server-registry.md`.
- Có 3 agent hook (`approved-rule`, `governance-rule`, `secret-rule`); không có git hook, không có Cloud Agent.
- Không chứa production model, dataset, eval harness hoặc telemetry.
- Không cho phép secret, token, PAN/CVV/PIN/OTP, PII, account data, card data, internal bank identifier hoặc production data đi vào prompt, test, docs, log, screenshot hay commit.
