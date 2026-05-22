---
name: aesthetic
description: Create, review, and improve aesthetically strong, usable, accessible interfaces in any existing UI stack. Use when designing UI/UX, auditing visual quality, analyzing inspiration screenshots, defining design guidelines, improving hierarchy, typography, color, spacing, micro-interactions, storytelling, or documenting design decisions. Adapt to the user's current framework, component library, styling system, and design tokens instead of forcing a specific technology.
---

# Aesthetic

Create interfaces that are beautiful, useful, accessible, and consistent with the product's existing technology and design language.

## First Move: Discover the Current System

Before designing or implementing:

1. Inspect the repo for framework, routing, styling, component library, tokens, icons, animation approach, and test tools.
2. Read existing design docs such as `docs/design-guidelines.md`, `docs/design-guideline.md`, Storybook, Figma notes, theme files, or component docs.
3. Reuse the project's current UI primitives and patterns.
4. Treat any technology-specific reference as optional. Load it only when the project already uses that technology or the user asks for it.

## Core Framework

### 1. BEAUTIFUL: Visual Quality

Study high-quality examples, extract principles, and adapt them to the product context. Evaluate hierarchy, spacing, typography, color, rhythm, imagery, and density.

Read `references/design-principles.md` when you need detailed guidance.

### 2. RIGHT: Function and Accessibility

Make the interface understandable, reachable, and resilient. Prioritize semantics, keyboard behavior, contrast, text fit, responsive layout, loading states, empty states, and error states.

Read `references/design-principles.md` for design systems and WCAG guidance.

### 3. SATISFYING: Interaction

Use motion and micro-interactions to clarify state changes and provide feedback. Keep motion purposeful, fast, and respectful of reduced-motion preferences.

Read `references/micro-interactions.md` for timing and easing guidance.

### 4. PEAK: Story and Memory

Add narrative or expressive moments only when they serve the product, audience, and task. Use restraint; clarity beats spectacle.

Read `references/storytelling-design.md` for narrative patterns.

## Workflows

### Analyze Inspiration

1. Capture relevant screens from sources such as Mobbin, Awwwards, Dribbble, Behance, product sites, or competitor apps.
2. Analyze layout, hierarchy, typography, color, components, spacing, interaction, accessibility, and why the design works.
3. Translate findings into principles compatible with the current project stack.
4. Document durable decisions in the project's design guidelines.

### Generate or Iterate Visual Direction

1. Define audience, product goal, content density, platform, constraints, brand tone, and current UI stack.
2. Generate or sketch directions only when visual exploration is useful.
3. Score outputs against the four-stage framework.
4. Iterate on concrete weaknesses, not vague taste.
5. Convert the winning direction into reusable tokens, components, or guidelines in the existing system.

### Implement UI Improvements

1. Use the repo's existing components, CSS strategy, tokens, and accessibility patterns.
2. Keep layout stable across mobile, tablet, and desktop.
3. Ensure content fits containers and does not overlap.
4. Add interaction states: hover, focus, active, disabled, loading, empty, and error where relevant.
5. Validate visually and functionally with the project's available tools.

## Documentation

Use `assets/design-guideline-template.md` when a project needs a design guideline document.
Use `assets/design-story-template.md` when a project needs narrative or brand storytelling documentation.

Prefer `./docs/design-guidelines.md` if it already exists. If no convention exists, use `./docs/design-guideline.md`.

## Related Skills

- `ai-multimodal`: Analyze screenshots, images, videos, documents, and generated design assets.
- `chrome-devtools`: Capture and inspect browser UI.
- `media-processing`: Refine generated image/video assets.
- `ui-styling`: Apply stack-neutral UI styling guidance and load technology-specific references only when they match the project.
- `web-frameworks`: Understand or adapt web framework patterns without forcing a framework change.

## Key Principles

1. Respect the user's stack and design system.
2. Study strong examples, then adapt rather than imitate.
3. Balance beauty with usability, accessibility, and performance.
4. Document decisions that future contributors should reuse.
5. Prefer durable product clarity over trend chasing.
