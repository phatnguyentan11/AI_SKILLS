#Requires -Version 5.1
<#
.SYNOPSIS
    Install the ai-governance package — globally or into a specific project.

.DESCRIPTION
    Entry point for all install operations. Delegates to sub-scripts in
    .github/scripts/ based on the selected Scope.

    GLOBAL SCOPE (default):
      - Copies Copilot agents, prompts, instructions, skills to VS Code User folder.
        Active for every workspace on this machine without needing .github/ in each repo.
      - Installs a global git pre-commit hook (format + plan-gate) that runs on
        every repo. Plan-gate auto-skips repos with no .github/plans/ folder.
      - Sets git config --global core.hooksPath.

    LOCAL SCOPE:
      - Scaffolds .github/ + root governance files into a target project.
      - Installs per-repo git hooks (core.hooksPath in that repo only).
      - Full plan-gate enforcement active in that project.

    REMOVE MEMORY:
      - Deletes plan folders with Status=draft or Status=implemented.
      - Keeps Status=approved (active plans that block commits).
      - Use before/after install to clean up old plan history.

    UNINSTALL:
      - Reverses the install using the saved manifest.
      - Removes VS Code User files, ~/.ai-governance/, and global git config.

.PARAMETER Scope
    Global (default) or Local.

.PARAMETER TargetPath
    For -Scope Local: path to the target project. Defaults to current directory.

.PARAMETER RemoveMemory
    Clean up old plan folders (draft/implemented) before or after install.

.PARAMETER Uninstall
    Reverse a previous install.

.PARAMETER Force
    Overwrite existing files without prompting.

.EXAMPLE
    # Fresh global install (new machine setup)
    .\install.ps1

    # Global install with confirmation bypass
    .\install.ps1 -Force

    # Scaffold governance into a project
    .\install.ps1 -Scope Local -TargetPath D:\Projects\my-app

    # Reset: uninstall old version then reinstall fresh
    .\install.ps1 -Uninstall ; .\install.ps1 -Force

    # Upgrade: overwrite files + clean old plan history
    .\install.ps1 -Force -RemoveMemory

    # Clean up old plans only (no install)
    .\install.ps1 -RemoveMemory

    # Dry run — see what would change
    .\install.ps1 -WhatIf

    # Uninstall global
    .\install.ps1 -Uninstall
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet("Global", "Local")]
    [string]$Scope = "Global",

    [string]$TargetPath = "",

    [switch]$RemoveMemory,
    [switch]$Uninstall,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$scriptsDir = Join-Path $PSScriptRoot ".github\scripts"

if (-not (Test-Path $scriptsDir)) {
    Write-Error "Scripts directory not found: $scriptsDir`nRun install.ps1 from the repository root."
    exit 1
}

# ── Helper to call a sub-script as an external process (captures exit codes) ──
function Invoke-SubScript {
    param([string]$Script, [string[]]$ExtraArgs = @())
    $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $Script) + $ExtraArgs
    if ($Force)            { $argList += "-Force" }
    if ($Uninstall)        { $argList += "-Uninstall" }
    if ($WhatIfPreference) { $argList += "-WhatIf" }
    & powershell @argList
    return $LASTEXITCODE
}

# ── Remove memory (before install, to clean up old state) ─────────────────────
if ($RemoveMemory -and -not $Uninstall) {
    Write-Host "`n[install] Step: remove-memory" -ForegroundColor Cyan
    $script = Join-Path $scriptsDir "remove-memory.ps1"
    if (Test-Path $script) {
        $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $script)
        if ($Force)            { $argList += "-Force" }
        if ($WhatIfPreference) { $argList += "-WhatIf" }
        & powershell @argList
    } else {
        Write-Warning "remove-memory.ps1 not found - skipping."
    }
    Write-Host ""
}

# ── Main install / uninstall ───────────────────────────────────────────────────
Write-Host "[install] Scope: $Scope$(if ($Uninstall) { ' (uninstall)' })" -ForegroundColor Cyan

if ($Scope -eq "Global") {
    $script = Join-Path $scriptsDir "install-global.ps1"
    $exitCode = Invoke-SubScript -Script $script
} else {
    $script = Join-Path $scriptsDir "install-local.ps1"
    $extra  = if ($TargetPath) { @("-TargetPath", $TargetPath) } else { @() }
    $exitCode = Invoke-SubScript -Script $script -ExtraArgs $extra
}

if ($exitCode -ne 0) { exit $exitCode }

# ── Remove memory (after uninstall, to clean up plan history) ─────────────────
if ($RemoveMemory -and $Uninstall) {
    Write-Host "`n[install] Step: remove-memory (post-uninstall)" -ForegroundColor Cyan
    $script = Join-Path $scriptsDir "remove-memory.ps1"
    if (Test-Path $script) {
        $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $script)
        if ($Force)            { $argList += "-Force" }
        if ($WhatIfPreference) { $argList += "-WhatIf" }
        & powershell @argList
    }
}

Write-Host ""
if (-not $Uninstall -and -not $WhatIfPreference) {
    Write-Host "── Next steps ──────────────────────────────────────────────────" -ForegroundColor DarkGray
    if ($Scope -eq "Global") {
        Write-Host "  1. Restart VS Code to pick up new agents and prompts." -ForegroundColor White
        Write-Host "  2. Global pre-commit hook is live - format + plan-gate on every repo." -ForegroundColor White
        Write-Host "  3. For a project needing full enforcement: .\install.ps1 -Scope Local -TargetPath [path]" -ForegroundColor White
    } else {
        Write-Host "  1. Review the scaffolded .github/ folder in your project." -ForegroundColor White
        Write-Host "  2. Run: approve-plan.ps1 -PlanSlug [slug] before committing code." -ForegroundColor White
        Write-Host "  3. Commit .github/ and push." -ForegroundColor White
    }
}
