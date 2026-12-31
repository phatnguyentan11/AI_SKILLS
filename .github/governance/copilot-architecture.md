# Copilot Architecture

Purpose: define the standalone `.github/` package layout for GitHub Copilot customization.

## Active Copilot Files

| Layer | Location | Purpose |
| --- | --- | --- |
| Repository instructions | `.github/copilot-instructions.md` | Always-on project rules and banking gates |
| File/task instructions | `.github/instructions/**/*.instructions.md` | Conditional rules for paths, file types, or task domains |
| Prompt files | `.github/prompts/**/*.prompt.md` | Reusable slash-command style workflows |
| Custom agents | `.github/agents/**/*.agent.md` | Persistent personas such as planner, tester, reviewer, security reviewer |
| Agent skills | `.github/skills/*/SKILL.md` | Curated domain capabilities, reviewed for governance |
| Agent hooks | `.github/hooks/` | `approved-rule`, `governance-rule`, `secret-rule`; wired by `governance-hooks.json` |
| Governance check | `.github/scripts/pre-push-governance-check.ps1` (run manually or by CI `governance-check.yml`) | Package structure, secret scan, and conditional .NET restore/build/format/test/audit |

## Supporting Files

| Layer | Location | Purpose |
| --- | --- | --- |
| Copilot knowledge base | `.github/governance/**/*.md` | RAG-friendly guidance for workspace retrieval |
| Reference knowledge | `.github/governance/references/**/*.md` | Sanitized deeper guidance migrated from reference packages |
| External context governance | `.github/governance/*mcp*.md`, `.github/governance/*knowledge*.md`, `.github/governance/deep-research-playbook.md` | MCP, internal knowledge, and research source controls |
| Package docs base | `.github/docs/**/*.md` | Delivery log, changelog, current package docs |

## Placement Rules

- Put always-on rules in `.github/copilot-instructions.md`.
- Put path-specific or task-specific rules in `.github/instructions/*.instructions.md`.
- Put reusable workflows in `.github/prompts/*.prompt.md`.
- Put persistent role/persona behavior in `.github/agents/*.agent.md`.
- Put reviewed, safe, reusable capabilities in `.github/skills/<skill>/SKILL.md`.
- Put agent hooks in `.github/hooks/`.
- Put auditable governance scripts in `.github/scripts/`.
- Put explanatory docs, catalogs, and assessment in `.github/governance/`.
- Put long-form sanitized references in `.github/governance/references/`, not inside skill folders.
- Put package delivery documentation in `.github/docs/`.

## Independence Rules

- This `.github/` folder must not depend on external local folders.
- Do not reference removed source folders, legacy drafts, or repo-root docs.
- Do not copy shell scripts, generated assets, credentials, or tool-specific automation into skills unless separately audited.
- Skills should be Markdown-only unless a bank-approved owner explicitly accepts tool/script risk.

## Current Structure

```text
.github/
  copilot-instructions.md
  instructions/
  prompts/
  agents/
  skills/
  hooks/
  scripts/
  governance/
    references/
  docs/
```

## Retrieval Keywords

Copilot architecture, standalone `.github`, instructions files, prompt files, custom agents, agent skills, banking-grade engineering, docs base, RAG knowledge base.
