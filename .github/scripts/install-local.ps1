#Requires -Version 5.1
<#
.SYNOPSIS
    Scaffold .github/ governance files into a target project.

.DESCRIPTION
    Copies the full .github/ folder (excluding plans/ history and test fixtures)
    and root governance files (AGENTS.md, CLAUDE.md, .copilot-settings.json)
    into a target project directory.

    Automatically runs install-hooks.ps1 in the target repo to set core.hooksPath
    so the pre-commit hook (format + plan-gate) is active immediately.

    Uses merge-copy by default: skips files that already exist unless -Force is set.
    Saves a manifest to <target>/.github/.ai-governance-install.json for clean uninstall.

.PARAMETER TargetPath
    Path to the target project. Defaults to current directory.

.PARAMETER Force
    Overwrite existing files in the target without prompting.

.PARAMETER Uninstall
    Remove files that were installed using the saved manifest. Does not touch
    files that were not copied by this script.

.EXAMPLE
    # Install into a new project
    pwsh .github/scripts/install-local.ps1 -TargetPath D:\Projects\my-app

    # Install into current directory
    pwsh .github/scripts/install-local.ps1

    # Overwrite existing files
    pwsh .github/scripts/install-local.ps1 -TargetPath D:\Projects\my-app -Force

    # Dry run
    pwsh .github/scripts/install-local.ps1 -TargetPath D:\Projects\my-app -WhatIf

    # Uninstall
    pwsh .github/scripts/install-local.ps1 -TargetPath D:\Projects\my-app -Uninstall
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$TargetPath = "",
    [switch]$Force,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"

function Write-Step { param([string]$m) Write-Host "[install-local] $m" }
function Write-OK   { param([string]$m) Write-Host "[install-local] OK: $m" -ForegroundColor Green }
function Write-Warn { param([string]$m) Write-Host "[install-local] WARN: $m" -ForegroundColor Yellow }
function Write-Skip { param([string]$m) Write-Host "[install-local] Skip: $m" -ForegroundColor DarkGray }

