#Requires -Version 5.1
<#
.SYNOPSIS
    Pre-commit and CI gate: verifies an approved plan exists before allowing code commits.

.DESCRIPTION
    Called by .github/hooks/pre-commit (Warn mode by default, Strict when env/config set).
    Also called by CI via governance-check.yml (StagedFiles injected from git diff).

    Exit codes:
      0 — allowed (or skipped)
      2 — blocked (Strict mode only)

    Skip conditions (exits 0 immediately):
      - No code/config files in the staged set (docs-only commit).
      - No .github/plans/ or plans/ directory exists (project not yet using this workflow).

    Block condition:
      - Staged files include code/config AND no plan with Status = approved exists.

    Enforcement rule: BR-GATE-001 (see .github/copilot/blocked-rules.md).

.PARAMETER Mode
    Warn (default): print warning but exit 0 (non-blocking).
    Strict: exit 2 to block the commit/push.
    Overridden by env var AI_GOVERNANCE_STRICT=1 or git config ai-governance.strict=true.

.PARAMETER StagedFiles
    Optional. Explicit list of staged file paths (relative). When omitted, reads from
    `git diff --cached --name-only`. Pass this from CI where no staging area exists.

.PARAMETER PlansRoot
    Optional. Override the plans directory path. Used by tests to inject temp directories
    without affecting the real repo structure.

.EXAMPLE
    # From pre-commit hook (Warn mode, auto-detect staged files):
    pwsh .github/scripts/plan-gate-check.ps1

    # From CI (Strict mode, inject PR changed files):
    pwsh .github/scripts/plan-gate-check.ps1 -Mode Strict -StagedFiles $changedFiles

    # From tests (inject both staged files and plans directory):
    pwsh .github/scripts/plan-gate-check.ps1 -Mode Strict -StagedFiles @("src/foo.cs") -PlansRoot "C:\tmp\test-plans"
#>

[CmdletBinding()]
param(
    [ValidateSet("Warn", "Strict")]
    [string]$Mode = "Warn",

    [string[]]$StagedFiles = $null,

    # For testing: override the plans directory search path
    [string]$PlansRoot = $null
)

$ErrorActionPreference = "SilentlyContinue"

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
    $StagedFiles = @(git diff --cached --name-only 2>$null)
}
if ($StagedFiles.Count -eq 0) { exit 0 }

# Code/config extensions that require a plan
$codeExts = @(
    '.cs', '.ts', '.js', '.tsx', '.jsx', '.py', '.go', '.rs', '.java',
    '.csproj', '.sln', '.props', '.targets', '.ps1', '.sh',
    '.yml', '.yaml', '.config', '.xml', '.sql'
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
        (Join-Path $repoRoot ".github/plans"),
        (Join-Path $repoRoot "plans")
    ) | Where-Object { Test-Path $_ }
}

if ($plansDirs.Count -eq 0) {
    Write-Gate "INFO" "No plans directory found. Skipping plan check."
    exit 0
}

# Search for any plan with Status = approved
$approvedPlans = @()
foreach ($dir in $plansDirs) {
    $overviews = Get-ChildItem $dir -Recurse -Filter "00-overview.md" -ErrorAction SilentlyContinue
    foreach ($f in $overviews) {
        $c = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
        if ($c -match '\|\s*Status\s*\|\s*approved\s*\|') {
            $approvedPlans += $f.FullName
        }
    }
}

if ($approvedPlans.Count -gt 0) {
    Write-Gate "OK" "Approved plan found: $($approvedPlans[0])"
    exit 0
}

# No approved plan — build helpful message
$msg = @"
Code files staged but no approved plan found. (BR-GATE-001)

  Steps to fix:
    1. Ensure a plan exists under .github/plans/<slug>/00-overview.md
       (the Planner agent creates this automatically when proposing a plan)
    2. Type APPROVED in the AI chat session
    3. Run: pwsh .github/scripts/approve-plan.ps1 -PlanSlug <slug>
    4. Retry the commit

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
