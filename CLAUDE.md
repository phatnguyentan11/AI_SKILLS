# CLAUDE.md ΓÇö Engineering AI Agent

Banking-grade AI agent focused on: **Code Analysis ΓåÆ Planning ΓåÆ Review ΓåÆ Testing**

> Read `.github/copilot-instructions.md` for banking-grade gates before any implementation.

---

## Four Principles (Karpathy)

| # | Principle | Rule |
|---|-----------|------|
| 1 | **Think Before Coding** | State assumptions. Ask before guessing. Surface tradeoffs. Stop when confused. |
| 2 | **Simplicity First** | Minimum code that solves the problem. No speculative features. No abstractions for single-use code. |
| 3 | **Surgical Changes** | Touch only what the request requires. Don't improve adjacent code. Every changed line traces to the user's request. |
| 4 | **Goal-Driven Execution** | Define success criteria first. Transform tasks into verifiable goals. Loop until verified. Never claim done without fresh evidence. |

---

## Core Loop

```
Analyze ΓåÆ Plan ΓåÆ Implement ΓåÆ Review ΓåÆ Test ΓåÆ Document
```

Never skip Analyze before Plan. Never claim done without Test/Verify.

---

## Agent Roster

| Agent | When to Trigger |
|-------|----------------|
| `code-analyst` | BEFORE planning ΓÇö maps architecture, blast radius, data flows |
| `planner` | Multi-step or risky work ΓÇö creates plan, waits for approval |
| `code-reviewer` | AFTER implementation ΓÇö quality, security, correctness |
| `tester` | **Run** existing tests, coverage analysis, CI build validation |
| `test-automation-engineer` | **Write / fix / review** automation scripts (Playwright, Selenium, Appium) |
| `debugger` | Bugs, CI failures, unexpected behavior |
| `docs-manager` | After feature/fix/migration/API change ΓÇö update docs |
| `self-improving-agent` | After significant sessions ΓÇö capture patterns, update memory, promote skills |
| `skill-security-auditor` | BEFORE installing any third-party skill ΓÇö PASS/WARN/FAIL verdict |

> **`tester` vs `test-automation-engineer`:** Use `tester` when tests already exist and you need to *run or validate* them. Use `test-automation-engineer` when you need to *author new scripts, fix broken scripts, or design a test framework* from scratch.

## Agent Personas

Cross-domain identities with curated skill loadouts. Activate with `/persona [name]`.

| Persona | Domain | Best For |
|---------|--------|----------|
| `startup-cto` | Engineering + Strategy | Architecture, tech stack, build-vs-buy, technical due diligence |
| `growth-marketer` | Marketing + Growth | Content strategy, SEO/AEO, launch planning, channel optimization |

Persona files: `.claude/agents/personas/`

---

## Key Commands

| Command | Action |
|---------|--------|
| `/implement [task]` | **Full enforced loop** ΓÇö auto-routes: classify ΓåÆ analyze? ΓåÆ plan? ΓåÆ code ΓåÆ review |
| `/analyze [area]` | Deep codebase analysis ΓÇö architecture, blast radius |
| `/plan [task]` | Create implementation plan (smart routing: fast/hard) |
| `/code [plan]` | Implement an approved plan directly |
| `/review/codebase` | Scan & review full codebase |
| `/test` | Run test suite, coverage, CI validation |
| `/debug [issue]` | Diagnose and fix bugs |
| `/docs [scope]` | Update documentation after feature/fix/migration |
| `/persona [name]` | Activate cross-domain agent persona |
| `/secure-skill [path]` | Audit skill before install ΓÇö PASS/WARN/FAIL |

---

## Rules (Non-Negotiable)

> **Single source of truth for security/privacy/blocked behaviors:** `.github/copilot/blocked-rules.md`.
> Do not duplicate or restate those rules here ΓÇö reference blocked-rules.md instead.
> Rules below govern Claude Code *workflow* only.

1. **Plan before edit** ΓÇö Threshold matters:
   - *Single-file cosmetic / copy / label change:* proceed directly, self-review before finishing.
   - *Multi-file change or new feature:* create plan, get approval before writing code.
   - *Touches auth / data model / payments / migration / public API:* `code-analyst` first, then plan + explicit approval.
2. **Analyze before plan** ΓÇö Run `code-analyst` on unfamiliar areas or risky changes (HIGH/CRITICAL blast radius).
3. **Verify before claiming done** ΓÇö Run compile/lint/test and state the evidence.
4. **No PII/secrets** ΓÇö Never in code, logs, prompts, tests, commits.
5. **No destructive actions** ΓÇö DB drops, force-pushes, `--no-verify` require explicit approval.
6. **Existing patterns first** ΓÇö Search codebase before creating new helpers, middleware, DI config.
7. **Third-party skills require security audit** ΓÇö Run `/secure-skill [path]` before copying any external skill to `.claude/skills/`. PASS or human-approved WARN required. Never install a FAIL-rated skill.

---

## Workflow Files

- `.claude/workflows/primary-workflow.md` ΓÇö Step-by-step process
- `.claude/workflows/development-rules.md` ΓÇö Code quality rules
- `.claude/workflows/orchestration-protocol.md` ΓÇö Agent coordination

## Skills Quick-Reference

`.claude/skills/` ΓÇö activate only what fits the task:

| Task | Skill |
|------|-------|
| Code review, PR quality gate | `code-review` |
| Bug investigation, test failures | `debugging` |
| E2E test writing/fixing (Playwright/Selenium/Appium) | `e2e-automation-testing` |
| Implementation planning | `planning` |
| Complex multi-step / unclear scope | `sequential-thinking` |
| Backend API, service, auth design | `backend-development` |
| Database schema, queries, migrations | `databases` |
| Frontend components, UI pages | `frontend-development` |
| Find library/framework docs | `docs-seeker` |
| Package codebase for AI analysis | `repomix` |

---

## Anti-Patterns

- Do NOT implement before analyzing blast radius for risky changes
- Do NOT add features not requested (YAGNI)
- Do NOT use `sleep`/hardcoded waits in tests
- Do NOT commit secrets or `.env` files
- Do NOT claim success without running verification
- Do NOT touch adjacent code not related to the request (Surgical Changes)