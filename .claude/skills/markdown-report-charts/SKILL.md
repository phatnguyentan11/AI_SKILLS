---
name: markdown-report-charts
description: "Write analysis/review/gap reports as Markdown with Mermaid charts and diagrams (pie, bar/line xychart, flowchart, sequence, gantt) that render on GitHub and in VS Code - no Python, no image generation. Use when the user asks for a report, summary document, review write-up, or a chart/diagram inside Markdown."
---

<!-- Generated from .github/skills/markdown-report-charts/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# markdown-report-charts

## When to use

Any Markdown deliverable: BRS gap report, code/performance review report, system/flow explanation, status summary, test evidence summary.

## Hard rules

- Charts are **Mermaid code blocks** only. Never generate PNG/SVG with Python/matplotlib or external chart services.
- Every number in a chart must come from data in the report (table or counted list). Put the source table right next to the chart.
- Diagrams show the **real** flow found in code/BRS (cite `file:line` or `<sheet>!R<row>`), not an idealised one.
- No PAN/CVV/PIN/OTP/password/token/account-id/customer-id or production data in reports.
- Save where the task says; defaults: BRS/CR work → `docs/tasks/<task>/reports/`, system docs → `docs/system/`.

## Report skeleton

```markdown
# <Title>

| Field | Value |
| ----- | ----- |
| Date | YYYY-MM-DD |
| Scope | <BRS / services / files> |
| Sources | <files read, with versions> |

## 1. Summary
<3-5 bullets: verdict, counts, top risks> + one chart

## 2. Findings
<table: ID | Severity/Status | Item | Evidence | Recommendation>

## 3. Details
<one subsection per important finding>

## 4. Risks & open questions

## 5. Next steps

## Appendix - evidence / method / limits
```

## Mermaid patterns

Status share:

```mermaid
pie showData
    title Gap status
    "Done" : 18
    "Partial" : 4
    "Missing" : 3
```

Counts per category (bar; add `line [...]` for a trend):

```mermaid
xychart-beta
    title "Findings by severity"
    x-axis ["CRITICAL", "HIGH", "MEDIUM", "LOW"]
    y-axis "Count" 0 --> 10
    bar [1, 3, 6, 2]
```

Request flow across services:

```mermaid
sequenceDiagram
    autonumber
    participant App as Mobile App
    participant Api as deposit-service
    participant Db as PostgreSQL
    App->>Api: POST /api/1.0/biometric/check/face-authen
    Api->>Db: Dapper query / DB function
    Db-->>Api: result
    Api-->>App: 200 / error code
```

Architecture / components (use subgraphs instead of experimental `C4Context`):

```mermaid
flowchart LR
    subgraph Client
        App["Mobile App"]
    end
    subgraph Services
        Gw["api-gateway"] --> Depo["deposit-service"]
    end
    App --> Gw
    Depo --> Db[("PostgreSQL")]
```

Plan / timeline: `gantt` with `dateFormat YYYY-MM-DD` and one `section` per phase.

## Mermaid pitfalls

- Quote labels that contain spaces, `()`, `:`, `/`, `-`, or Vietnamese: `A["Đăng ký sinh trắc"]`.
- Node ids: ASCII letters/digits only; never use `end` as an id.
- `pie` values must be > 0 — omit empty categories.
- `xychart-beta`: x-axis labels quoted, bar values count must equal label count, y-axis max ≥ largest value.
- Keep one diagram ≤ ~25 nodes; split otherwise.

## Rendering

GitHub renders Mermaid natively. VS Code Markdown preview needs the `bierner.markdown-mermaid` extension. Export to Word/PDF is out of scope for this skill.
