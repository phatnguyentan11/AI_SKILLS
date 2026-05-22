---
description: ⚡⚡ Deep codebase analysis — architecture, blast radius, data flows. Run BEFORE planning risky changes.
argument-hint: [feature-or-area-to-analyze]
---

Use `code-analyst` subagent to perform deep analysis before planning or implementing:

<task>$ARGUMENTS</task>

---

## Workflow

1. Run `code-analyst` to map architecture, data flows, and blast radius
2. Surface risks, entry points, affected files, and test coverage gaps
3. Output structured analysis report
4. Suggest next step: `/plan`, `/review/codebase`, or direct implementation if trivial

---

**IMPORTANT:** Do NOT implement. Analyze only.
**IMPORTANT:** Activate skills from `.claude/skills/*` relevant to the task domain.
**IMPORTANT:** For banking/regulated features, check `.github/copilot/blocked-rules.md` during analysis.
