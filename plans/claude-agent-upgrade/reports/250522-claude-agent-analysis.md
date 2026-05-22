# Research Report: Claude AI Agent — Analysis & Upgrade Plan

**Date:** 2026-05-22 | **Analyst:** Cline AI Engineering Agent  
**Sources:** multica-ai/andrej-karpathy-skills, alirezarezvani/claude-skills v2.7.3, anhtester/antigravity-testing-kit, current `.claude/` folder

---

## Executive Summary

The existing `.claude/` setup (claudekit-engineer v1.14.8) is a **solid foundation** — it correctly implements Karpathy 4 Principles, sequential agent chaining, banking-grade gates, and a clean skill architecture. However, compared to the latest production patterns from the top Claude Code skill libraries (5200+ stars), **5 critical gaps** exist:

1. **No self-improving agent loop** — agent has no mechanism to learn from sessions and promote recurring patterns to persistent skills/memory.
2. **No skill security gate** — skills can be installed without auditing for malicious code, prompt injection, or supply chain risks.
3. **No agent personas** — missing cross-domain identity layer (Startup CTO, Growth Marketer, Solo Founder patterns).
4. **Incomplete orchestration patterns** — missing the 4-pattern protocol (Solo Sprint / Domain Deep-Dive / Multi-Agent Handoff / Skill Chain).
5. **Secret scan not wired in PostToolUse** — `.github/hooks/secret-scan-hook.ps1` exists but `settings.json` only hooks `Bash` PreToolUse and `Write|Edit` PostToolUse via modularization-hook; secret scan is absent from agent runtime hooks.

---

## Gap Analysis

### Current State vs Best-in-Class

| Area                   | Current                                            | Best Practice (claude-skills/karpathy)                | Gap             |
| ---------------------- | -------------------------------------------------- | ----------------------------------------------------- | --------------- |
| Karpathy 4 Principles  | ✅ Implemented in CLAUDE.md + dev-rules            | ✅ Same                                               | None            |
| Core Loop              | ✅ Analyze→Plan→Implement→Review→Test              | ✅ Same                                               | None            |
| Agent roster           | ✅ 17 agents                                       | ➕ + Self-improving, Skill-security-auditor, Personas | Missing 3       |
| Orchestration patterns | ⚠️ Sequential + Parallel only                      | 4-pattern protocol                                    | Incomplete      |
| Skill security         | ❌ None                                            | skill-security-auditor scans before install           | Missing         |
| Self-improving loop    | ❌ None                                            | Auto-memory curation, pattern promotion               | Missing         |
| Agent Personas         | ❌ None                                            | Startup CTO, Growth Marketer, Solo Founder            | Missing         |
| MCP servers            | ⚠️ Playwright (localhost only), github (no fetch)  | + fetch + context7                                    | Fixed ✅        |
| Secret scan hook       | ⚠️ Script exists, not in settings.json PostToolUse | Wired in agent runtime                                | Missing         |
| Testing workflow       | ✅ e2e-automation-testing skill                    | ✅ Antigravity patterns (POM, RBT, flaky fix)         | Minor additions |
| Commands               | ✅ 15 commands                                     | ➕ /persona, /secure-skill                            | Missing 2       |
| CLAUDE.md              | ✅ Clean, concise                                  | ➕ Personas + self-improve references                 | Minor           |

---

## Key Findings from Referenced Repos

### andrej-karpathy-skills

- Core insight: "LLMs are exceptionally good at looping until they meet specific goals. Don't tell it what to do, give it success criteria and watch it go."
- Already fully incorporated in our CLAUDE.md. **No new changes needed here.**

### alirezarezvani/claude-skills v2.7.3

Key additions worth integrating:

1. **Self-Improving Agent** — 5 sub-skills: auto-memory curation, pattern promotion, skill extraction, memory health, self-eval. High value for long-lived projects.
2. **skill-security-auditor** — Scans for: command injection, code execution, data exfiltration, prompt injection, supply chain risks. Returns PASS/WARN/FAIL. Zero deps.
3. **Agent Personas** — Cross-domain identities with skill loadouts (Startup CTO, Growth Marketer, Solo Founder). Defines _how_ to think, not just what to do.
4. **Orchestration Protocol** — 4-pattern protocol formalizes when to use which coordination mode.
5. **POWERFUL tier patterns** — `pr-review-expert` (blast radius + security scan + coverage delta), `tech-debt-tracker`, `incident-commander`.

### anhtester/antigravity-testing-kit

Key patterns for the `e2e-automation-testing` skill and testing agents:

1. **AI-RBT 6-step plan** — Risk-Based Testing: Requirements → Risk Analysis → Test Design → Review → Automation → Report
2. **End-to-End AI Testing Workflow** — explicit slash commands per phase (`/generate_automation_from_testcases`, `/generate_manual_testcases_rbt`, `/generate_cross_module_test_plan`)
3. **POM strict enforcement** — AI must follow Page Object Model, no guessing locators, smart waits only
4. **Flaky test analysis** — dedicated prompt/skill for diagnosing non-deterministic tests
5. **Markdown → Excel / Jira / Google Sheets** — integration scripts for test artifacts

---

## Implementation Recommendations

### Priority 1 — Critical (security + self-improvement)

1. Wire `secret-scan-hook.ps1` into `settings.json` PostToolUse for Write/Edit tools
2. Add `skill-security-auditor` agent
3. Add `self-improving-agent` agent

### Priority 2 — High (orchestration + personas)

4. Add agent personas (startup-cto, growth-marketer, solo-founder)
5. Update `orchestration-protocol.md` with 4-pattern protocol
6. Add `/persona` and `/secure-skill` commands

### Priority 3 — Enhancement

7. Enhance `e2e-automation-testing` skill with Antigravity AI-RBT workflow
8. Update CLAUDE.md with persona and self-improve references
9. Update metadata.json version

---

## Files to Create/Modify

| File                                          | Action | Reason                                |
| --------------------------------------------- | ------ | ------------------------------------- |
| `.claude/settings.json`                       | Modify | Add secret-scan to PostToolUse hooks  |
| `.claude/agents/self-improving-agent.md`      | Create | Auto-memory + pattern promotion       |
| `.claude/agents/skill-security-auditor.md`    | Create | Security gate for skill installs      |
| `.claude/agents/personas/startup-cto.md`      | Create | Cross-domain CTO persona              |
| `.claude/agents/personas/growth-marketer.md`  | Create | Marketing persona                     |
| `.claude/commands/persona.md`                 | Create | Activate persona slash command        |
| `.claude/commands/secure-skill.md`            | Create | Audit skill before install            |
| `.claude/workflows/orchestration-protocol.md` | Modify | Add 4-pattern protocol                |
| `CLAUDE.md`                                   | Modify | Add persona + self-improve references |
| `.claude/metadata.json`                       | Modify | Bump version to 2.0.0                 |

---

## Unresolved Questions

- Should `self-improving-agent` persist memory to `.claude/memory/` or to `./plans/`? Recommend `./plans/agent-memory/` to stay within existing plans convention.
- Does the project want Jira/Xray integration (from Antigravity)? Not implemented — requires credentials.
