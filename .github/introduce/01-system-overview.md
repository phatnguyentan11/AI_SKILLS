# System overview

Project AI là một **AI development operating layer** nằm trong `.github/`. Nó không phải chatbot service, không phải model gateway, không phải runtime backend. Nó là bộ luật, workflow, prompt, agent, skill, docs, local hook **và một auto-loop nhẹ** để Copilot/Claude Code làm việc như một đồng đội kỹ thuật có kỷ luật, kết thúc ở "PR opened, awaiting human review".

> Workflow mặc định: **Planner agent** (tạo plan) → **Implementer PR agent** (implement + open PR); Teams + Discord notify; không auto-merge.

## Big picture

```mermaid
flowchart TB
    User["Developer / Tech Lead"] --> Chat["Copilot Chat / Claude Code"]
    Chat --> Entry["Planner agent<br/>(create plan)"]
    Entry --> Package[".github package"]

    Package --> Rules["Rules<br/>instructions + blocked-rules"]
    Package --> Playbooks["Playbooks<br/>architecture + workflow + MCP"]
    Package --> Roles["Roles<br/>agents + skills"]
    Package --> Actions["Actions<br/>prompts + scripts + hooks"]
    Package --> CI["CI/Notify<br/>workflows + Teams/Discord"]

    Rules --> Loop["Loop:<br/>analyze → plan → implement → review → test"]
    Playbooks --> Loop
    Roles --> Loop
    Actions --> Loop

    Loop --> Push["git push (pre-push governance)"]
    Push --> PR["gh pr create"]
    PR --> Notify["Teams + Discord ping<br/>(env-gated, silent-skip)"]
    Notify --> Human["STOP: human review + merge"]
    CI --> Push
```

Một câu để nhớ:

> Project AI biến Copilot từ công cụ trả lời thành một quy trình làm việc: đọc trước, plan trước, kiểm chứng trước, **dừng ở PR — không bao giờ auto-merge**.

## Package map

```mermaid
flowchart LR
    Root[".github/"] --> I["instructions/<br/>3 files"]
    Root --> C["copilot/<br/>knowledge base + MCP registry"]
    Root --> P["prompts/<br/>30 workflows"]
    Root --> A["agents/<br/>12 personas + _template"]
    Root --> S["skills/<br/>20 domain modules"]
    Root --> H["hooks/<br/>pre-commit, pre-push, 5 lifecycle ps1"]
    Root --> PS["scripts/<br/>setup, format, governance, audit, lint"]
    Root --> W["workflows/<br/>4 GitHub Actions"]
    Root --> PL["plans/<br/>per-task plan files"]
    Root --> D["docs/<br/>technical records + ADR + threat model"]
    Root --> IN["introduce/<br/>usage guide, overview, quick reference"]
    Root --> MCP[".mcp.json + .vscode/mcp.json<br/>MCP server config"]
```

## Tầng kiến trúc

```mermaid
flowchart TB
    L1["Layer 1<br/>Always-on instructions<br/>copilot-instructions.md + AGENTS.md"] --> L2["Layer 2<br/>Conditional instructions<br/>aspnet / banking / package-kb"]
    L2 --> L3["Layer 3<br/>Knowledge base<br/>copilot/*.md + MCP registry"]
    L3 --> L4["Layer 4<br/>Agents (12)<br/>planner, system-analyst, reviewer..."]
    L4 --> L5["Layer 5<br/>Skills (20)<br/>banking-grade, secure-review, testing..."]
    L5 --> L6["Layer 6<br/>Prompts (28)<br/>/plan, /review, /devloop..."]
    L6 --> L7["Layer 7<br/>Hooks + scripts + workflows<br/>pre-push, lint, governance-check"]
    L7 --> L8["Layer 8<br/>Notify channels<br/>Teams + Discord webhooks"]

    L1 -.-> G1["Banking gates + blocked-rules"]
    L4 -.-> G4["Component-first, no parallel patterns"]
    L7 -.-> G7["format + secret-scan + policy + lint-skills"]
    L8 -.-> G8["env-gated, silent-skip, redacted"]
```

## Trust boundary

Hệ thống không còn "local-only" tuyệt đối: đã có 4 GitHub Actions, CODEOWNERS, PR template, và 2 kênh notify ngoài. Tuy nhiên **không có server-side auto-merge và không có Cloud-Agent enable** trong active path.

```mermaid
flowchart LR
    Dev["Máy developer"] --> Setup["scripts/setup.ps1"]
    Setup --> Hooks["core.hooksPath = .github/hooks"]
    Hooks --> PreCommit["pre-commit<br/>format staged files"]
    Hooks --> PrePush["pre-push<br/>governance + dotnet check"]

    PrePush --> Scan["package validation<br/>frontmatter · secret-scan · blocked-rules<br/>+ lint-skills"]
    Scan --> Push["git push"]

    Push --> GH["GitHub"]
    GH --> WF["Workflows<br/>governance-check · audit-forward<br/>copilot-cloud-agent (intake-only)<br/>e2e-evidence-attach (manual)"]
    GH --> PR["PR opened<br/>CODEOWNERS review required"]

    PR --> Notify["Teams + Discord webhook<br/>(env-gated, non-blocking)"]
    PR --> Human["Human review + manual merge"]

    Cloud["Cloud Agent path"]:::deferred
    GH -. "deferred — cloud-agent path" .-> Cloud

    classDef deferred fill:#f6f8fc,stroke:#94a3b8,stroke-dasharray:4 4,color:#64748b;
```

Không bật trong active path (giữ artifact để re-enable sau):

- Cloud Coding Agent action (`uses: github/copilot-cloud-agent@v1`) — chờ org GA.
- Auto-merge, auto-attach Playwright evidence, mid-loop human-approve gate.

