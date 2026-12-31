#Requires -Version 5.1
<#
.SYNOPSIS
    Behavioral tests for plan-gate-check.ps1 and approve-plan.ps1.

.DESCRIPTION
    Verifies the plan gate correctly:
      T01 — Skips when no files are staged.
      T02 — Skips when only documentation files are staged.
      T03 — Skips when no plans directory exists (project not yet using this workflow).
      T04 — Allows when an approved plan exists and code files are staged.
      T05 — Warns (exit 0) in Warn mode when no approved plan exists.
      T06 — Blocks (exit 2) in Strict mode when no approved plan exists.
      T07 — Ignores plans with Status=draft.
      T08 — Ignores plans with Status=implemented (already done).
      T09 — approve-plan.ps1: updates Status from draft to approved.
      T10 — approve-plan.ps1: is idempotent (re-running does not error).
      T11 — approve-plan.ps1: refuses to re-approve an implemented plan.
      T12 — Blocks when the approved plan is not part of the change.
      T13 — Blocks when the plan was edited after approval.
      T14 — Blocks a plan marked approved without a stamp.
      T15 — approve-plan.ps1: stamps again after an edited plan is re-approved.
      T16 — Checks every file of the list.
      T17 — Blocks a plan folder copied under a new name.
      T18 — Blocks a plan with the same path outside the plans folder.
      T19 — Blocks a plan that was already approved in the base version.
      T20 — Sees staged code files with non-ASCII names.
      T21 — Hook configuration (.json) needs a plan.
      T22 — Blocks an old approved plan that was moved from .github/plans/.

.OUTPUTS
    Writes PASS/FAIL lines to stdout. Exits 0 if all pass, 1 if any fail.

.EXAMPLE
    pwsh .ai/scripts/tests/plan-gate.Tests.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "SilentlyContinue"

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { Write-Error "Not inside a git repo."; exit 1 }

$gateScript    = Join-Path $repoRoot ".ai/scripts/plan-gate-check.ps1"
$approveScript = Join-Path $repoRoot ".ai/scripts/approve-plan.ps1"

# Detect available PowerShell executable
$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { "pwsh" } else { "powershell" }

foreach ($s in @($gateScript, $approveScript)) {
    if (-not (Test-Path $s)) {
        Write-Host "[FAIL] Script not found: $s" -ForegroundColor Red
        exit 1
    }
}

$passed = 0
$failed = 0
$tempDirs = [System.Collections.Generic.List[string]]::new()

# ── helpers ──────────────────────────────────────────────────────────────────

function New-TempDir {
    $d = Join-Path ([System.IO.Path]::GetTempPath()) "plan-gate-test-$(New-Guid)"
    $null = New-Item $d -ItemType Directory -Force
    $tempDirs.Add($d)
    return $d
}

function New-TempPlan {
    param([string]$Status, [string]$BaseDir = $null)
    if (-not $BaseDir) { $BaseDir = New-TempDir }
    $slug = "20260101-000000-test"
    $planDir = Join-Path $BaseDir $slug
    $null = New-Item $planDir -ItemType Directory -Force
    $overview = @"
# Test plan

| Field    | Value    |
| -------- | -------- |
| Run ID   | $slug |
| Status   | $Status |

## Goal

Test plan for unit tests.
"@
    Set-Content -Path (Join-Path $planDir "00-overview.md") -Value $overview -Encoding UTF8
    return @{ Dir = $BaseDir; PlanDir = $planDir; Slug = $slug }
}

# Invoke plan-gate-check.ps1 as an external powershell.exe process.
# Using external process ensures exit N is captured in $LASTEXITCODE.
function Invoke-Gate {
    param(
        [string[]]$StagedFile = @(),
        [string]$Mode = "Warn",
        [string]$PlansRoot = ""
    )
    $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $gateScript, "-Mode", $Mode)
    if ($StagedFile.Count -gt 0) { $argList += @("-StagedFiles", ($StagedFile -join ",")) }
    if ($PlansRoot)  { $argList += @("-PlansRoot",   $PlansRoot)  }
    $null = & $ps @argList 2>&1
    return $LASTEXITCODE
}

