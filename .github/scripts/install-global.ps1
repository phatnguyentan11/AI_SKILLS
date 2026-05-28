#Requires -Version 5.1
<#
.SYNOPSIS
    Install GitHub Copilot governance customizations globally on this machine.

.DESCRIPTION
    Performs two operations:

    1. VS Code Copilot customizations:
       Copies agents, prompts, instructions, and skills to the VS Code User folder
       (%APPDATA%\Code\User\). Copilot picks these up automatically for every
       workspace — no .github/ needed in each project.

    2. Global git pre-commit hook:
       Copies format-staged-files.ps1 and plan-gate-check.ps1 to
       ~/.ai-governance/scripts/ and writes a pre-commit hook that calls both.
       Sets git config --global core.hooksPath so ALL repos on this machine
       use the hook automatically.
       plan-gate-check.ps1 auto-skips repos that have no .github/plans/ folder —
       safe for repos not using governance.

    Saves an install manifest to ~/.ai-governance/install-manifest.json for
    clean uninstall later.

.PARAMETER Force
    Overwrite existing files without prompting. Creates .bak backup of each
    overwritten file.

.PARAMETER Uninstall
    Reverse a previous install using the saved manifest.
    Removes VS Code User files, removes ~/.ai-governance/, and unsets
    git config --global core.hooksPath.

.EXAMPLE
    # Fresh install
    pwsh .github/scripts/install-global.ps1

    # Overwrite/upgrade
    pwsh .github/scripts/install-global.ps1 -Force

    # Dry run
    pwsh .github/scripts/install-global.ps1 -WhatIf

    # Uninstall
    pwsh .github/scripts/install-global.ps1 -Uninstall
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Force,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"

function Write-Step { param([string]$m) Write-Host "[install-global] $m" }
function Write-OK   { param([string]$m) Write-Host "[install-global] OK: $m" -ForegroundColor Green }
function Write-Warn { param([string]$m) Write-Host "[install-global] WARN: $m" -ForegroundColor Yellow }
function Write-Skip { param([string]$m) Write-Host "[install-global] Skip: $m" -ForegroundColor DarkGray }

# Source paths (script lives at .github/scripts/)
$githubDir = Split-Path (Split-Path $PSScriptRoot -Parent) -Leaf | ForEach-Object { Split-Path $PSScriptRoot -Parent }
# Simpler: parent of $PSScriptRoot = .github/
$githubDir = Split-Path $PSScriptRoot -Parent

# ai-governance root in user home
$aiGovRoot    = Join-Path $env:USERPROFILE ".ai-governance"
$aiScriptsDir = Join-Path $aiGovRoot "scripts"
$aiHooksDir   = Join-Path $aiGovRoot "hooks"
$manifestPath = Join-Path $aiGovRoot "install-manifest.json"

# ── UNINSTALL ──────────────────────────────────────────────────────────────────

if ($Uninstall) {
    Write-Step "Uninstalling global setup..."

    if (-not (Test-Path $manifestPath)) {
        Write-Warn "No install manifest found at $manifestPath. Nothing to uninstall."
        exit 0
    }

    $manifest   = Get-Content $manifestPath -Raw | ConvertFrom-Json
    $vscodePath = $manifest.vscodePath

    # Remove VS Code User files that were copied
    foreach ($rel in $manifest.copiedFiles) {
        $dest = Join-Path $vscodePath $rel
        if (Test-Path $dest) {
            if ($PSCmdlet.ShouldProcess($dest, "Remove")) {
                Remove-Item $dest -Force -ErrorAction SilentlyContinue
                Write-Skip "Removed: $rel"
            }
        }
    }

    # Remove ~/.ai-governance/
    if (Test-Path $aiGovRoot) {
        if ($PSCmdlet.ShouldProcess($aiGovRoot, "Remove directory tree")) {
            Remove-Item $aiGovRoot -Recurse -Force -ErrorAction SilentlyContinue
            Write-OK "Removed $aiGovRoot"
        }
    }

    # Unset global core.hooksPath only if it points to our dir
    $currentHooks = git config --global core.hooksPath 2>$null
    if ($currentHooks -and $currentHooks -like "*.ai-governance*") {
        if ($PSCmdlet.ShouldProcess("git config --global core.hooksPath", "Unset")) {
            git config --global --unset core.hooksPath 2>$null
            Write-OK "Unset git config --global core.hooksPath"
        }
    } else {
        Write-Warn "core.hooksPath='$currentHooks' - not pointing to .ai-governance, leaving unchanged."
    }

    Write-OK "Uninstall complete."
    exit 0
}

