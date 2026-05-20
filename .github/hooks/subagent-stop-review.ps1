# SubagentStop hook: run line review and governance scan on the worktree diff.
# Exit 0 = pass, exit 2 = block subagent completion until issues are addressed.
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { exit 0 }
Set-Location $repoRoot

$diffFiles = git diff --name-only HEAD 2>$null
if (-not $diffFiles) { exit 0 }

# Re-use main governance scan in warn mode but capture exit
$gov = Join-Path $repoRoot ".github/scripts/pre-push-governance-check.ps1"
if (Test-Path $gov) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File $gov -Mode Warn | Out-Null
  $gExit = $LASTEXITCODE
} else {
  $gExit = 0
}

# Lint skills/agents/prompts touched in this diff
$lint = Join-Path $repoRoot ".github/scripts/lint-skills.ps1"
if (Test-Path $lint) {
  & powershell -NoProfile -ExecutionPolicy Bypass -File $lint -WarningOnly | Out-Null
}

if ($gExit -ne 0) {
  $report = @{ decision = "block"; reason = "governance scan reported issues; address before completion"; rule = "subagent-stop-review" } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  exit 2
}

exit 0
