---
description: Audit a skill, agent, or command file for security risks before installing. Usage: /secure-skill [path-or-name]
---

# /secure-skill — Security Audit Before Install

Runs the `skill-security-auditor` agent on any skill package, agent definition, or command file before it is installed or activated. **Always run this before installing third-party skills.**

## Usage

```
/secure-skill .claude/skills/some-skill/
/secure-skill path/to/downloaded-skill/
/secure-skill https://github.com/owner/repo/tree/main/skill-name
```

## What Gets Checked

| Check                  | What It Catches                                              |
| ---------------------- | ------------------------------------------------------------ |
| Prompt injection scan  | Override instructions, identity hijacking                    |
| Command injection scan | `eval()`, unsanitized shell vars, subprocess abuse           |
| Data exfiltration scan | HTTP calls to unknown domains, `.env`/`.ssh` reads           |
| Privilege escalation   | `bypassPermissions`, `--allow-unrestricted-file-access`      |
| Supply chain scan      | Typosquatting packages, malicious `postinstall` scripts      |
| Quality gate           | Missing frontmatter, hardcoded secrets, LLM calls in scripts |

## Verdict

- **PASS** — Safe to install
- **WARN** — Review findings, get human approval, then install
- **FAIL** — Do NOT install. Report saved to `./plans/security-audits/`

## Audit Report

Saved automatically to `./plans/security-audits/[skill-name]-[YYYYMMDD].md`.

## Non-Negotiable Rules

- A single CRITICAL finding = FAIL, no override allowed
- WARN findings require explicit human review and approval before install
- Re-audit after ANY changes to a previously WARN/FAIL skill
