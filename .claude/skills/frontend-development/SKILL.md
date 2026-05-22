---
name: frontend-development
description: Frontend development guidance for building, refactoring, and validating user-facing application code in the user's existing frontend stack. Use for components, pages/screens, routes, forms, data fetching, state, accessibility, performance, file organization, and UI integration after first detecting the project's actual framework, styling system, component library, routing, data layer, and test tools. Includes React/MUI/TanStack references, but use those only when the repo already uses that stack or the user explicitly requests it.
---

# Frontend Development

Build frontend features by adapting to the project in front of you. This skill is stack-aware, not stack-prescriptive.

## First: Detect the Stack

Before writing or recommending frontend code:

1. Inspect package manifests, lockfiles, framework configs, route folders, style files, component directories, and imports.
2. Identify the framework/runtime, language, routing, rendering model, data fetching, state management, component library, styling approach, icons, validation, and test tools.
3. Read nearby components/pages/screens before creating new patterns.
4. Reuse existing conventions unless the user asks for a redesign or migration.
5. If no convention exists, choose the simplest native pattern for the current stack and explain the choice briefly.

## Universal Frontend Checklist

- Match existing file placement, naming, exports, and composition style.
- Preserve current design tokens, components, accessibility patterns, and styling strategy.
- Handle loading, empty, error, disabled, success, and optimistic states where relevant.
- Keep forms accessible: labels, validation messages, keyboard flow, focus behavior.
- Keep layouts responsive and stable. Text must not overlap or clip.
- Keep state close to where it belongs: local, URL, server cache, global store, or persistent storage.
- Use the existing data layer and cache invalidation strategy.
- Avoid new dependencies unless they remove meaningful risk or complexity.
- Validate with the repo's existing typecheck, lint, tests, build, preview, browser checks, or screenshots.

## Technology Adapters

Load these references only when they match the detected project stack:

- `resources/component-patterns.md`: React + TypeScript component patterns.
- `resources/data-fetching.md`: TanStack Query / Suspense data-fetching patterns.
- `resources/file-organization.md`: Feature-folder organization for React-style apps.
- `resources/styling-guide.md`: MUI v7 `sx` and theme patterns.
- `resources/routing-guide.md`: TanStack Router patterns.
- `resources/loading-and-error-states.md`: React Suspense, error, and loading-state guidance.
- `resources/performance.md`: React performance patterns.
- `resources/typescript-standards.md`: TypeScript standards for frontend code.
- `resources/common-patterns.md`: React Hook Form, Zod, dialogs, server-state mutation patterns.
- `resources/complete-examples.md`: Full React/MUI/TanStack examples.

Do not load or follow React/MUI/TanStack references in Vue, Svelte, Angular, Flutter, native mobile, server-rendered template, or plain HTML/CSS projects unless the user explicitly asks to migrate or compare.

## Implementation Workflow

1. **Locate the pattern**: Find the closest existing page/screen/component/route/service.
2. **Define the behavior**: Clarify user flow, data needs, states, validation, and accessibility.
3. **Implement narrowly**: Change only the files needed for the feature.
4. **Integrate with existing systems**: Data fetching, routing, styling, auth, i18n, forms, notifications, analytics, and tests.
5. **Validate**: Run existing checks and inspect UI behavior when applicable.
6. **Document only durable patterns**: Update docs when the change creates a reusable convention or alters setup/architecture.

## Decision Rules

- Prefer existing components over creating new primitives.
- Prefer existing state/data libraries over adding alternatives.
- Prefer accessibility and clarity over visual novelty.
- Prefer small, local refactors over broad rewrites.
- If a proposed pattern conflicts with local convention, follow the local convention unless there is a clear defect.
- If the user asks for "best practice", translate it through the project's actual constraints.

## React/MUI/TanStack Profile

Some bundled references describe a specific React + TypeScript + MUI + TanStack stack. Use that profile only when evidence exists in the repo, such as:

- `react`, `@mui/*`, `@tanstack/react-query`, or `@tanstack/react-router` dependencies.
- Existing `sx` theme usage, `React.FC`, Suspense boundaries, feature folders, or TanStack route files.
- User explicitly asks to use that stack.

When this profile applies, load only the reference that matches the current task instead of reading every resource.

## Related Skills

- `ui-styling`: Stack-neutral styling, responsive layout, theming, and component polish.
- `aesthetic`: Visual hierarchy, UX, accessibility, and design documentation.
- `web-frameworks`: Framework routing/rendering/data/deployment concerns.
- `code-review`: Review and verification gates before completion claims.