# Invoke approve-plan.ps1 as an external powershell.exe process from a temp git repo root.
function Invoke-Approve {
    param([string]$RepoRoot, [string]$PlanSlug)
    $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $approveScript, "-PlanSlug", $PlanSlug)
    Push-Location $RepoRoot
    try {
        $null = & $ps @argList 2>&1
        return $LASTEXITCODE
    } finally {
        Pop-Location
    }
}

# Creates a git repo with one plan stamped by approve-plan.ps1.
function New-ApprovedRepo {
    $repo = New-TempDir
    $null = git -C $repo init --quiet 2>$null
    $null = git -C $repo config user.email "test@test.com" 2>$null
    $null = git -C $repo config user.name "Test User" 2>$null
    $plan = New-TempPlan -Status "draft" -BaseDir (Join-Path $repo ".ai/plans")
    $null = Invoke-Approve -RepoRoot $repo -PlanSlug $plan.Slug
    return @{
        Repo = $repo; Dir = $plan.Dir; Slug = $plan.Slug
        Overview = (Join-Path $plan.PlanDir "00-overview.md")
        Changed = ".ai/plans/$($plan.Slug)/00-overview.md"
    }
}

function Assert-Exit {
    param([int]$Expected, [int]$Actual, [string]$Label)
    if ($Actual -eq $Expected) {
        Write-Host "[PASS] $Label (exit $Actual)" -ForegroundColor Green
        $script:passed++
    } else {
        Write-Host "[FAIL] $Label - expected exit $Expected but got exit $Actual" -ForegroundColor Red
        $script:failed++
    }
}

# ── tests ─────────────────────────────────────────────────────────────────────

# T01: No staged files → skip (exit 0)
Write-Host "`n-- T01: No staged files"
$exit = Invoke-Gate
Assert-Exit 0 $exit "T01: No staged files -> skip"

# T02: Docs-only staged files → skip (exit 0)
Write-Host "`n-- T02: Docs-only staged files"
$exit = Invoke-Gate -StagedFile "README.md" -Mode "Strict"
Assert-Exit 0 $exit "T02: Docs-only staged files -> skip even in Strict mode"

# T03: No plans directory → skip (exit 0)
Write-Host "`n-- T03: No plans directory"
$nonExistentPath = Join-Path ([System.IO.Path]::GetTempPath()) "no-such-plans-$(New-Guid)"
$exit = Invoke-Gate -StagedFile "src/foo.cs" -Mode "Strict" -PlansRoot $nonExistentPath
Assert-Exit 0 $exit "T03: Non-existent plans dir -> skip"

# T04: Approved plan exists + code staged → allow (exit 0)
Write-Host "`n-- T04: Approved plan exists"
$approved = New-ApprovedRepo
$exit = Invoke-Gate -StagedFile @("src/foo.cs", $approved.Changed) -Mode "Strict" -PlansRoot $approved.Dir
Assert-Exit 0 $exit "T04: Approved plan -> allow"

# T05: No approved plan, Warn mode → warn but allow (exit 0)
Write-Host "`n-- T05: No approved plan, Warn mode"
$plan = New-TempPlan -Status "draft"
$exit = Invoke-Gate -StagedFile "src/foo.cs" -Mode "Warn" -PlansRoot $plan.Dir
Assert-Exit 0 $exit "T05: Draft plan, Warn mode -> exit 0"

# T06: No approved plan, Strict mode → block (exit 2)
Write-Host "`n-- T06: No approved plan, Strict mode"
$plan = New-TempPlan -Status "draft"
$exit = Invoke-Gate -StagedFile "src/foo.cs" -Mode "Strict" -PlansRoot $plan.Dir
Assert-Exit 2 $exit "T06: Draft plan, Strict mode -> exit 2"

# T07: Draft plan → does not satisfy gate (exit 2 in Strict)
Write-Host "`n-- T07: Draft plan only"
$plan = New-TempPlan -Status "draft"
$exit = Invoke-Gate -StagedFile "app.py" -Mode "Strict" -PlansRoot $plan.Dir
Assert-Exit 2 $exit "T07: Draft plan does not satisfy gate"

