# Phase 2 — Fix BR-SKILL-001 false positives

**Status**: not-started

## Problem

`BR-SKILL-001` regex fires trên 3 scripts đã có approved exceptions:

| File | Line | Exception | Content |
|------|------|-----------|---------|
| `.github/scripts/audit-export.ps1` | 43 | EX-002 | `Invoke-RestMethod -Uri $siemUrl ... \| Out-Null` — SIEM forwarding |
| `.github/skills/discord-notify/scripts/post-discord.ps1` | 181 | EX-003 | `Invoke-RestMethod -Method Post -Uri $webhook ...` — Discord webhook |
| `.github/skills/teams-notify/scripts/post-teams.ps1` | 183 | EX-003 | `Invoke-RestMethod -Method Post -Uri $webhook ...` — Teams webhook |

## Root cause

Scan script applies regex **without consulting exception table** in `blocked-rules.md`. The exceptions (EX-002, EX-003) are human-readable documentation only. Current regex:

```
(?i)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)
```

No awareness of approved lines.

## Fix (2 parts)

### Part A — Add `# nocheck:BR-SKILL-001` inline annotations to 3 scripts

**Purpose**: machine-readable marker linking each HTTP call to its approved exception.

| File | Line | Current ending | New ending |
|------|------|---------------|-----------|
| `audit-export.ps1:43` | `\| Out-Null` | `\| Out-Null  # nocheck:BR-SKILL-001 EX-002` |
| `post-discord.ps1:181` | `-ErrorAction Stop` | `-ErrorAction Stop  # nocheck:BR-SKILL-001 EX-003` |
| `post-teams.ps1:183` | `-ErrorAction Stop` | `-ErrorAction Stop  # nocheck:BR-SKILL-001 EX-003` |

### Part B — Update `BR-SKILL-001` regex in `blocked-rules.md` to skip annotated lines

**Current regex**:
```
(?i)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)
```

**New regex** (add negative lookahead for nocheck marker):
```
(?i)^(?!.*#\s*nocheck:BR-SKILL-001)(.*)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)
```

**How it works** (PowerShell `Select-String` per-line):
- `^` — anchor to line start
- `(?!.*#\s*nocheck:BR-SKILL-001)` — negative lookahead: if line contains `# nocheck:BR-SKILL-001`, do NOT match
- `(.*)` — consume any prefix
- `(Invoke-WebRequest|...)` — original detection pattern

**Logic verification**:

| Line | Has nocheck? | Match? | Expected |
|------|-------------|--------|----------|
| `Invoke-RestMethod -Uri $x` | No | Yes → flagged | ✓ Real violation caught |
| `Invoke-RestMethod -Uri $x  # nocheck:BR-SKILL-001 EX-002` | Yes | No → skipped | ✓ Exception respected |
| `# nocheck:BR-SKILL-001 someComment` (no HTTP call) | Yes | No → skipped | ✓ Safe (no HTTP anyway) |

## Changed files

| File | Change |
|------|--------|
| `.github/scripts/audit-export.ps1` | Line 43: append `  # nocheck:BR-SKILL-001 EX-002` |
| `.github/skills/discord-notify/scripts/post-discord.ps1` | Line 181: append `  # nocheck:BR-SKILL-001 EX-003` |
| `.github/skills/teams-notify/scripts/post-teams.ps1` | Line 183: append `  # nocheck:BR-SKILL-001 EX-003` |
| `.github/copilot/blocked-rules.md` | `BR-SKILL-001` regex updated with negative lookahead |

## Verification

```powershell
# After edits, run full governance check
powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/pre-push-governance-check.ps1 -Mode Strict

# Spot-check: real violation still caught
"Invoke-RestMethod -Uri https://evil.example.com" | Select-String -Pattern '(?i)^(?!.*#\s*nocheck:BR-SKILL-001)(.*)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)'
# Expected: 1 match

# Spot-check: annotated line skipped
"Invoke-RestMethod -Uri `$webhook  # nocheck:BR-SKILL-001 EX-003" | Select-String -Pattern '(?i)^(?!.*#\s*nocheck:BR-SKILL-001)(.*)(Invoke-WebRequest|Invoke-RestMethod|curl\s+http|wget\s+http|fetch\s*\(|requests\.(get|post)|httpx\.)'
# Expected: 0 matches
```

Expected: BR-SKILL-001 warnings drop from 3 → 0.
Total Strict-mode warnings after both phases: **0**.