# ── INSTALL ────────────────────────────────────────────────────────────────────

# Detect VS Code User path
$vscodeEditions = @(
    "$env:APPDATA\Code\User",
    "$env:APPDATA\Code - Insiders\User",
    "$env:APPDATA\Code - OSS\User"
)
$vscodePath = $vscodeEditions | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $vscodePath) {
    $vscodePath = "$env:APPDATA\Code\User"
    Write-Warn "VS Code User folder not found - will create: $vscodePath"
}
Write-Step "VS Code User path: $vscodePath"

# Helper: copy a single file, optionally backup existing, optionally skip
function Copy-FileWithBackup {
    param([string]$Src, [string]$Dest, [string]$RelForLog)
    $dir = Split-Path $Dest -Parent
    if (-not (Test-Path $dir)) {
        if ($PSCmdlet.ShouldProcess($dir, "Create directory")) {
            $null = New-Item $dir -ItemType Directory -Force
        }
    }
    if (Test-Path $Dest) {
        if (-not $Force) {
            Write-Skip "$RelForLog (exists - use -Force to overwrite)"
            return $null
        }
        if ($PSCmdlet.ShouldProcess("$Dest.bak", "Backup existing file")) {
            Copy-Item $Dest "$Dest.bak" -Force -ErrorAction SilentlyContinue
        }
    }
    if ($PSCmdlet.ShouldProcess($Dest, "Copy")) {
        Copy-Item $Src $Dest -Force
        Write-OK "  $RelForLog"
        return $RelForLog
    }
    return $null
}

$copiedFiles = [System.Collections.Generic.List[string]]::new()

# ── Copy agents, prompts, instructions ────────────────────────────────────────
$copyJobs = @(
    @{ SrcDir = Join-Path $githubDir "agents";       SubDir = "agents";       Filter = "*.agent.md" },
    @{ SrcDir = Join-Path $githubDir "prompts";      SubDir = "prompts";      Filter = "*.prompt.md" },
    @{ SrcDir = Join-Path $githubDir "instructions"; SubDir = "instructions"; Filter = "*.instructions.md" }
)
foreach ($job in $copyJobs) {
    if (-not (Test-Path $job.SrcDir)) { Write-Warn "$($job.SubDir) folder not found - skipping"; continue }
    Write-Step "Copying $($job.SubDir)..."
    foreach ($f in (Get-ChildItem $job.SrcDir -Filter $job.Filter -ErrorAction SilentlyContinue)) {
        $rel  = "$($job.SubDir)\$($f.Name)"
        $dest = Join-Path $vscodePath $rel
        $r = Copy-FileWithBackup -Src $f.FullName -Dest $dest -RelForLog $rel
        if ($r) { $copiedFiles.Add($r) }
    }
}

# ── Copy skills (recursive tree) ──────────────────────────────────────────────
$srcSkills  = Join-Path $githubDir "skills"
if (Test-Path $srcSkills) {
    Write-Step "Copying skills..."
    foreach ($f in (Get-ChildItem $srcSkills -Recurse -File -ErrorAction SilentlyContinue)) {
        $rel  = "skills\" + $f.FullName.Substring($srcSkills.Length).TrimStart('\', '/')
        $dest = Join-Path $vscodePath $rel
        $r = Copy-FileWithBackup -Src $f.FullName -Dest $dest -RelForLog $rel
        if ($r) { $copiedFiles.Add($r) }
    }
}

# ── Global git hooks ───────────────────────────────────────────────────────────
Write-Step "Setting up global git hooks (~\.ai-governance\)..."

