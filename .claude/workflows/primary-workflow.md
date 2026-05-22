# Primary Workflow

**IMPORTANT:** Analyze `.claude/skills/*` and activate only the skills that fit the current task.
**IMPORTANT:** Preserve context. Load only the files, references, and agents needed for the next decision.
**IMPORTANT:** Follow the user's existing stack, architecture, and conventions before introducing any new technology.

## 1. Understand the Work

- Restate the concrete goal in one or two sentences when the task is ambiguous.
- Inspect the existing codebase, docs, configs, package files, and nearby implementation before planning.
- Identify the project stack from evidence in the repo, not from assumptions.
- Prefer existing framework patterns, component systems, design tokens, test tools, build scripts, and deployment conventions.
- If the task depends on current external docs, use official or primary sources and cite the relevant version/date when useful.

## 2. Plan with Progressive Disclosure

Planning threshold — match the overhead to the blast radius:

| Change type | Required step |
|-------------|--------------|
| Single-file cosmetic / label / copy | Proceed directly; self-review before finishing |
| Multi-file or new feature | Use `planner`; get approval before writing code |
| Touches auth / data model / payments / migration / public API | `code-analyst` first, then `planner` + explicit approval |

- For research-heavy work, split independent questions across `researcher` agents and pass only the minimum context they need.
- Store durable plans in `./plans` only when the work spans phases, teams, or later sessions.
- Keep plan entry points short: goal, scope, decisions, phase links, status, risks, and validation commands.
- Avoid over-planning simple tasks. A short checklist is enough when the path is clear.

## 3. Implement

- Edit existing files directly unless a new file is the natural place in the current architecture.
- Write clean, readable, maintainable code that matches local conventions.
- Keep the change focused on the requested behavior and avoid unrelated refactors.
- Handle edge cases, error states, loading states, accessibility, and security where they touch the task.
- For UI work, implement with the user's existing technology and design system. Do not force React, Next.js, Tailwind, shadcn/ui, Three.js, or any other library unless the project already uses it or the user asks for it.
- If a new dependency or technology is genuinely useful, explain why, compare the trade-off, and prefer the smallest addition that solves the problem.

## 4. Validate

- After creating or modifying code, run the closest compile, typecheck, lint, unit, integration, or UI verification command available in the repo.
- Use the existing test runner and scripts before inventing new validation commands.
- Do not fake data, mock away real behavior, skip failing tests, or use temporary tricks just to pass the build.
- If tests fail, analyze the failure, fix the cause, and rerun the relevant checks.
- For UI changes, verify responsive behavior, text fit, keyboard access, focus states, and visual regressions with the tools already available.
- **Max-retry rule:** If the same verification failure repeats 3 times after attempted fixes, STOP. Report the exact command, output, root cause hypothesis, and what is needed to unblock. Do not loop further without new information.

## 5. Review and Document

- Use `code-reviewer` for broad or risky changes; for tiny edits, perform a local review before finishing.
- Update docs only when behavior, setup, architecture, or user workflow changed.
- Use `docs-manager` for substantial documentation updates.
- Document breaking changes, migration steps, and unresolved risks clearly.
- Finish only when implementation, validation, and any required docs are complete or when a blocker is explicitly reported.

## 6. Debugging Loop

- For bugs, reproduce or locate the failure before changing code.
- Use `debugger` for unclear, repeated, production, CI/CD, or cross-system failures.
- Implement the smallest fix that addresses the root cause.
- Delegate or run tests again after the fix.
- If validation remains blocked by environment or missing credentials, report the exact command, failure, and what is needed next.
