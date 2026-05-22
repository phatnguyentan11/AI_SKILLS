# Project Changelog

## [v2.1.0] 2026-05-22 — Critical Bug Fixes (Adversarial Review)

### Fixed

- **`.claude/hooks/modularization-hook.js`**: `file_path ?? path` — hook was silently skipping all Edit tool operations (Edit uses `path`, Write uses `file_path`). Now fires for both tools as intended by the `Write|Edit` matcher.
- **`.claude/hooks/scout-block.js`**: empty/whitespace stdin now exits 0 (fail-open) instead of 2 (block) — prevents blocking legitimate Bash calls with minimal payloads.
- **`.claude/agents/code-reviewer.md`**: removed literal `\n` escape sequences from YAML `description:` field — these rendered as garbage two-character strings, not newlines.
- **`CLAUDE.md`**: added Rule 7 — third-party skills require `/secure-skill` audit before install. Security gate was previously advisory with no rule enforcement.
- **`.claude/workflows/primary-workflow.md`**: added max-retry rule — if verification fails 3 times on the same issue, STOP and report blocker. Prevents infinite fix loops.

### Security

- **`.mcp.json` fetch MCP**: added `$comment` documenting SSRF risk (can reach 169.254.x, 10.x, 192.168.x internal ranges). Pinned to `@modelcontextprotocol/server-fetch@0.6.2`. DO NOT enable in production banking without egress filtering.
- **`.mcp.json` context7 MCP**: pinned to `@upstash/context7-mcp@1.6.2` — floating `@latest` was a supply chain risk.

### Residual risks (all resolved in v2.2.0)

---

## [v2.0.0] 2026-05-22 — AI Agent Upgrade: Self-Improving Loop, Security Gate, Personas, 4-Pattern Orchestration

### Added

- **`.claude/agents/self-improving-agent.md`**: new meta-agent for session pattern extraction, memory curation (`./plans/agent-memory/`), skill promotion (pattern→skill promotion criteria), self-evaluation scoring, and memory health checks.
- **`.claude/agents/skill-security-auditor.md`**: security gate agent — audits any skill/agent/command file for prompt injection, command injection, data exfiltration, privilege escalation, and supply chain risks. Returns PASS/WARN/FAIL. CRITICAL finding = automatic block.
- **`.claude/agents/personas/startup-cto.md`**: Startup CTO persona with Build-vs-Buy framework, architecture-at-scale decision model, and skill loadout (backend-development, databases, devops, code-review).
- **`.claude/agents/personas/growth-marketer.md`**: Growth Marketer persona with channel selection matrix, AEO (Answer Engine Optimization) framework from claude-skills v2.7.3, RICE experiment design, and skill loadout.
- **`.claude/commands/persona.md`**: `/persona [name]` slash command to activate cross-domain agent personas.
- **`.claude/commands/secure-skill.md`**: `/secure-skill [path]` slash command — wraps skill-security-auditor, saves audit report to `./plans/security-audits/`.
- **`.mcp.json`**: added `fetch` MCP server (`@modelcontextprotocol/server-fetch`) for general web/docs fetching; added `context7` MCP server (`@upstash/context7-mcp`) for library documentation lookup. Playwright `--allowed-origins` expanded to include GitHub, raw.githubusercontent.com, docs.anthropic.com, context7.com.

### Changed

- **`.claude/workflows/orchestration-protocol.md`**: added 4-Pattern Protocol (Solo Sprint / Domain Deep-Dive / Multi-Agent Handoff / Skill Chain) with concrete examples and handoff artifact requirements. Added Persona Coordination section.
- **`CLAUDE.md`**: added `self-improving-agent` and `skill-security-auditor` to Agent Roster; added Agent Personas table; added `/persona` and `/secure-skill` to Key Commands table.
- **`.claude/settings.json`**: wired `secret-scan-hook.ps1` into PostToolUse hooks for Write/Edit operations — secret scanning now runs automatically on every file write.
- **`.claude/metadata.json`**: bumped version `1.14.8` → `2.0.0`; updated description and buildDate.

### Sources

Derived from analysis of: multica-ai/andrej-karpathy-skills, alirezarezvani/claude-skills v2.7.3, anhtester/antigravity-testing-kit, Anthropic Claude Code docs.
Report: `plans/claude-agent-upgrade/reports/250522-claude-agent-analysis.md`

---

## 2026-05-21 — Security & Governance Fixes (IAI Expert Review)

