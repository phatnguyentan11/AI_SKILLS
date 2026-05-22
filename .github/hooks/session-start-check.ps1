# SessionStart hook: fail-fast if approved MCP toolbelt is unreachable or env is misconfigured.
# Non-blocking by default; set $env:MCP_SESSION_STRICT=1 for blocking.
[CmdletBinding()]
param()

$ErrorActionPreference = "SilentlyContinue"
$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { exit 0 }
Set-Location $repoRoot

$verify = ".github/skills/mcp-integration-governance/scripts/verify-mcp.ps1"
if (-not (Test-Path $verify)) { exit 0 }

& pwsh -NoProfile -ExecutionPolicy Bypass -File $verify -Quiet | Out-Null
$code = $LASTEXITCODE

$strict = ($env:MCP_SESSION_STRICT -match "^(1|true|yes)$")
if ($code -ne 0) {
  $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "MCP verify exit $code; run verify-mcp.ps1 for detail"; rule = "session-start-check" } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  if ($strict) { exit 2 }
}
exit 0
