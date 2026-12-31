# Copilot Package Knowledge Base

This directory contains explanatory knowledge for GitHub Copilot, Claude Code and maintainers. Active runtime files live in sibling folders:

- `.github/copilot-instructions.md`
- `.github/instructions/*.instructions.md`
- `.github/agents/*.agent.md`
- `.github/skills/*/SKILL.md`
- `.github/scripts/pre-push-governance-check.ps1`
- `.github/docs/*.md`
- `.github/introduce/*.md`

## Start Here

- [Install guide](../../INSTALL.md): ask an AI agent to install, upgrade or remove the package.
- [Blocked Rules](blocked-rules.md): highest-priority policy.
- [System Overview](../docs/system-overview.md): architecture, package layout, placement rules and usage.
- [Introduce Docs](../introduce/README.md): professional onboarding, usage guide, presentation script, and quick reference.
- [Banking Grade Engineering](../instructions/banking-grade-engineering.instructions.md): regulated financial-services delivery policy.
- [Workflow Playbook](../skills/planning-governance/references/workflow-playbook.md): planning, implementation, verification, review, docs, and release flow.
- [Codebase Analysis Playbook](../skills/system-analysis/references/codebase-analysis-playbook.md): system analysis, code explanation, business logic, and blast-radius workflow.
- [Azure DevOps MCP Playbook](azure-devops-mcp-playbook.md): approved `dev.azure.com` work item, repo, wiki, and pipeline context.
- [Deep Research Playbook](../skills/deep-research-governance/references/deep-research-playbook.md): evidence-backed architecture and library research.
- [Curated Skills Index](skills-index.md): promoted safe Copilot skills and excluded categories.
- [Manual Tooling Guide](manual-tooling-guide.md): terminal, MCP, browser, database, GitHub CLI, and fallback rules.
- [Command Catalog](prompt-catalog.md): former prompt commands and the skills that replaced them.
- [Agent Catalog](agent-catalog.md): custom agent profiles.
- [Agent Template](templates/agent-template.md): start here for a new agent.
- [MCP Server Registry](mcp-server-registry.md): approved servers (none by default).
- [Official Docs Snapshot](official-docs-snapshot.md): official documentation references and assumptions.

## Package Rule

The package must be movable into another repository without requiring any external folders. Do not add references to local source folders outside the repository.

## Retrieval Keywords

GitHub Copilot package, standalone `.github`, custom instructions, prompt files, custom agents, agent skills, reference knowledge, system analysis, codebase reading, business logic, banking-grade engineering, regulated finance, docs base, governance, MCP, Azure DevOps, internal knowledge, deep research, `#codebase`.
