# Official Docs Snapshot

Reviewed on 2026-12-31 from the vendor documentation. Recheck before changing file locations or formats. "Not documented" means the pages read do not answer it; test it once in the client.

## Where Each Assistant Reads

| Content | GitHub Copilot | Claude Code |
| --- | --- | --- |
| Always-on rules | `.github/copilot-instructions.md` or `AGENTS.md` | `CLAUDE.md` (`@path` imports, up to four hops); `AGENTS.md` only when there is no `CLAUDE.md` |
| Path rules | `.github/instructions/**/*.instructions.md` with `applyTo` | `.claude/rules/*.md` with `paths` |
| Agents | `.github/agents/*.agent.md` | `.claude/agents/*.md` |
| Skills | `.github/skills/<name>/SKILL.md` | `.claude/skills/<name>/SKILL.md` |
| Hooks | `.github/hooks/*.json`; Copilot CLI also reads `.claude/settings.json` | `.claude/settings.json` |
| Personal files | `~/.copilot/` (`agents`, `skills`, `instructions`, `copilot-instructions.md`, `hooks`) | `~/.claude/` (`agents`, `skills`, `rules`, `CLAUDE.md`) |

## Confirmed Facts

- Prompt files (`*.prompt.md`) are legacy and work only in the Local harness, which is deprecated and will be removed in February 2027. Use skills.
- Copilot does not read custom agents and instructions stored in the VS Code profile folder.
- Agent limits come from the YAML header. Without `tools` an agent gets every tool. Bullets in the Markdown body are not configuration.
- Copilot tool aliases: `read`, `search`, `edit`, `execute`, `web`, `agent`, `todo`. Unknown names are ignored.
- A Copilot skill needs `name` (equal to its folder; lowercase, digits, hyphens; up to 64 characters) and `description` (up to 1024). `argument-hint`, `user-invocable` and `disable-model-invocation` work in both products.
- Copilot hooks: exit code 2 denies the call; a hook that times out lets the call proceed. The cloud agent reads `.github/hooks/*.json` only and uses the `bash` or `command` entry.
- Copilot CLI runs every matching hook of every source, so a hook wired in both files runs twice.
- Repository instructions and path instructions can stack. Avoid conflicts because all relevant instructions can be provided together.
- Copilot can use MCP for external tools and data. If MCP is unavailable, provide manual fallback steps.
- Azure DevOps has a Microsoft MCP server for `dev.azure.com` context; use narrow domains such as `core`, `work`, `work-items`, `repositories`, `wiki`, and `pipelines` when approved.
- Deep Research can use web search, remote MCP servers, and file search over internal vector stores when those sources are approved.
- The `github/awesome-copilot` repository demonstrates a broad customization ecosystem: agents, instructions, skills, hooks, workflows, plugins, and docs.

## Not Documented

- Whether Copilot also loads `.claude/skills` and `.claude/agents`, and which copy wins when a name exists in both folders.
- How Copilot treats extra YAML keys such as `version` and `last_reviewed` in a skill.
- A setting in either product that points skills or agents at a shared folder such as `.ai/`.

## Official Sources

- VS Code, migrate customizations: https://code.visualstudio.com/docs/agent-customization/migrate-customizations
- VS Code, custom agents: https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference
- VS Code, agent skills: https://code.visualstudio.com/docs/agents/reference/agent-skills-reference
- VS Code, custom instructions: https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference
- VS Code, hooks: https://code.visualstudio.com/docs/agents/reference/hooks-reference
- GitHub, custom agents configuration: https://docs.github.com/en/copilot/reference/custom-agents-configuration
- GitHub, hooks: https://docs.github.com/en/copilot/reference/hooks-reference
- GitHub, Copilot CLI custom instructions: https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-custom-instructions
- Claude Code, memory and rules: https://code.claude.com/docs/en/memory
- Claude Code, skills: https://code.claude.com/docs/en/skills
- Claude Code, subagents: https://code.claude.com/docs/en/sub-agents
- Claude Code, hooks: https://code.claude.com/docs/en/hooks
- Copilot code review: https://docs.github.com/en/copilot/how-tos/use-copilot-agents/request-a-code-review/use-code-review
- Awesome GitHub Copilot: https://github.com/github/awesome-copilot
- Azure DevOps MCP Server: https://github.com/microsoft/azure-devops-mcp
- MCP Architecture: https://modelcontextprotocol.io/docs/learn/architecture
- OpenAI Deep Research: https://platform.openai.com/docs/guides/deep-research

## Architecture Decision

`.ai/` is the single source. Keep safety gates at the top of `.ai/core-instructions.md`, executable resources in `.ai/agents/`, `.ai/instructions/` and `.ai/skills/`, and explanatory knowledge in `.ai/governance/`. The folders each product reads are generated from it: see [ADR-0004](../docs/adr/ADR-0004-shared-ai-folder.md).

## Retrieval Keywords

official docs, custom instructions, prompt files, custom agents, agent skills, hooks, Copilot CLI, VS Code Copilot, Claude Code, MCP, repository instructions.