### P0 Critical — Fixed
- **`secret-scan-hook.ps1`**: renamed `$input` → `$rawInput` (PowerShell automatic variable collision that caused stdin to never be read — hook was silently passing all content). Also added array field scanning so secrets inside JSON array properties are now detected.
- **`blocked-rules.md` BR-MCP-002**: expanded regex from `npx`-only to `(npx|pnpx|bunx|yarn|pnpm)` — closes bypass path where Playwright MCP configured via `pnpx`/`bunx`/`yarn dlx` was not detected.
- **Pester test suites created**: `.github/scripts/tests/validate-command.Tests.ps1` (17 tests) and `.github/scripts/tests/secret-scan-hook.Tests.ps1` (16 tests) — security-critical hooks now have automated test coverage.

### P1 High — Fixed
- **`copilot-instructions.md` Tooling Rules**: resolved contradiction between "do not assume MCP exists" and `agent-runtime-policy.md`. Now correctly distinguishes Copilot Chat (no tools) vs Agent Mode (tools per permission matrix).
- **`chat-to-pr.prompt.md` step 4**: worktree isolation is now **mandatory** for `risk_class=medium|high|regulated`. Loop STOPs with clear error if `git worktree` is unavailable. `risk_class=low` remains optional.
- **`exception-expiry-reminder.yml`**: new GitHub Actions workflow (daily cron at 08:00 UTC + `workflow_dispatch`) that scans `blocked-rules.md` exception expiry dates, warns 30 days before expiry, and auto-creates a deduplicated GitHub issue labelled `governance,expiry-reminder`.


Semver changelog for this standalone `.github/` Copilot governance package. Update on every release-worthy change (feature, fix, security, breaking config).

## [v0.3.0] 2026-05-21 - chat-to-pr: regulated gate + worktree cleanup + git-manager delegation

### Added

- `.github/agents/git-manager.agent.md`: new agent that owns branch creation, commit, push, and PR open for `/chat-to-pr`. PR `--base` always targets `BASE_BRANCH` (originating branch at intake), never `main`/`master` directly.

### Changed

- `.github/prompts/chat-to-pr.prompt.md`:
  - **Branch pre-check (Step 1)**: CANCEL immediately on detached HEAD or protected branch (`main`/`master`/`release/*`/`prod*`). No plan, no notify.
  - **Regulated HALT (Step 3a)**: `risk_class=high|regulated` now HALT after plan write and require user to type `APPROVED` before implementation begins. `low|medium` unchanged (async review at merge).
  - **STOP_CLEANUP procedure**: every STOP path calls `git worktree remove .worktrees/<slug> --force` + `git checkout <BASE_BRANCH>` before fail-notify. Eliminates stale worktree accumulation.
  - **git-manager delegation (Step 7)**: commit/push/PR removed from `code-reviewer` agent scope; delegated to `git-manager` agent. Includes remote branch conflict check before push.
  - Fail-notify table extended: `[CANCELLED]` (plan gate), `[BRANCH_EXISTS]` (remote conflict).
  - Mermaid diagram updated to reflect all new nodes and STOP_CLEANUP flow.

### Security / privacy

- Removes reviewer-as-committer conflict of interest: `code-reviewer` now only reviews; `git-manager` owns all git write operations.
- `regulated` risk class now enforces four-eyes principle before implementation (HALT gate).
- STOP_CLEANUP ensures no partial worktree state leaks between runs.

### Residual risk

- HALT gate requires user session to remain open; long-running sessions may time out before `APPROVED` is typed.
- `git-manager` agent currently has `isolation: none`; for `regulated` runs a future ADR should mandate worktree isolation for the agent itself.

## [v0.2.0] 2026-05-21 - Shared MCP config for .claude and .github

### Changed

- `.mcp.json` (root): added `$comment` field marking it as the single source of truth consumed by both Claude Code (`.claude/`) and GitHub Copilot (`.github/`) toolchains.
- `AGENTS.md`: populated empty `## MCP defaults` section with shared-config policy; added `## Agent defaults` section referencing `.claude/agents/`, `.claude/commands/`; added `## Instruction file routing` table; updated Skill and Prompt defaults to reference both `.claude/` and `.github/` paths.

### Residual risk

- GitHub Copilot does not natively parse `.mcp.json` at runtime — agents must be instructed to read and apply it at startup.

## Template

```markdown
## [vX.Y.Z] YYYY-MM-DD - <short title>

### Added

### Changed

### Removed

### Security / privacy

### Residual risk
```

No releases yet.