foreach ($d in @($aiScriptsDir, $aiHooksDir)) {
    if (-not (Test-Path $d)) {
        if ($PSCmdlet.ShouldProcess($d, "Create directory")) {
            $null = New-Item $d -ItemType Directory -Force
        }
    }
}

# Copy the two hook scripts
foreach ($scriptName in @("format-staged-files.ps1", "plan-gate-check.ps1")) {
    $src  = Join-Path $PSScriptRoot $scriptName
    $dest = Join-Path $aiScriptsDir $scriptName
    if (Test-Path $src) {
        if ($PSCmdlet.ShouldProcess($dest, "Copy hook script")) {
            Copy-Item $src $dest -Force
            Write-OK "  Hook script: $scriptName"
        }
    } else {
        Write-Warn "$scriptName not found at $src - skipping"
    }
}

# Write pre-commit hook (sh script)
# Uses $HOME which Git Bash translates to Windows path via MSYS when calling powershell.exe
$preCommitPath = Join-Path $aiHooksDir "pre-commit"
$preCommitContent = @'
#!/usr/bin/env sh
# Global pre-commit hook — installed by ai-governance package.
# Format/lint: runs on all repos.
# Plan-gate (BR-GATE-001): auto-skips repos without .github/plans/.

GLOBAL_SCRIPTS="$HOME/.ai-governance/scripts"

# 1. Format staged files
FORMAT="$GLOBAL_SCRIPTS/format-staged-files.ps1"
if [ -f "$FORMAT" ]; then
  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$FORMAT"
  elif command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$FORMAT"
  fi
fi

# 2. Plan gate check (BR-GATE-001) — auto-skips if repo has no .github/plans/
GATE="$GLOBAL_SCRIPTS/plan-gate-check.ps1"
if [ -f "$GATE" ]; then
  if command -v pwsh >/dev/null 2>&1; then
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$GATE"
    GATE_EXIT=$?
  elif command -v powershell >/dev/null 2>&1; then
    powershell -NoProfile -ExecutionPolicy Bypass -File "$GATE"
    GATE_EXIT=$?
  else
    GATE_EXIT=0
  fi
  if [ "$GATE_EXIT" -eq 2 ]; then
    exit 1
  fi
fi

exit 0
'@

if ($PSCmdlet.ShouldProcess($preCommitPath, "Write pre-commit hook")) {
    Set-Content -Path $preCommitPath -Value $preCommitContent -Encoding UTF8 -NoNewline
    Write-OK "  pre-commit: $preCommitPath"
}

# Set git config --global core.hooksPath (use forward slashes — git prefers them)
$hooksPathForGit = $aiHooksDir.Replace('\', '/')
if ($PSCmdlet.ShouldProcess("git config --global core.hooksPath", "Set to $hooksPathForGit")) {
    git config --global core.hooksPath $hooksPathForGit 2>$null
    Write-OK "  git config --global core.hooksPath = $hooksPathForGit"
}

# ── Write manifest ─────────────────────────────────────────────────────────────
$manifest = [ordered]@{
    installedAt     = [System.DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss') + ' UTC'
    sourceRepo      = (Split-Path $PSScriptRoot -Parent | Split-Path -Parent)
    vscodePath      = $vscodePath
    globalHooksPath = $aiHooksDir
    copiedFiles     = $copiedFiles.ToArray()
}

if ($PSCmdlet.ShouldProcess($manifestPath, "Write install manifest")) {
    $manifest | ConvertTo-Json -Depth 5 | Set-Content -Path $manifestPath -Encoding UTF8
    Write-OK "Manifest: $manifestPath"
}

# ── Summary ────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "[install-global] Done. $($copiedFiles.Count) files installed." -ForegroundColor Green
Write-Host "  Copilot : $vscodePath" -ForegroundColor DarkGray
Write-Host "  Hooks   : $aiHooksDir" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Restart VS Code to pick up new agents and prompts." -ForegroundColor Cyan
Write-Host "Git pre-commit (format + plan-gate) is now active on all repos." -ForegroundColor Cyan