## Luồng delivery chuẩn (Planner → Implementer PR)

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Chat as Copilot Chat / Claude Code
    participant Agent as Local agent loop
    participant Hook as pre-push hook
    participant GH as GitHub
    participant Notify as Teams / Discord

    Dev->>Chat: Planner agent "requirement..."
    Chat->>Agent: intake + sanitize (strip prompt-injection)
    Agent->>Agent: analyze (system + business-logic skill)
    Agent->>Agent: plan (banking-grade, written into PR body)
    Agent->>Agent: implement (worktree khi có)
    Agent->>Agent: review (secure-code-review)
    Agent->>Agent: test (dotnet + lint + governance)
    Agent->>Hook: git push copilot/<slug>
    Hook->>GH: governance + secret-scan PASS
    Agent->>GH: gh pr create (base = default branch)
    Agent->>Notify: post sanitized card (nếu env set)
    Notify-->>Dev: PR URL + risk + 1-line plan
    GH->>Dev: STOP — human review + merge
```

## Hệ thống bảo vệ điều gì

| Rủi ro                                | Cách package giảm rủi ro                                                         |
| ------------------------------------- | -------------------------------------------------------------------------------- |
| AI sửa code không hiểu flow           | Bắt đọc context, trace flow, phân tích blast radius (`system-analyst`, `/scout`) |
| AI tạo pattern mới lung tung          | Component-first, blocked-rules, centralized DI/config guidance                   |
| AI bỏ qua security/privacy            | Banking gates, `secure-code-review`, `secret-scan-hook`, blocked data rules      |
| AI nói xong nhưng không test          | Evidence-required, `testing-verification`, `dotnet-testing`, delivery log        |
| Docs bị lệch implementation           | Docs base, `project-changelog.md`, `feature-delivery-log.md`                     |
| Prompt-injection từ requirement paste | Planner agent strip control chars + injection markers, treat as data             |
| Secret/PII rò qua webhook             | `teams-notify` / `discord-notify` redact PAN/CVV/token/email, cap 4 KB           |
| Cloud-Agent rủi ro chưa được duyệt    | Action block ẩn; chỉ chạy intake dispatcher cho đến khi org GA + approval        |

## Đọc theo vai trò

```mermaid
flowchart TD
    Start["Bạn là ai?"] --> Dev{"Developer"}
    Start --> Lead{"Tech lead / Architect"}
    Start --> Reviewer{"Reviewer / Security"}
    Start --> Ops{"DevOps / On-call"}

    Dev --> D1["02-huong-dan-su-dung.md"]
    Dev --> D2["04-quick-reference.md"]
    Dev --> D3["Planner + Implementer PR agents"]
    Lead --> L1["01-system-overview.md"]
    Lead --> L2["copilot/copilot-architecture.md"]
    Lead --> L3["docs/project-docs-base.md"]
    Reviewer --> R1["copilot/blocked-rules.md"]
    Reviewer --> R2["docs/threat-model.md"]
    Reviewer --> R3["docs/feature-delivery-log.md"]
    Ops --> O1["copilot/how-to-trigger-auto-loop.md"]
    Ops --> O2["skills/cloud-agent-runbook/SKILL.md"]
```

## Thành phần chính

| Thành phần                                      | Vai trò                                                              |
| ----------------------------------------------- | -------------------------------------------------------------------- |
| `.github/copilot-instructions.md` + `AGENTS.md` | Luật nền always-on cho Copilot, Claude Code, Cursor, Codex CLI       |
| `.github/copilot/blocked-rules.md`              | Rule cấm trung tâm (BR-\*) — ưu tiên cao nhất                        |
| `.github/copilot/*.md`                          | Playbook, MCP registry, agent/prompt/skill catalog, assessment       |
| `.github/instructions/*.instructions.md`        | Rule có `applyTo` theo path (ASP.NET, banking, package-kb)           |
| `.github/prompts/*.prompt.md` (28)              | Slash-command workflows; dùng `/devloop` cho full loop                           |
| `.github/agents/*.agent.md` (12)                | Persona chuyên biệt (planner, system-analyst, reviewer, tester, …)   |
| `.github/skills/*/SKILL.md` (20)                | Năng lực domain theo Anthropic Agent Skills 3-level                  |
| `.github/hooks/*`                               | `pre-commit`, `pre-push`, 5 hook ps1 cho PreToolUse/PostToolUse/Stop |
| `.github/scripts/*.ps1`                         | `setup`, `pre-push-governance-check`, `lint-skills`, `audit-export`  |
| `.github/workflows/*.yml`                       | governance-check · audit-forward · agent-task-intake · e2e-evidence  |
| `.github/plans/`                                | Per-task plan files (committed as PR audit trail)                    |
| `.github/docs/`                                 | Docs base · changelog · delivery log · ADR · threat model            |
| `.github/introduce/`                            | Usage guide, overview, quick reference, HTML slides                  |
| `.mcp.json` + `.vscode/mcp.json`                | MCP server config; active: `filesystem-docs`, `playwright`           |
| `.github/CODEOWNERS` + `pull_request_template`  | Server-side review hook khi PR mở                                    |

## Điều package này không làm

- Không thay thế human reviewer; **không auto-merge**, không `git push --force`, không `--no-verify`.
- Không đọc external source nếu chưa được phê duyệt; MCP chỉ dùng các server trong `mcp-server-registry.md`.
- Không bật Cloud Agent action; không auto-attach E2E evidence.
- Không chứa production model, dataset, eval harness hoặc telemetry.
- Không cho phép secret, token, PAN/CVV/PIN/OTP, PII, account data, card data, internal bank identifier hoặc production data đi vào prompt, test, docs, log, screenshot hay commit.
