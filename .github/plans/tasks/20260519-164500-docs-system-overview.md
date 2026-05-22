# Plan: docs — system overview, scoring, usage guide

| Field           | Value                  |
| --------------- | ---------------------- |
| **Timestamp**   | 2026-05-19T16:45:00Z   |
| **Branch slug** | `docs-system-overview` |
| **Risk class**  | `low`                  |
| **Author**      | Copilot (chat-to-pr)   |

## Goal

Create `.github/docs/system-overview.md` — a single comprehensive English + Vietnamese reference document covering:

1. System overview with architecture diagrams
2. System scoring / maturity evaluation
3. Usage guide (quick-start + command reference)

This fills a gap in `.github/docs/`: the existing technical records (`project-docs-base.md`, `README.md`, `threat-model.md`) do not contain an entry-point overview for engineers reading the repo for the first time. The introduce layer (`01-system-overview.md`, `02-huong-dan-su-dung.md`) is human-facing onboarding; this new file is a technical summary aligned with the docs-base record standard.

## Scope

| File                              | Action                           |
| --------------------------------- | -------------------------------- |
| `.github/docs/system-overview.md` | **CREATE** — primary deliverable |
| `.github/docs/README.md`          | **EDIT** — add link to new file  |

## Non-goals

- Do not modify `introduce/` files
- Do not restructure existing docs folders
- Do not add new skills, agents, or prompts
- Do not change governance logic

## Affected files

```
.github/docs/system-overview.md   (new)
.github/docs/README.md            (add link)
```

## Business logic / data flow

Docs-only change. No runtime logic, no auth, no PII. Read-only impact on any downstream process.

## Risks

| Risk                                     | Likelihood | Mitigation                                                                                                          |
| ---------------------------------------- | ---------- | ------------------------------------------------------------------------------------------------------------------- |
| Content duplication with introduce layer | Low        | system-overview.md targets the `.github/docs/` audience (technical records) not the onboarding audience (introduce) |
| Stale scoring if system evolves          | Low        | Scoring section is dated and versioned; `docs-base-maintenance` skill defines update policy                         |

## Rollback

`git revert HEAD` — removes only docs additions, no logic change.

## Verification commands

```powershell
pwsh -File .github/scripts/lint-skills.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Warn
```

## Docs impact

- `.github/docs/system-overview.md` is the deliverable.
- `.github/docs/README.md` gains a link.

## Approvals

Docs-only change; no plan approval gate (banking-grade-engineering.instructions.md: "unless the request is explicitly docs-only").

## Unresolved questions

None.
