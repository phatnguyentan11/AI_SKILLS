# Command Catalog

Purpose: map the former prompt files to the skills that replaced them.

Copilot no longer loads `*.prompt.md` files, and Claude Code never did. Both run skills as slash commands, so one name works in both. The full text of each prompt was kept as a workflow section of its skill.

| Former command | Use now | For |
| --- | --- | --- |
| `/ask` | `/system-analysis` | Answer technical questions with repository context |
| `/analyze-code` | `/system-analysis` | Architecture, code flow, business logic, dependencies, blast radius |
| `/explain-code` | `/system-analysis` | Explain existing code and business flow |
| `/scout` | `/system-analysis` | Locate relevant files and symbols |
| `/plan` | `/planning-governance` | Create or update an implementation plan |
| `/banking-plan` | `/planning-governance` | Regulated plan with risk, rollback, approvals, verification, docs gates |
| `/implement` | `/implement` | Implement an approved plan |
| `/devloop` | Planner agent, then `/implement` | Analyze, plan, approval, implement, test, review, docs |
| `/fix` | `/root-cause-debugging` | Diagnose and fix issues |
| `/logic-check` | `/business-logic-analysis` | Business logic, edge cases, integration behavior |
| `/test` | `/testing-verification` | Find, run, and analyze tests |
| `/review` | `/secure-code-review` | Review code or recent changes |
| `/line-review` | `/secure-code-review` | Review every changed line |
| `/docs-update` | `/docs-base-maintenance` | Update project documentation |
| `/docs-base-update` | `/docs-base-maintenance` | Update `.ai/docs/` after a change |
| `/mcp` | `/mcp-integration-governance` | Select MCP tools or manual fallbacks |
| `/azure-devops-intake` | `/azure-devops-intake` | Turn an approved work item into plan inputs |
| `/db-schema-context` | `/db-schema-context` | Read-only database schema metadata |
| `/deep-research` | `/deep-research-governance` | Evidence-backed research reports |
| `/architecture-research` | `/deep-research-governance` | Compare architecture options, ADR-ready |
| `/notify-teams` | `/teams-notify` | Sanitized Adaptive Card to MS Teams |
| `/notify-discord` | `/discord-notify` | Sanitized embed to Discord |

When a skill holds several workflows, say which one you need, for example `/system-analysis explain the transfer flow`.

## Workflow Design Rules

- Keep each workflow task-specific.
- Reference `.ai/skills/planning-governance/references/workflow-playbook.md` instead of duplicating all workflow rules.
- `#codebase` means workspace search: Copilot has it built in; Claude Code uses its search tools.
- Ask about everything unclear and restate until the user confirms (BR-REQ-001).
- Report verification evidence.

## Retrieval Keywords

slash commands, skills, former prompt files, analyze code, explain code, logic check, devloop, plan, fix, test, review, docs, scout, MCP, Azure DevOps, database schema, deep research, architecture research, notify.
