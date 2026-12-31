#Requires -Version 5.1
<#
.SYNOPSIS
    CI gate: verifies that a code change carries its own approved plan.

.DESCRIPTION
    Can be run manually (Warn mode by default, Strict when env/config set).
    Also called by CI via governance-check.yml (StagedFiles injected from git diff).

    Exit codes:
      0 — allowed (or skipped)
      2 — blocked (Strict mode only)

    Skip conditions (exits 0 immediately):
      - No code/config files in the staged set (docs-only commit).
      - No .ai/plans/ or plans/ directory exists (project not yet using this workflow).

    Block condition:
      - Staged files include code/config AND none of the staged files is a 00-overview.md with
        Status = approved whose approval stamp matches its content.

    Enforcement rule: BR-GATE-001 (see .ai/governance/blocked-rules.md).

.PARAMETER Mode
    Warn (default): print warning but exit 0 (non-blocking).
    Strict: exit 2 to block the commit/push.
    Overridden by env var AI_GOVERNANCE_STRICT=1 or git config ai-governance.strict=true.

.PARAMETER StagedFiles
    Optional. Explicit list of staged file paths (relative), as an array or separated by commas
    (for calls through -File). When omitted, reads from
    `git diff --cached --name-only`. Pass this from CI where no staging area exists.

.PARAMETER BaseRef
    Optional. Git revision the change is compared with. An approval that already exists there
    belongs to an earlier change and does not count. Default: HEAD (staged files).

.PARAMETER PlansRoot
    Optional. Override the plans directory path. Used by tests to inject temp directories
    without affecting the real repo structure.

.EXAMPLE
    # Manual run (Warn mode, auto-detect staged files):
    pwsh .ai/scripts/plan-gate-check.ps1

    # From CI (Strict mode, inject PR changed files):
    pwsh .ai/scripts/plan-gate-check.ps1 -Mode Strict -StagedFiles ($changedFiles -join ",")

    # From tests (inject both staged files and plans directory):
    pwsh .ai/scripts/plan-gate-check.ps1 -Mode Strict -StagedFiles @("src/foo.cs") -PlansRoot "C:\tmp\test-plans"
#>

[CmdletBinding()]
param(
    [ValidateSet("Warn", "Strict")]
    [string]$Mode = "Warn",

    [string[]]$StagedFiles = $null,

    [string]$BaseRef = "HEAD",

    # For testing: override the plans directory search path
    [string]$PlansRoot = $null
)

$ErrorActionPreference = "SilentlyContinue"
. (Join-Path $PSScriptRoot "plan-stamp.ps1")

# Honour env var and git config overrides
if ($env:AI_GOVERNANCE_STRICT -match "^(1|true|yes)$") {
    $Mode = "Strict"
} else {
    $gc = git config --local --get "ai-governance.strict" 2>$null
    if ($gc -match "^(1|true|yes)$") { $Mode = "Strict" }
}

function Write-Gate {
    param([string]$Level, [string]$Msg)
    $prefix = "[plan-gate][$Level]"
    switch ($Level) {
        "INFO"  { Write-Host "$prefix $Msg" -ForegroundColor DarkGray }
        "OK"    { Write-Host "$prefix $Msg" -ForegroundColor Green }
        "WARN"  { Write-Warning "$prefix $Msg" }
        "BLOCK" { Write-Host "$prefix $Msg" -ForegroundColor Red }
    }
}

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { exit 0 }  # Not in a git repo — skip silently

# Resolve staged files
if ($null -eq $StagedFiles) {
    $StagedFiles = @(git -c core.quotepath=false diff --cached --name-only 2>$null)
}
$StagedFiles = @($StagedFiles | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim().Replace("\", "/") } | Where-Object { $_ })
if ($StagedFiles.Count -eq 0) { exit 0 }

# Code/config extensions that require a plan
$codeExts = @(
    '.cs', '.ts', '.js', '.tsx', '.jsx', '.py', '.go', '.rs', '.java',
    '.csproj', '.sln', '.props', '.targets', '.ps1', '.sh',
    '.yml', '.yaml', '.json', '.jsonc', '.config', '.xml', '.sql'
)

$hasCode = @($StagedFiles | Where-Object {
    $ext = [System.IO.Path]::GetExtension($_).ToLower()
    $codeExts -contains $ext
})

if ($hasCode.Count -eq 0) {
    Write-Gate "INFO" "No code/config files staged. Skipping plan check."
    exit 0
}

# Resolve plans directories
if ($PlansRoot) {
    $plansDirs = @($PlansRoot) | Where-Object { Test-Path $_ }
} else {
    $plansDirs = @(
        (Join-Path $repoRoot ".ai/plans"),
        (Join-Path $repoRoot "plans")
    ) | Where-Object { Test-Path $_ }
}

if ($plansDirs.Count -eq 0) {
    Write-Gate "INFO" "No plans directory found. Skipping plan check."
    exit 0
}

# Only a plan that is part of this change counts, and only while its stamp matches its text.
$approvedPlans = @()
$rejectedPlans = @()
foreach ($dir in $plansDirs) {
    foreach ($folder in Get-ChildItem $dir -Directory -ErrorAction SilentlyContinue) {
        $overview = Join-Path $folder.FullName "00-overview.md"
        $prefix = if ((Split-Path (Split-Path $dir) -Leaf) -eq ".ai") { ".ai/plans" } else { "plans" }
        $isInChange = $StagedFiles -ccontains "$prefix/$($folder.Name)/00-overview.md"
        if (-not $isInChange -or -not (Test-Path $overview)) { continue }
        $text = Get-PlanText $overview
        $status = Get-PlanStatus $text
        if ($status -ne "approved") { $rejectedPlans += "$($folder.Name): status is '$status'"; continue }
        if (-not (Test-PlanStamp $text $folder.Name)) { $rejectedPlans += "$($folder.Name): no stamp, or the plan changed after approval"; continue }
        # .github/plans was the plans folder before .ai/; a plan moved from there is not a new approval.
        $stampHash = Get-StampHash $text
        $isOldApproval = @(".ai/plans", "plans", ".github/plans") | Where-Object {
            $baseText = @(git -C $dir show "${BaseRef}:$_/$($folder.Name)/00-overview.md" 2>$null) -join "`n"
            $baseText -and (Get-StampHash $baseText) -ceq $stampHash
        }
        if ($isOldApproval) { $rejectedPlans += "$($folder.Name): approved for an earlier change"; continue }
        $approvedPlans += $overview
    }
}

if ($approvedPlans.Count -gt 0) {
    Write-Gate "OK" "Approved plan found: $($approvedPlans[0])"
    exit 0
}

# No approved plan — build helpful message
$planNotes = if ($rejectedPlans.Count -gt 0) { $rejectedPlans -join "`n    " } else { "none in this change" }
$msg = @"
Code files changed without an approved plan in the same change. (BR-GATE-001)

  Steps to fix:
    1. Ensure a plan exists under .ai/plans/<slug>/00-overview.md
       (the Planner agent creates this automatically when proposing a plan)
    2. Type APPROVED in the AI chat session
    3. Run: pwsh .ai/scripts/approve-plan.ps1 -PlanSlug <slug>
    4. Commit the stamped plan together with the code

  Plans checked:
    $planNotes

  Code files detected:
    $($hasCode -join "`n    ")
"@

if ($Mode -eq "Strict") {
    Write-Gate "BLOCK" $msg
    exit 2
} else {
    Write-Gate "WARN" $msg
    exit 0
}
