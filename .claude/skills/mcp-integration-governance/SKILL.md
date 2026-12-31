---
name: mcp-integration-governance
description: Use when connecting Copilot or AI agents to MCP tools such as Azure DevOps, Slack, database schema readers, internal search, or other enterprise systems.
argument-hint: "[task]"
version: 1.0.0
last_reviewed: 2026-12-31
---

<!-- Generated from .github/skills/mcp-integration-governance/SKILL.md by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->

# MCP Integration Governance

## When To Use

Use before selecting, configuring, or using any MCP connector or tool.

## Rules

- Confirm the MCP server is approved for the repository and task.
- Use read-only access by default.
- Prefer narrow tool/domain allowlists.
- Do not store tokens, PATs, credentials, or organization secrets in repository files.
- Do not read production customer data, raw sensitive logs, private messages, or unrestricted attachments.
- Require explicit approval for write operations, pipeline actions, database actions, or broad exports.
- Summarize only decision-relevant context.
- Record connector owner, scope, data classification, and disable path.

## Output

- Connector/tool selected
- Approved scope
- Data classification
- Allowed actions
- Forbidden actions
- Manual fallback
- Approval needed

## Workflow: Select MCP Or A Fallback

Replaces the former `mcp` prompt.

Identify whether MCP would help with the task. Prefer approved read-only context first.

If MCP is enabled:

- name the relevant MCP server or tool
- state the approved scope and data classification
- explain what it should retrieve or execute
- continue with the returned context

If MCP is unavailable:

- provide manual steps
- ask the user to paste output
- continue with repository context

For Azure DevOps work items from `dev.azure.com`, use `/azure-devops-intake` when the task starts from an Azure Boards item.

For database context, use `/db-schema-context` and schema metadata only.

For internal documentation or old project knowledge, use a registered internal search server if one is enabled; otherwise ask the user to paste a sanitized excerpt.

Follow `.github/copilot-instructions.md`, `.github/governance/manual-tooling-guide.md`, `.github/governance/azure-devops-mcp-playbook.md`, and `.github/skills/mcp-integration-governance/SKILL.md`.
