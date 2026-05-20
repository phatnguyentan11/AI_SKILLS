# Agent Catalog

Purpose: list custom agent profiles in this standalone Copilot package.

Custom agents live in `.github/agents/*.agent.md`.

## Agents

| Copilot agent profile                                     | Purpose                                                                                                        |
| --------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `.github/agents/system-analyst.agent.md`                  | Analyze architecture, code flow, business logic, dependencies, and blast radius                                |
| `.github/agents/planner.agent.md`                         | Create plans, risks, phases, approvals, rollback, and validation strategy                                      |
| `.github/agents/researcher.agent.md`                      | Search codebase/docs and summarize relevant context                                                            |
| `.github/agents/tester.agent.md`                          | Identify verification commands and analyze failures                                                            |
| `.github/agents/debugger.agent.md`                        | Reproduce, trace root cause, and propose minimal fixes                                                         |
| `.github/agents/code-reviewer.agent.md`                   | Review changes with severity-ranked findings; also performs commit/push/`gh pr create` at end of `/chat-to-pr` |
| `.github/agents/security-reviewer.agent.md`               | Review banking-grade security, privacy, data integrity, and audit risks                                        |
| `.github/agents/docs-manager.agent.md`                    | Update docs, changelog, delivery log, and standards                                                            |
| `.github/agents/research-architect.agent.md`              | Produce evidence-backed architecture research and ADR-ready recommendations                                    |
| `.github/agents/e2e-tester.agent.md`                      | Drive end-to-end browser tests via playwright MCP and capture artifacts                                        |
| `.github/agents/cloud-orchestrator.agent.md` _(Deferred)_ | _Deferred. Replaced by `/chat-to-pr` single-prompt orchestrator._                                              |
| `.github/agents/_template.agent.md`                       | Template for new agents — includes runtime metadata + required hooks                                           |

## Runtime metadata

Each agent file declares the full runtime contract (model, tools, mcpServers, permissionMode, memory, isolation, hooks, skills, maxTurns) per `.github/copilot/agent-runtime-policy.md`. Hooks under `.github/hooks/` enforce destructive-command and secret-scan policy at PreToolUse, lint at PostToolUse, and governance review at SubagentStop.

## Agent Design Rules

- Use agents for persistent personas.
- Use prompts for one-off workflows.
- Use skills for reusable capabilities with domain resources.
- Keep each agent role narrow.
- Avoid assuming custom agents can run terminal or MCP tools unless enabled in the client.

## Retrieval Keywords

custom agents, `.agent.md`, system analyst, planner, researcher, tester, debugger, code reviewer, security reviewer, docs manager, research architect, banking-grade review, business logic.