# T08: Implemented plan → does not satisfy gate (exit 2 in Strict)
Write-Host "`n-- T08: Implemented plan only"
$plan = New-TempPlan -Status "implemented"
$exit = Invoke-Gate -StagedFile "service.go" -Mode "Strict" -PlansRoot $plan.Dir
Assert-Exit 2 $exit "T08: Implemented plan does not satisfy gate"

# T09: approve-plan.ps1 updates Status from draft to approved
Write-Host "`n-- T09: approve-plan.ps1 updates draft -> approved"
# Need a fake git repo root with .ai/plans/<slug> structure
$fakeRepo = New-TempDir
$null = New-Item (Join-Path $fakeRepo ".ai/plans") -ItemType Directory -Force
$null = git -C $fakeRepo init --quiet 2>$null
$null = git -C $fakeRepo config user.email "test@test.com" 2>$null
$null = git -C $fakeRepo config user.name "Test User" 2>$null
$plan = New-TempPlan -Status "draft" -BaseDir (Join-Path $fakeRepo ".ai/plans")
$slug = $plan.Slug
$exitCode = Invoke-Approve -RepoRoot $fakeRepo -PlanSlug $slug
$overviewContent = Get-Content (Join-Path $plan.PlanDir "00-overview.md") -Raw
$hasApproved = $overviewContent -match '\|\s*Status\s*\|\s*approved\s*\|'
if ($exitCode -eq 0 -and $hasApproved) {
    Write-Host "[PASS] T09: approve-plan updates status to approved" -ForegroundColor Green
    $passed++
} else {
    Write-Host "[FAIL] T09: approve-plan failed (exit=$exitCode, hasApproved=$hasApproved)" -ForegroundColor Red
    $failed++
}

# T10: approve-plan.ps1 is idempotent (re-running on approved plan → exit 0)
Write-Host "`n-- T10: approve-plan.ps1 idempotent"
$exitCode2 = Invoke-Approve -RepoRoot $fakeRepo -PlanSlug $slug
Assert-Exit 0 $exitCode2 "T10: Re-running approve-plan on already-approved plan"

# T11: approve-plan.ps1 refuses implemented plan (exit 1)
Write-Host "`n-- T11: approve-plan.ps1 refuses implemented plan"
$fakeRepo2 = New-TempDir
$null = New-Item (Join-Path $fakeRepo2 ".ai/plans") -ItemType Directory -Force
$null = git -C $fakeRepo2 init --quiet 2>$null
$null = git -C $fakeRepo2 config user.email "test@test.com" 2>$null
$null = git -C $fakeRepo2 config user.name "Test User" 2>$null
$plan2 = New-TempPlan -Status "implemented" -BaseDir (Join-Path $fakeRepo2 ".ai/plans")
$exitCode3 = Invoke-Approve -RepoRoot $fakeRepo2 -PlanSlug $plan2.Slug
Assert-Exit 1 $exitCode3 "T11: approve-plan refuses already-implemented plan"

# T12: approved plan exists but is not part of the change
Write-Host "`n-- T12: Approved plan outside the change"
$exit = Invoke-Gate -StagedFile "src/foo.cs" -Mode "Strict" -PlansRoot $approved.Dir
Assert-Exit 2 $exit "T12: Plan from another change does not satisfy gate"

# T13: plan edited after approval
Write-Host "`n-- T13: Plan edited after approval"
$edited = New-ApprovedRepo
Add-Content -Path $edited.Overview -Value "`n## Plan Update 1`n`nWider scope." -Encoding UTF8
$exit = Invoke-Gate -StagedFile @("src/foo.cs", $edited.Changed) -Mode "Strict" -PlansRoot $edited.Dir
Assert-Exit 2 $exit "T13: Edited plan does not satisfy gate"

# T14: status changed by hand, no stamp
Write-Host "`n-- T14: Approved status without a stamp"
$plan = New-TempPlan -Status "approved"
$exit = Invoke-Gate -StagedFile @("src/foo.cs", ".ai/plans/$($plan.Slug)/00-overview.md") -Mode "Strict" -PlansRoot $plan.Dir
Assert-Exit 2 $exit "T14: Unstamped plan does not satisfy gate"

