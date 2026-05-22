---
name: ui-styling
description: Implement, refactor, and review user interface styling in the user's existing stack. Use for responsive layouts, accessible components, design tokens, themes, dark mode, forms, navigation, tables, dashboards, visual polish, and UI consistency. First discover the project's framework, component library, CSS strategy, icon set, and design system; then adapt guidance to that stack. Do not force Tailwind CSS, shadcn/ui, Radix UI, React, or any other UI technology unless the project already uses it or the user requests it.
---

# UI Styling

Create polished, accessible, maintainable UI using the technology already present in the project.

## Stack Discovery

Before implementing UI:

1. Inspect package manifests, lockfiles, configs, imports, theme files, style directories, component folders, and docs.
2. Identify the framework, rendering model, CSS approach, component library, icon set, animation library, test tools, and design tokens.
3. Reuse existing primitives and conventions.
4. If the project has no clear convention, choose the simplest native approach for the current stack.

## Technology Neutral Defaults

- Use semantic markup or platform-native components where possible.
- Preserve existing tokens for color, spacing, radius, typography, elevation, and motion.
- Keep styling close to the local convention: CSS modules, global CSS, Sass, utility classes, CSS-in-JS, native mobile styles, XML layouts, templates, or design-system APIs.
- Prefer existing accessible primitives for dialogs, menus, selects, tabs, tooltips, toasts, and forms.
- Add a dependency only when it solves a real accessibility, complexity, or maintainability problem.

## UI Quality Checklist

- Layout works across expected viewport and container sizes.
- Text fits without overlap or clipping.
- Interactive elements have hover, focus, active, disabled, loading, empty, and error states where relevant.
- Keyboard navigation and screen reader labels work for custom controls.
- Contrast meets WCAG AA unless the project has a stricter rule.
- Touch targets are comfortable on mobile.
- Motion respects reduced-motion preferences.
- Dark mode and theming stay consistent when the project supports them.
- Components remain reusable without over-abstracting.

## Reference Selection

Load references only when they match the project:

- `references/shadcn-components.md`: Use only for projects already using shadcn/ui or when the user asks for it.
- `references/shadcn-theming.md`: Use only for shadcn/ui theming.
- `references/shadcn-accessibility.md`: Use when Radix/shadcn primitives are present or being requested.
- `references/tailwind-utilities.md`: Use only for Tailwind CSS projects.
- `references/tailwind-responsive.md`: Use only for Tailwind CSS responsive work.
- `references/tailwind-customization.md`: Use only for Tailwind CSS configuration.
- `references/canvas-design-system.md`: Use for canvas/poster/visual composition tasks.

## Optional Automation

Use scripts only when the matching stack is present:

- `scripts/shadcn_add.py`: Add shadcn/ui components.
- `scripts/tailwind_config_gen.py`: Generate Tailwind configuration.

Do not run these scripts in projects that do not use the relevant technology.

## Implementation Workflow

1. Discover the current UI system.
2. Find the nearest existing component or pattern.
3. Implement the smallest change that satisfies the UX.
4. Preserve naming, file placement, and styling conventions.
5. Validate with the repo's existing build, lint, tests, browser tools, or screenshots.
6. Document new reusable tokens or patterns only when they should guide future work.

## Best Practices

1. Let the product's existing system lead.
2. Prefer accessible primitives over custom complex controls.
3. Use design tokens instead of one-off values.
4. Keep visual hierarchy intentional: spacing, contrast, alignment, and typography should do the work.
5. Optimize for maintainability before novelty.
