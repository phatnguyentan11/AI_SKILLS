---
description: Activate an agent persona for cross-domain work. Usage: /persona [name] — e.g. /persona startup-cto
---

# /persona — Activate Agent Persona

Activates a cross-domain agent persona that combines multiple skill loadouts with a specific thinking style and communication approach.

## Available Personas

| Persona           | When to Use                                                            |
| ----------------- | ---------------------------------------------------------------------- |
| `startup-cto`     | Architecture decisions, tech stack, build-vs-buy, technical leadership |
| `growth-marketer` | Content strategy, SEO/AEO, launch planning, channel optimization       |

## Usage

```
/persona startup-cto
/persona growth-marketer
```

## What Happens

1. Load the persona definition from `.claude/agents/personas/[name].md`
2. Adopt the persona's mental model and communication style
3. Activate the persona's skill loadout based on the current task
4. Maintain persona identity for the duration of the conversation

## How to Deactivate

Say "exit persona" or start a new conversation to return to default agent behavior.

## Creating Custom Personas

Copy `.claude/agents/personas/startup-cto.md` as a template. Personas need:

- `name` and `description` frontmatter
- Mental model / priority order
- Skill loadout (which `.claude/skills/` to activate)
- Decision frameworks specific to the domain
- Communication style guidelines
- Anti-patterns the persona actively fights
