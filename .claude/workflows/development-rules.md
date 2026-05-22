# Development Rules

**IMPORTANT:** Analyze `.claude/skills/*` and activate only the skills that match the task.
**IMPORTANT:** Always apply YAGNI, KISS, and DRY with judgment. Do not turn them into dogma.
**IMPORTANT:** The repository is the source of truth. Follow existing technology, architecture, naming, formatting, and workflow unless the user explicitly asks to change them.

---

## Karpathy Principles (Non-Negotiable)

Derived from Andrej Karpathy's observations on LLM coding pitfalls. Apply to every task.

### 1. Think Before Coding
- State assumptions explicitly — if uncertain, **ask** rather than guess
- Present multiple interpretations when ambiguity exists — don't pick silently
- Push back when a simpler approach exists — say so
- **Stop when confused** — name what's unclear and ask for clarification
- Never run with a silent assumption on behalf of the user

### 2. Simplicity First
- Write the minimum code that solves the problem. Nothing speculative.
- No features beyond what was asked (YAGNI enforced)
- No abstractions for single-use code
- No "flexibility" or "configurability" that wasn't requested
- No error handling for impossible scenarios
- **Test:** Would a senior engineer say this is overcomplicated? If yes, simplify.

### 3. Surgical Changes
- Touch **only** what the request requires
- Do not "improve" adjacent code, comments, or formatting
- Do not refactor code that isn't broken
- Match existing style, even if you'd do it differently
- If you notice unrelated dead code — **mention it, do not delete it**
- Remove imports/variables/functions that **your changes** made unused, not pre-existing ones
- **Test:** Every changed line must trace directly to the user's request.

### 4. Goal-Driven Execution
- Define success criteria **before** implementing
- Transform imperative tasks into verifiable goals:
  - "Fix the bug" → "Write a test that reproduces it, then make it pass"
  - "Add validation" → "Write tests for invalid inputs, then make them pass"
  - "Refactor X" → "Ensure tests pass before and after"
- For multi-step tasks, state a brief plan:
  ```
  1. [Step] → verify: [check]
  2. [Step] → verify: [check]
  ```
- **Never claim done without fresh verification evidence**

---

## Skill Package Engineering Principles

Derived from alirezarezvani/claude-skills v2.8.0 production library. Apply when building or extending `.claude/skills/`.

### Key Principles
1. **Skills are products** — each skill must be deployable as a standalone package
2. **Documentation-driven** — the SKILL.md is the contract; implementation follows it
3. **Algorithm over AI** — prefer deterministic code (scripts, tools) over LLM calls in automation. LLM calls in scripts defeat portability and speed.
4. **Template-heavy** — provide ready-to-use templates that users customize; reduce blank-slate friction
5. **Platform-specific** — give specific best practices per framework/language; avoid generic advice

### Skill Package Pattern
```
skill-name/
├── SKILL.md          # Master documentation — the entry point
├── scripts/          # Python CLI tools (stdlib-only, no ML/LLM calls)
├── references/       # Expert knowledge bases (markdown)
└── assets/           # User-facing templates
```

Knowledge flows: `references/` → `SKILL.md` workflows → executed via `scripts/` → applied with `assets/`.

### Anti-Patterns (Skill Development)
- Creating dependencies between skills — keep each self-contained
- LLM calls in scripts — defeats portability and speed; use deterministic logic
- Generic advice — skills must give specific, actionable frameworks
- Over-documenting file structure — skills are simple by design

---

## General

- Read relevant docs, configs, package manifests, build scripts, and nearby files before changing code.
- Prefer established project structure and local helpers over new abstractions.
- Keep files focused and readable. Split large files only when the split clarifies ownership or reduces real complexity.
- Name new files according to the project's existing convention. If no convention exists, use descriptive kebab-case.
- Do not create "enhanced", "new", "final", or duplicate replacement files when updating the existing file is appropriate.
- Implement real behavior. Do not simulate implementation, hide failures, or add placeholder logic unless the user explicitly asks for a prototype.
- Use current official docs for unstable or recently changed packages, APIs, frameworks, SDKs, or platform behavior.

## Stack and UI Neutrality

- Detect the UI stack from the repo: framework, router, styling approach, design system, component library, state management, test setup, and build tooling.
- Use what the project already uses. Do not force React, Next.js, Tailwind, shadcn/ui, Radix, Vue, Svelte, Angular, Three.js, Framer Motion, Bootstrap, Material UI, or any other UI technology.
- Treat technology-specific skills and references as optional adapters. Load them only when the repo uses that technology or the user requests it.
- Preserve existing design tokens, components, accessibility patterns, icon system, spacing, typography, and theming conventions.
- When no UI convention exists, choose the simplest native approach for the current stack and document the decision briefly.
- Introduce a new dependency only when it materially reduces risk or complexity, and explain the trade-off.

## Code Quality

- Write clean, readable, maintainable code.
- Follow established architectural patterns and API contracts.
- Keep edits scoped to the requested outcome.
- Handle edge cases, errors, security implications, and performance considerations relevant to the change.
- Add comments only for non-obvious logic, constraints, or decisions.
- Prioritize functionality, clarity, and correctness over formatting churn.
- Use `code-reviewer` for meaningful implementation work or risky changes.

## Testing and Validation

- Run the closest existing compile, typecheck, lint, test, or preview command after code changes.
- Use the repository's own scripts and tooling before adding new tools.
- Do not ignore failing tests or weaken tests to pass CI.
- Do not use fake data, mocks, cheats, or temporary shortcuts to conceal broken behavior.
- If validation cannot run, record the exact command, the reason, and the remaining risk.

## External Tools

- Use `gh` for GitHub work when available and relevant.
- Use database CLIs such as `psql` only when the task requires real database inspection and credentials/environment are available.
- Use media, browser, or multimodal skills only when the task actually needs screenshots, images, video, documents, or browser verification.
- Use sequential-thinking/debugging skills for complex analysis, not routine edits.

## Pre-Commit and Push

- Run relevant checks before committing or pushing.
- Keep commits focused on the actual changes.
- Do not commit secrets, `.env` files, API keys, credentials, tokens, or private data.
- Use clean, professional commit messages. Prefer conventional commit format when the project uses it.
- Do not mention AI authorship in commit messages unless the user or project policy requires it.
