# Orchestration Protocol

Use subagents when their focused context improves quality or speed. Keep direct control of urgent blocking work.

## The 4-Pattern Protocol

Choose the coordination pattern that matches the work shape:

| Pattern | What | When |
|---------|------|------|
| **Solo Sprint** | One agent switches skill loadout across phases | Side projects, MVPs, single-dev tasks |
| **Domain Deep-Dive** | One agent + multiple stacked skills | Architecture reviews, compliance audits, deep debugging |
| **Multi-Agent Handoff** | Sequential agents review each other's output | High-stakes features, security-sensitive changes, launch readiness |
| **Skill Chain** | Sequential skills, no agent routing needed | Content pipelines, repeatable checklists, data transforms |

### Pattern 1 — Solo Sprint
Switch skills within one conversation as the task evolves:
```
Phase 1: research → research skill
Phase 2: plan    → planning skill
Phase 3: build   → backend-development / frontend-development skill
Phase 4: verify  → code-review + debugging skill
```

### Pattern 2 — Domain Deep-Dive
Stack focused skills on one specialized agent:
```
code-analyst agent + sequential-thinking + databases → deep schema review
debugger agent + chrome-devtools + e2e-automation-testing → CI failure diagnosis
```

### Pattern 3 — Multi-Agent Handoff
Pass artifacts between agents — each reviews the previous output:
```
planner → creates plan artifact
  ↓
code-analyst → reviews blast radius, annotates plan
  ↓
implementer → builds against annotated plan
  ↓
code-reviewer → reviews diff against original plan
  ↓
tester → runs verification, confirms success criteria met
```
**Required:** Each handoff must pass a concrete artifact (file path, diff, test output, error log).  
**Required:** Each agent must state what it received and what it produced.

### Pattern 4 — Skill Chain
Sequential skill activation without agent routing:
```
/analyze → /plan → /code → /test → /docs
```
Use for well-understood, repeatable workflows where agent overhead adds no value.

---

## Sequential Chaining

Chain subagents when one result is needed before the next step:

- **Discovery → Planning → Implementation → Testing → Review** for feature development.
- **Research → Design → Implementation → Documentation** for new product or system work.
- **Reproduce → Diagnose → Fix → Validate** for bugs.
- Pass concrete artifacts between agents: file paths, errors, commands, screenshots, requirements, and decisions.
- Keep each agent focused on one responsibility.

## Parallel Execution

Run agents in parallel only for independent work:

- Independent research questions.
- Non-overlapping code areas with clear file ownership.
- Separate verification tasks while implementation continues.
- Cross-platform or multi-target checks when the outputs do not conflict.

Before parallel work, define ownership boundaries and integration points. Do not let multiple agents rewrite the same files without coordination.

## Stack-Agnostic Rule

Agents must discover and respect the user's existing stack. Do not assign a React, Next.js, Tailwind, shadcn/ui, Three.js, or any other technology-specific path unless the repo already uses it, the user asked for it, or the plan explicitly justifies the change.

## Persona Coordination

When activating a persona (`.claude/agents/personas/`):
- Persona defines the *identity and mental model* — how to think and prioritize
- Persona's skill loadout defines *which skills to activate* — what tools to use
- Persona does NOT replace the core loop (Analyze → Plan → Implement → Review → Test)
- Deactivate persona when cross-domain work is complete; return to default agent behavior
