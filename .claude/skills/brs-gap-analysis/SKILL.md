---
name: brs-gap-analysis
description: "Compare a BRS/CR document with the .NET source code and report what is Done, Partial, Missing or Unclear, with BRS cell citations and file:line evidence. Use when asked whether a BRS/CR/change has been fully implemented, what is still missing, or to build a requirement-to-code traceability matrix. Analysis only - never edits code."
---

<!-- Generated from .ai/skills/brs-gap-analysis/SKILL.md by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->

# brs-gap-analysis

## When to use

"Phân tích BRS ... đã implement hết chưa", "còn thiếu gì", "trace requirement to code", CR impact check before planning.

## Hard rules

- Analysis only. Do not edit `src/`. A fix for a gap is a separate task → `planning-governance`.
- **Done needs evidence**: a `file:line` that implements the rule. No evidence → not Done.
- Never guess. If the BRS is ambiguous or contradicts itself → `Unclear` + a question for BA.
- No business suggestions (BR-REQ-002): do not propose a rule, an option or a default. Report BRS holes in logic, permissions, security, privacy and data with `requirement-clarification`, then wait for an updated BRS.
- Don't copy customer data from BRS sample sheets (see `brs-document-reading` hard rules).
- Reuse: `brs-document-reading` (read), `system-analysis` (find the flow), `business-logic-analysis` (rules/state), `markdown-report-charts` (report).

## Steps

1. **Read the BRS** with `brs-document-reading`. Open `_index.md`, then the change-history sheet first.
2. **Fix the scope** of the change: which version/date, which sheets, "As is → To be" rows. If change marks are color-only, say so and ask.
3. **Extract requirements** into a list, one atomic, testable rule per row:
   `REQ-<sheet>-<nn>` · source `<sheet>!R<row>` · type (API / field / validation / business rule / error code / UI / config / DB) · short statement.
   API sheets usually give: endpoint, consumer/provider system, request/response fields, mandatory flags, error codes.
4. **Locate the code** for each requirement in `src/`:
   - Endpoint → controller route attribute → service method → repository (Dapper SQL) → DB function in the database scripts folder.
   - Field → request/response model property, mapping, validation, SQL column.
   - Error code/message → existing Resource `*_MSG` / constant, and where it is returned.
   - Config/LOV → `appsettings*.json`, deployment and environment config.
   Search by route text, field names (camelCase/PascalCase/snake_case variants), Vietnamese/English labels, error codes.
5. **Classify** each requirement:

   | Status | Meaning |
   | ------ | ------- |
   | Done | Implemented as specified; evidence `file:line` |
   | Partial | Exists but differs (missing field, wrong mandatory flag, different error code, missing branch) — state the exact difference |
   | Missing | No implementation found after searching the listed locations — state where you searched |
   | Unclear | BRS ambiguous/contradictory or `#REF!` — question for BA |
   | Out of scope | Belongs to another system (FE, Core, 3rd party) — name it |

6. **Report** with `markdown-report-charts`. Default path: `docs/tasks/<task>/reports/<yyyyMMdd>-gap-<brs-short-name>.md`.

## Report skeleton

1. Summary: totals per status + pie chart; top risks.
2. Scope: BRS file, version, sheets read, services/solutions searched.
3. Traceability matrix: `| REQ | Source | Requirement | Status | Evidence / difference |`.
4. Missing & Partial detail: per item — impact, suggested change location (`file` / layer), effort hint (S/M/L).
5. Questions for BA: Unclear items and BRS holes, each with cell, what is missing, what breaks, neutral question.
6. Limits of this analysis (unreadable cells, color-only marks, services not checked).

## Done criteria

Every BRS requirement in scope appears in the matrix exactly once; every `Done` and `Partial` row has `file:line`; every `Missing` row says where it searched.
