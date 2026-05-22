# Skills Overview

Skills are focused instruction folders that Claude loads only when a task needs specialized knowledge, workflows, scripts, or references.

## Current Pattern

- Keep each skill focused on one domain or workflow.
- Put the trigger logic in `SKILL.md` frontmatter `description`.
- Keep `SKILL.md` concise and procedural.
- Move long examples, framework-specific details, API notes, and implementation variants into `references/`.
- Use scripts for repeatable or fragile operations.
- Load references only when the current task needs them.
- Prefer the user's existing project stack and conventions over introducing new technology.

## Skill Selection

Before using a skill:

1. Inspect the task and the repository context.
2. Activate only skills that directly help.
3. For UI/frontend work, discover the existing framework, styling system, component library, design tokens, and test tools first.
4. Treat framework-specific references as adapters, not defaults.

## Main Skill Groups

## Design and UI

- **aesthetic**: Visual quality, UX, accessibility, hierarchy, typography, color, interaction, storytelling, and design documentation.
- **frontend-design**: Create distinctive, production-grade frontend interfaces with high design quality.
- **ui-styling**: Stack-neutral UI styling and implementation guidance. Uses framework-specific references only when the repo uses them or the user requests them.
- **chrome-devtools**: Browser inspection, screenshots, console/network checks, and UI verification.
- **threejs**: 3D/WebGL work when the project actually needs an immersive or real-time 3D experience.

## Engineering

- **backend-development**: API, architecture, auth, security, performance, testing, and backend code quality.
- **frontend-development**: Stack-aware frontend implementation guidance; detects the current framework before loading framework-specific references.
- **web-frameworks**: Web framework patterns, routing, rendering, data fetching, monorepos, build pipelines, and deployment while respecting the repo's existing stack.
- **mobile-development**: React Native, Flutter, Swift/SwiftUI, Kotlin/Jetpack Compose. Mobile-first design, offline-first, platform guidelines, app store deployment.
- **devops**: Cloudflare (Workers, R2, D1, KV, Pages), Docker, GCP (Compute Engine, GKE, Cloud Run). CI/CD, serverless, container management.
- **code-review**: Review changed code for bugs, regressions, maintainability, security, and missing tests.
- **debugging**: Reproduce, diagnose, and fix failures with systematic four-phase framework.
- **problem-solving**: Systematic techniques for complexity spirals, innovation blocks, recurring patterns, and assumption constraints.
- **sequential-thinking**: Structure complex reasoning when the solution path is unclear.
- **planning**: Create detailed technical implementation plans through research, codebase analysis, and solution design.
- **research**: Research and analyze technical solutions for scalable, secure, maintainable systems.

## Integrations and Domains

- **better-auth**: Better Auth setup and integration when the project uses or requests Better Auth.
- **payment-integration**: SePay (Vietnamese VietQR, bank transfers) and Polar (SaaS subscriptions, usage-based billing) payment integrations.
- **shopify**: Shopify apps, themes, extensions, and platform-specific patterns.
- **mcp-management**: MCP server and tool integration management.
- **mcp-builder**: Create high-quality MCP servers in Python (FastMCP) or Node/TypeScript (MCP SDK).
- **ai-multimodal**: Image, video, audio, document, and multimodal processing via Google Gemini API.
- **google-adk-python**: Build, evaluate, and deploy AI agents with Google ADK for Python.
- **databases**: MongoDB and PostgreSQL — schemas, queries, aggregations, indexes, migrations, backup.
- **media-processing**: FFmpeg and ImageMagick for video/audio encoding, image manipulation, format conversion.

## Documents

- **document-skills/docx**: Create and edit Word documents with tracked changes, comments, and formatting.
- **document-skills/xlsx**: Create and edit Excel spreadsheets with formulas, data analysis, and visualization.
- **document-skills/pptx**: Create and edit PowerPoint presentations with layouts and speaker notes.
- **document-skills/pdf**: Extract text/tables, create, merge/split PDFs and fill forms.

## Research & Discovery

- **docs-seeker**: Search technical documentation via llms.txt sources and context7.com. Use for library docs, framework references, and GitHub repo analysis.
- **repomix**: Package codebases into single AI-friendly files for analysis, security audits, and LLM context.

## Testing & Quality Assurance

- **e2e-automation-testing**: End-to-end and automation testing with Playwright (TypeScript), Selenium (Java), Appium (Mobile), and REST API testing. Covers POM, locator strategy, smart waits, flaky test analysis, CI/CD integration, Jira/Xray/Allure reporting. Inspired by Antigravity Testing Kit by Anh Tester.

## Meta

- **skill-creator**: Create or refine skills.
- **claude-code**: Claude Code features, setup, configuration, slash commands, MCP, hooks, CI/CD, and enterprise deployment.

## Skill Versioning

Every `SKILL.md` should include a `version` field in its frontmatter:

```markdown
---
name: my-skill-name
version: 1.0.0
last_updated: YYYY-MM-DD
description: What this skill does and when to use it.
---
```

- Bump `version` (semver) whenever skill instructions, references, or workflow steps change meaningfully.
- Update `last_updated` on every edit.
- Breaking workflow changes → bump major version (e.g. `1.x.x` → `2.0.0`).
- New references or steps → bump minor version.
- Typo/clarification fixes → bump patch version.

## Skill Health Check

Before using a skill, verify it is healthy:

1. **SKILL.md exists** — `ls .claude/skills/<name>/SKILL.md`
2. **Frontmatter is valid** — file starts with `---`, has `name` and `description` fields
3. **References resolve** — every `references/<file>.md` listed in SKILL.md actually exists in the folder
4. **No broken cross-references** — paths like `.claude/workflows/`, `./docs/` (runtime-created files) are acceptable; paths like `./docs/development-rules.md` that point to non-existent static files are not
5. **Version is set** — `version` field present in frontmatter

Run a quick health check across all skills:

```bash
for dir in .claude/skills/*/; do
  skill="$dir/SKILL.md"
  if [ ! -f "$skill" ]; then echo "MISSING SKILL.md: $dir"; continue; fi
  head -1 "$skill" | grep -q "^---" || echo "MISSING FRONTMATTER: $skill"
  grep -q "^name:" "$skill" || echo "MISSING name: $skill"
  grep -q "^version:" "$skill" || echo "MISSING version: $skill"
done
```

## Creating or Updating Skills

Every skill needs a folder with `SKILL.md`:

```markdown
---
name: my-skill-name
version: 1.0.0
last_updated: YYYY-MM-DD
description: What this skill does and the concrete situations when Claude should use it.
---

# My Skill Name

Core workflow and instructions.

## References

- `references/specific-topic.md`: Read when that topic is needed.
```

Prefer short, action-oriented skill bodies. Put stack-specific examples and long guidance into references so Claude can load them only when relevant.
