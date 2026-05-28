#Requires -Version 5.1
<#
.SYNOPSIS
    Delete plan folders with Status=draft or Status=implemented. Keep Status=approved.

.DESCRIPTION
    Scans .github/plans/ (and plans/ if present) for 00-overview.md files.
    Deletes the entire plan folder when Status is "draft" or "implemented".
    Keeps "approved" plans — they are still active and required by plan-gate-check.ps1.

    Enforcement rule: BR-GATE-001 — approved plans must not be deleted (they are
    the artifact that unblocks code commits).

.PARAMETER Force
    Skip confirmation prompts. Delete matching plan folders immediately.

.EXAMPLE
    # Interactive — prompts for each folder
    pwsh .github/scripts/remove-memory.ps1

    # Non-interactive — delete all draft/implemented without prompting
    pwsh .github/scripts/remove-memory.ps1 -Force

    # Dry run — print what would be deleted
    pwsh .github/scripts/remove-memory.ps1 -WhatIf

    # Called from install.ps1
    .\install.ps1 -RemoveMemory -Force
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Force
)

$ErrorActionPreference = "SilentlyContinue"

function Write-Info { param([string]$m) Write-Host "[remove-memory] $m" }
function Write-OK   { param([string]$m) Write-Host "[remove-memory] $m" -ForegroundColor Green }
function Write-Warn { param([string]$m) Write-Host "[remove-memory] $m" -ForegroundColor Yellow }

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { Write-Error "Not inside a git repo."; exit 1 }

# Collect plan roots
$searchRoots = @()
foreach ($base in @(".github/plans", "plans")) {
    $p = Join-Path $repoRoot $base
    if (Test-Path $p) { $searchRoots += $p }
}

if ($searchRoots.Count -eq 0) {
    Write-Warn "No plans directory found. Nothing to clean."
    exit 0
}

$deleted = 0
$kept    = 0

foreach ($root in $searchRoots) {
    $overviews = Get-ChildItem $root -Filter "00-overview.md" -Recurse -ErrorAction SilentlyContinue
    foreach ($f in $overviews) {
        $content  = Get-Content $f.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not $content) { continue }

        $planDir = $f.DirectoryName
        $slug    = Split-Path $planDir -Leaf

        $isDraft       = $content -match '\|\s*Status\s*\|\s*draft\s*\|'
        $isImplemented = $content -match '\|\s*Status\s*\|\s*implemented\s*\|'
        $isApproved    = $content -match '\|\s*Status\s*\|\s*approved\s*\|'

        if ($isDraft -or $isImplemented) {
            $status = if ($isDraft) { "draft" } else { "implemented" }

            $doDelete = $Force
            if (-not $doDelete -and -not $WhatIfPreference) {
                $ans = Read-Host "  Delete '$slug' (Status=$status)? [y/N]"
                $doDelete = $ans -match '^[Yy]'
            } elseif ($WhatIfPreference) {
                $doDelete = $true  # ShouldProcess handles the WhatIf print
            }

            if ($doDelete) {
                if ($PSCmdlet.ShouldProcess($planDir, "Remove plan folder ($status)")) {
                    Remove-Item $planDir -Recurse -Force -ErrorAction SilentlyContinue
                    Write-Host "  Deleted : $slug ($status)" -ForegroundColor DarkGray
                    $deleted++
                }
            } else {
                Write-Host "  Skipped : $slug" -ForegroundColor Yellow
                $kept++
            }

        } elseif ($isApproved) {
            Write-Host "  Kept    : $slug (approved - active plan)" -ForegroundColor Cyan
            $kept++
        } else {
            Write-Host "  Kept    : $slug (status unknown - not touching)" -ForegroundColor Yellow
            $kept++
        }
    }
}

Write-Host ""
Write-OK "Done: $deleted deleted, $kept kept."
