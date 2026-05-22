---
description: ⚡⚡⚡ Full dev loop — enforces analyze → plan → code → review chain based on change complexity. Use instead of /code for anything non-trivial.
argument-hint: [task description]
---

## Task

<task>$ARGUMENTS</task>

---

## Step 1 — Classify Complexity (ALWAYS)

Before doing anything, state out loud:

```
Change touches: [N files estimated]
Domain risk:    [auth / data / payments / API / migration / UI / config / other]
Blast radius:   LOW | MEDIUM | HIGH | CRITICAL
```

| Signal                                                  | Blast Radius |
| ------------------------------------------------------- | ------------ |
| Single file, cosmetic/copy/label change                 | LOW          |
| New feature, multi-file, refactor                       | MEDIUM       |
| Touches auth / data model / payments / public API       | HIGH         |
| DB migration / shared utility / security / cross-module | CRITICAL     |

---

## Step 2 — Route Based on Complexity

### LOW blast radius → Quick path

1. Implement directly (no `code-analyst`, no `planner`)
2. Inline self-review before finishing (Karpathy surgical check)
3. Run compile/lint — state evidence

### MEDIUM blast radius → Standard path

1. `planner` — create plan with verifiable success criteria
2. Wait for user approval before writing code
3. Implement per plan
4. `code-reviewer` — quality + security check
5. Run tests — state evidence

### HIGH / CRITICAL blast radius → Full path

1. `code-analyst` — map architecture, data flows, blast radius
2. `planner` — plan based on analyst report, wait for **explicit approval**
3. Implement per plan
4. `code-reviewer` — full review including OWASP, data integrity
5. `tester` — run test suite, validate coverage
6. `docs-manager` — if API / config / behavior changed

---

## Step 3 — Documentation Gate

Trigger `docs-manager` **automatically** if any of:

- New feature shipped
- Public API or CLI interface changed
- Config / env variables changed
- DB migration run
- Security behavior changed

Skip docs only for: pure bug fixes with no behavior change, cosmetic changes.

---

**IMPORTANT:** Never claim done without running compile/lint/test and stating the evidence.  
**IMPORTANT:** Check `.github/copilot/blocked-rules.md` before touching auth, payments, or migrations.
