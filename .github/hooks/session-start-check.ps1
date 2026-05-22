# SessionStart hook: fail-fast if approved MCP toolbelt is unreachable or env is misconfigured.
# Non-blocking by default; set $env:MCP_SESSION_STRICT=1 for blocking.
[CmdletBinding()]
param()

$ErrorActionPreference = "SilentlyContinue"
$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { exit 0 }
Set-Location $repoRoot

# --- Node.js / npx version check (required for MCP servers) ---
# Minimum supported version: Node.js 18 (LTS baseline for npx-based MCP servers).
$strict = ($env:MCP_SESSION_STRICT -match "^(1|true|yes)$")

try {
  $nodeVersion = & node --version 2>$null
  if ($nodeVersion -match 'v(\d+)') {
    $nodeMajor = [int]$Matches[1]
    if ($nodeMajor -lt 18) {
      $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "Node.js $nodeVersion is below minimum v18 required for MCP npx servers"; rule = "session-start-check" } | ConvertTo-Json -Compress
      [Console]::Error.WriteLine($report)
      if ($strict) { exit 2 }
    }
  } else {
    $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "node --version returned unexpected output: '$nodeVersion'"; rule = "session-start-check" } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    if ($strict) { exit 2 }
  }
} catch {
  $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "node not found on PATH; npx-based MCP servers may fail"; rule = "session-start-check" } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  if ($strict) { exit 2 }
}

# --- npx availability check ---
try {
  $npxVersion = & npx --version 2>$null
  if (-not $npxVersion) {
    $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "npx not found or returned empty version"; rule = "session-start-check" } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    if ($strict) { exit 2 }
  }
} catch {
  $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "npx not found on PATH"; rule = "session-start-check" } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  if ($strict) { exit 2 }
}

$verify = ".github/skills/mcp-integration-governance/scripts/verify-mcp.ps1"
if (-not (Test-Path $verify)) { exit 0 }

& pwsh -NoProfile -ExecutionPolicy Bypass -File $verify -Quiet | Out-Null
$code = $LASTEXITCODE

if ($code -ne 0) {
  $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = "MCP verify exit $code; run verify-mcp.ps1 for detail"; rule = "session-start-check" } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  if ($strict) { exit 2 }
}
exit 0