# T15: re-approval of the edited plan
Write-Host "`n-- T15: Edited plan approved again"
$null = Invoke-Approve -RepoRoot $edited.Repo -PlanSlug $edited.Slug
$exit = Invoke-Gate -StagedFile @("src/foo.cs", $edited.Changed) -Mode "Strict" -PlansRoot $edited.Dir
Assert-Exit 0 $exit "T15: Re-stamped plan satisfies gate"

# T16: the code file is not the first entry of the list
Write-Host "`n-- T16: Several changed files"
$exit = Invoke-Gate -StagedFile @("README.md", "src/foo.cs") -Mode "Strict" -PlansRoot $approved.Dir
Assert-Exit 2 $exit "T16: Every file of the list is checked"

# T17: an old approved plan copied to a new slug
Write-Host "`n-- T17: Copied plan"
$old = New-ApprovedRepo
$copy = Join-Path $old.Dir "20260202-000000-copy"
Copy-Item (Split-Path $old.Overview) $copy -Recurse
$exit = Invoke-Gate -StagedFile @("src/foo.cs", ".ai/plans/20260202-000000-copy/00-overview.md") -Mode "Strict" -PlansRoot $old.Dir
Assert-Exit 2 $exit "T17: Copied plan does not satisfy gate"

# T18: look-alike path
Write-Host "`n-- T18: Look-alike path"
$exit = Invoke-Gate -StagedFile @("src/foo.cs", "docs/plans/$($old.Slug)/00-overview.md") -Mode "Strict" -PlansRoot $old.Dir
Assert-Exit 2 $exit "T18: Path outside the plans folder does not satisfy gate"

# T19 + T20 run the gate inside a repo with a committed plan
Write-Host "`n-- T19: Approval from an earlier change"
$null = git -C $old.Repo add . 2>$null
$null = git -C $old.Repo commit -q -m "base" 2>$null
Add-Content -Path $old.Overview -Value "" -Encoding UTF8
$exit = Invoke-Gate -StagedFile @("src/foo.cs", $old.Changed) -Mode "Strict" -PlansRoot $old.Dir
Assert-Exit 2 $exit "T19: Approval of an earlier change does not satisfy gate"

Write-Host "`n-- T20: Non-ASCII file name"
$null = git -C $old.Repo checkout -q -- . 2>$null
$null = New-Item (Join-Path $old.Repo ("src" + [char]0x0110 + ".cs")) -ItemType File -Force
$null = git -C $old.Repo add ("src" + [char]0x0110 + ".cs") 2>$null
Push-Location $old.Repo
$exit = Invoke-Gate -Mode "Strict"
Pop-Location
Assert-Exit 2 $exit "T20: Non-ASCII code file needs a plan"

Write-Host "`n-- T21: Hook configuration"
$exit = Invoke-Gate -StagedFile ".claude/settings.json" -Mode "Strict" -PlansRoot $old.Dir
Assert-Exit 2 $exit "T21: Hook configuration needs a plan"

# T22: the plans folder moved, the approval did not become new
Write-Host "`n-- T22: Moved plan"
$moved = New-ApprovedRepo
$null = New-Item (Join-Path $moved.Repo ".github") -ItemType Directory -Force
Move-Item (Join-Path $moved.Repo ".ai/plans") (Join-Path $moved.Repo ".github/plans")
$null = git -C $moved.Repo add . 2>$null
$null = git -C $moved.Repo commit -q -m "base" 2>$null
$null = New-Item (Join-Path $moved.Repo ".ai") -ItemType Directory -Force
Move-Item (Join-Path $moved.Repo ".github/plans") (Join-Path $moved.Repo ".ai/plans")
$exit = Invoke-Gate -StagedFile @("src/foo.cs", $moved.Changed) -Mode "Strict" -PlansRoot $moved.Dir
Assert-Exit 2 $exit "T22: Moved plan does not satisfy gate"

# ── cleanup ───────────────────────────────────────────────────────────────────

foreach ($d in $tempDirs) {
    Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue
}

# ── summary ───────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "─────────────────────────────────────" -ForegroundColor Cyan
Write-Host " Results: $passed passed, $failed failed" -ForegroundColor $(if ($failed -gt 0) { "Red" } else { "Green" })
Write-Host "─────────────────────────────────────" -ForegroundColor Cyan

if ($failed -gt 0) { exit 1 } else { exit 0 }