if (-not $TargetPath) { $TargetPath = (Get-Location).Path }
$TargetPath = $TargetPath.TrimEnd('\', '/')

if (-not (Test-Path $TargetPath)) {
    Write-Error "Target path does not exist: $TargetPath"
    exit 1
}

# Source paths — script is at .github/scripts/
$githubDir    = Split-Path $PSScriptRoot -Parent          # .github/
$repoRoot     = Split-Path $githubDir -Parent             # repo root
$manifestPath = Join-Path $TargetPath ".github\.ai-governance-install.json"

# ── UNINSTALL ──────────────────────────────────────────────────────────────────

if ($Uninstall) {
    Write-Step "Uninstalling local setup from $TargetPath..."

    if (-not (Test-Path $manifestPath)) {
        Write-Warn "No local install manifest at $manifestPath. Nothing to uninstall."
        exit 0
    }

    $manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
    foreach ($rel in $manifest.copiedFiles) {
        $dest = Join-Path $TargetPath $rel
        if (Test-Path $dest) {
            if ($PSCmdlet.ShouldProcess($dest, "Remove")) {
                Remove-Item $dest -Force -ErrorAction SilentlyContinue
                Write-Skip "Removed: $rel"
            }
        }
    }

    if ($PSCmdlet.ShouldProcess($manifestPath, "Remove manifest")) {
        Remove-Item $manifestPath -Force -ErrorAction SilentlyContinue
    }

    # Revert core.hooksPath in target repo
    Push-Location $TargetPath
    try {
        $hooksPath = git config core.hooksPath 2>$null
        if ($hooksPath -like "*.github/hooks*" -or $hooksPath -like "*.github\hooks*") {
            if ($PSCmdlet.ShouldProcess("git config core.hooksPath in $TargetPath", "Unset")) {
                git config --unset core.hooksPath 2>$null
                Write-OK "Unset core.hooksPath in target repo"
            }
        }
    } finally { Pop-Location }

    Write-OK "Local uninstall complete."
    exit 0
}

# ── INSTALL ────────────────────────────────────────────────────────────────────
Write-Step "Target: $TargetPath"

# Init git repo if needed
if (-not (Test-Path (Join-Path $TargetPath ".git"))) {
    if ($PSCmdlet.ShouldProcess($TargetPath, "git init")) {
        Push-Location $TargetPath
        git init --quiet
        Pop-Location
        Write-OK "Initialized git repo in $TargetPath"
    }
}

$copiedFiles = [System.Collections.Generic.List[string]]::new()

function Copy-Merge {
    param([string]$Src, [string]$DestRel)
    $dest    = Join-Path $TargetPath $DestRel
    $destDir = Split-Path $dest -Parent
    if (-not (Test-Path $destDir)) {
        if ($PSCmdlet.ShouldProcess($destDir, "Create directory")) {
            $null = New-Item $destDir -ItemType Directory -Force
        }
    }
    if ((Test-Path $dest) -and -not $Force) {
        Write-Skip "$DestRel (exists - use -Force to overwrite)"
        return
    }
    if ($PSCmdlet.ShouldProcess($dest, "Copy")) {
        Copy-Item $Src $dest -Force
        Write-OK "  $DestRel"
        $script:copiedFiles.Add($DestRel)
    }
}

# Sub-paths to exclude from .github/ copy
$excludePatterns = @(
    ".github\plans\",
    ".github\scripts\tests\",
    ".github\.hook-hashes.sha256",
    ".github\setup-complete.md"
)

# Merge-copy .github/
Write-Step "Copying .github/..."
$allGithubFiles = Get-ChildItem $githubDir -Recurse -File -ErrorAction SilentlyContinue
foreach ($f in $allGithubFiles) {
    $rel = ".github\" + $f.FullName.Substring($githubDir.Length).TrimStart('\', '/')
    $skip = $false
    foreach ($pat in $excludePatterns) {
        if ($rel.StartsWith($pat) -or $rel -eq $pat.TrimEnd('\')) { $skip = $true; break }
    }
    if (-not $skip) { Copy-Merge -Src $f.FullName -DestRel $rel }
}

# Copy root governance files
Write-Step "Copying root governance files..."
foreach ($filename in @("AGENTS.md", "CLAUDE.md", ".copilot-settings.json")) {
    $src = Join-Path $repoRoot $filename
    if (Test-Path $src) { Copy-Merge -Src $src -DestRel $filename }
}

# Run install-hooks.ps1 in target
Write-Step "Installing git hooks in target repo..."
$hooksScript = Join-Path $PSScriptRoot "install-hooks.ps1"
if (Test-Path $hooksScript) {
    if ($PSCmdlet.ShouldProcess("$TargetPath (git hooks)", "Install")) {
        Push-Location $TargetPath
        try {
            & powershell -NoProfile -ExecutionPolicy Bypass -File $hooksScript
        } finally { Pop-Location }
    }
} else {
    Write-Warn "install-hooks.ps1 not found - skipping git hooks setup"
}

# Write local manifest
$manifest = [ordered]@{
    installedAt = [System.DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss') + ' UTC'
    sourceRepo  = $repoRoot
    targetPath  = $TargetPath
    copiedFiles = $copiedFiles.ToArray()
}
if ($PSCmdlet.ShouldProcess($manifestPath, "Write install manifest")) {
    $null = New-Item (Split-Path $manifestPath -Parent) -ItemType Directory -Force -ErrorAction SilentlyContinue
    $manifest | ConvertTo-Json -Depth 5 | Set-Content -Path $manifestPath -Encoding UTF8
    Write-OK "Manifest: $manifestPath"
}

Write-Host ""
Write-Host "[install-local] Done. $($copiedFiles.Count) files installed into $TargetPath" -ForegroundColor Green
Write-Host "  Next: review .github/, then git add && git commit." -ForegroundColor Cyan
Write-Host "  To enable plan-gate enforcement: run approve-plan.ps1 before each code commit." -ForegroundColor Cyan
