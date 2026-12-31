#Requires -Version 5.1
<#
.SYNOPSIS
    Stamps an existing plan folder as approved.

.DESCRIPTION
    Run this after typing APPROVED in the AI chat session.
    Updates the Status field in 00-overview.md from "draft" to "approved" and appends a
    tamper-evident approval stamp: reviewer name, timestamp, and SHA-256 hash of the plan
    content as reviewed. If the plan changed after approval, run it again to approve the new text.

    This artifact is what CI (governance-check.yml) verifies.
    Without it, code commits are blocked by plan-gate-check.ps1 (BR-GATE-001).

.PARAMETER PlanSlug
    The plan folder name under .github/plans/ or plans/.
    Example: "20260528-add-auth"

.EXAMPLE
    pwsh .github/scripts/approve-plan.ps1 -PlanSlug "20260528-add-auth"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$PlanSlug
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "plan-stamp.ps1")

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { Write-Error "Not inside a git repo."; exit 1 }

# Resolve plan folder — check .github/plans/ then plans/
$planDir = $null
foreach ($base in @(".github/plans", "plans")) {
    $candidate = Join-Path (Join-Path $repoRoot $base) $PlanSlug
    if (Test-Path $candidate) { $planDir = $candidate; break }
}

if (-not $planDir) {
    Write-Error ("Plan folder '$PlanSlug' not found.`n" +
                 "Checked:`n  $(Join-Path (Join-Path $repoRoot '.github/plans') $PlanSlug)`n" +
                 "  $(Join-Path (Join-Path $repoRoot 'plans') $PlanSlug)")
    exit 1
}

$overviewPath = Join-Path $planDir "00-overview.md"
if (-not (Test-Path $overviewPath)) {
    Write-Error "Missing 00-overview.md in $planDir. Is this a valid plan folder?"
    exit 1
}

$content = Get-PlanText $overviewPath
$status = Get-PlanStatus $content
$PlanSlug = Split-Path $planDir -Leaf

# Guard: already approved
if ($status -eq "approved" -and (Test-PlanStamp $content $PlanSlug)) {
    Write-Host "[approve-plan] '$PlanSlug' is already approved. Nothing to do." -ForegroundColor Yellow
    exit 0
}

# Guard: already implemented
if ($status -eq "implemented") {
    Write-Warning "[approve-plan] '$PlanSlug' is already implemented. Cannot re-approve a completed plan."
    exit 1
}

if (-not $status) {
    Write-Error "00-overview.md has no '| Status | draft |' row."
    exit 1
}

$planHash = Get-PlanHash $content $PlanSlug
$statusPattern = New-Object regex $PLAN_STATUS_PATTERN
$updated = $statusPattern.Replace((Remove-PlanStamp $content), "| Status       | approved                                |", 1)

# Resolve reviewer identity
$reviewer = (git config user.name 2>$null)
if (-not $reviewer) { $reviewer = $env:USERNAME }
if (-not $reviewer) { $reviewer = "unknown" }
$timestamp = [System.DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss') + ' UTC'

# Append tamper-evident stamp
$stamp = @"


## Approved

| Field       | Value                                                            |
| ----------- | ---------------------------------------------------------------- |
| Approved by | $reviewer |
| Timestamp   | $timestamp |
| Plan hash   | $planHash |
"@

$updated = $updated.TrimEnd() + $stamp + "`n"

[IO.File]::WriteAllText($overviewPath, ($updated -replace "`r`n", "`n"), (New-Object Text.UTF8Encoding($false)))

Write-Host "[approve-plan] Plan '$PlanSlug' approved and stamped." -ForegroundColor Green
Write-Host "  File : $overviewPath" -ForegroundColor DarkGray
Write-Host "  By   : $reviewer at $timestamp" -ForegroundColor DarkGray
Write-Host "  Hash : $planHash" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Next: commit the plan files together with your code changes." -ForegroundColor Cyan
