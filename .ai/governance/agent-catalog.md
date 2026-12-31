# Agent Catalog

Purpose: list the agent profiles of this package.

The source is `.ai/agents/*.agent.md`. `sync-ai.ps1` generates the copy each assistant loads.

## Agents

| Copilot agent profile                                     | Purpose                                                                                                        |
| --------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `.ai/agents/system-analyst.agent.md`                  | Analyze architecture, code flow, business logic, dependencies, and blast radius                                |
| `.ai/agents/planner.agent.md`                         | Create plans, risks, phases, approvals, rollback, and validation strategy                                      |
| `.ai/agents/tester.agent.md`                          | Identify verification commands and analyze failures                                                            |
| `.ai/agents/debugger.agent.md`                        | Reproduce, trace root cause, and propose minimal fixes                                                         |
| `.ai/agents/code-reviewer.agent.md`                   | Review changes with severity-ranked findings                                                                   |
| `.ai/agents/security-reviewer.agent.md`               | Review banking-grade security, privacy, data integrity, and audit risks                                        |
| `.ai/agents/research-architect.agent.md`              | Produce evidence-backed architecture research and ADR-ready recommendations                                    |
| `.ai/governance/templates/agent-template.md` | Template for new agents. Kept outside `agents/` so it does not load as an agent |

## Choosing an agent

The main session picks the agent from the user's message with the map in [delivery-flow](../skills/delivery-flow/SKILL.md). `.ai/core-instructions.md` holds only the short form.

## Runtime metadata

Tools and skills are declared in the YAML header; the client enforces them. An agent without `tools` would get every tool, so `lint-skills.ps1` rejects it. Limits the client cannot express stay under `## Operating limits` in the agent file. Full policy: `.ai/governance/agent-runtime-policy.md`.

| Agents | Tools |
| --- | --- |
| system-analyst, planner, security-reviewer | read, search |
| research-architect | read, search, web |
| code-reviewer | read, search, execute |
| debugger, tester | read, search, edit, execute |

## Removed agents

| Former agent | Use now |
| --- | --- |
| `researcher` | `system-analyst` for code and docs, `research-architect` for official sources |
| `docs-manager` | skill `/docs-base-maintenance` |
| `e2e-tester` | skill `/e2e-evidence` |

## Agent Design Rules

- Add an agent only when it needs its own tool limits or an independent view. Otherwise write a skill.
- Use agents for persistent personas.
- Use skills for reusable capabilities, workflows and slash commands.
- Keep each agent role narrow.
- Avoid assuming custom agents can run terminal or MCP tools unless enabled in the client.

## Retrieval Keywords

custom agents, `.agent.md`, system analyst, planner, tester, debugger, code reviewer, security reviewer, research architect, banking-grade review, business logic.
