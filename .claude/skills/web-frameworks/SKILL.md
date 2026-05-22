---
name: web-frameworks
description: Understand, build, refactor, and validate web applications using the framework and tooling already present in the user's project. Use for routing, rendering, data fetching, monorepos, build pipelines, shared packages, SSR/SSG/ISR/RSC-style concepts, icons, performance, and deployment. First discover the actual stack from repo evidence; do not force Next.js, React, Turborepo, RemixIcon, or any specific framework/library unless the project uses it or the user requests it.
---

# Web Frameworks

Work with modern web applications by adapting to the existing project stack.

## Stack Discovery

Before choosing patterns:

1. Inspect manifests, lockfiles, framework configs, route folders, build scripts, deployment files, and imports.
2. Identify framework, routing model, rendering model, data fetching, state management, styling, icons, tests, and deployment target.
3. Prefer existing conventions over new framework idioms.
4. Use technology-specific references only when the project matches them.

## Framework-Neutral Concerns

- Routing and navigation
- Layouts, templates, and shared shells
- Server/client rendering boundaries
- Data loading, caching, mutation, and invalidation
- Error, loading, empty, and offline states
- Forms and validation
- Authentication/session integration
- Asset, image, font, and bundle optimization
- Accessibility and metadata/SEO where relevant
- Build, test, lint, typecheck, and deploy workflows
- Monorepo package ownership and task orchestration

## Reference Selection

Load references only when relevant:

- `references/nextjs-app-router.md`: Next.js App Router projects.
- `references/nextjs-server-components.md`: Next.js/RSC boundary questions.
- `references/nextjs-data-fetching.md`: Next.js data fetching and caching.
- `references/nextjs-optimization.md`: Next.js image/font/script/bundle optimization.
- `references/turborepo-setup.md`: Turborepo setup or migration.
- `references/turborepo-pipelines.md`: Turborepo task graph work.
- `references/turborepo-caching.md`: Turborepo cache behavior.
- `references/remix-icon-integration.md`: Projects using RemixIcon or explicitly requesting it.

## Optional Scripts

Use scripts only when the matching stack is present or requested:

- `scripts/nextjs_init.py`: Initialize a Next.js project.
- `scripts/turborepo_migrate.py`: Migrate or configure Turborepo.

Do not run framework initialization scripts inside an existing project unless the user asked for that framework or the repo already uses it.

## Implementation Workflow

1. Discover the current framework and app structure.
2. Locate the nearest existing route, page, component, service, or package pattern.
3. Choose the smallest change compatible with that architecture.
4. Preserve server/client boundaries, data contracts, and deployment assumptions.
5. Validate with existing commands such as build, typecheck, lint, tests, preview, or framework-specific checks.
6. Document new framework conventions only when future contributors need them.

## Best Practices

1. Match the repo before matching a tutorial.
2. Keep data fetching and mutation paths explicit.
3. Treat loading, error, and empty states as part of the feature.
4. Optimize after correctness, unless performance is the task.
5. In monorepos, define package ownership and avoid cross-package shortcuts.
6. Prefer official framework docs when behavior may have changed recently.
