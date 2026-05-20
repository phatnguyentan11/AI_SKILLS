# Verify approved MCP servers are reachable.
# Read-only. Does not write configs. Does not store credentials.
[CmdletBinding()]
param(
  [switch]$Quiet
)

$ErrorActionPreference = "Stop"
$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
  param([string]$Id, [string]$Name, [string]$Status, [string]$Detail)
  $results.Add([pscustomobject]@{ Id=$Id; Name=$Name; Status=$Status; Detail=$Detail }) | Out-Null
}

# Node
try {
  $node = (& node --version) 2>$null
  if ($LASTEXITCODE -eq 0) { Add-Result "PRE-NODE" "node" "OK" $node } else { Add-Result "PRE-NODE" "node" "FAIL" "not installed" }
} catch { Add-Result "PRE-NODE" "node" "FAIL" $_.Exception.Message }

# npx
try {
  $npx = (& npx --version) 2>$null
  if ($LASTEXITCODE -eq 0) { Add-Result "PRE-NPX" "npx" "OK" $npx } else { Add-Result "PRE-NPX" "npx" "FAIL" "not installed" }
} catch { Add-Result "PRE-NPX" "npx" "FAIL" $_.Exception.Message }

# MCP-002 playwright (check package available)
try {
  $pw = (& npx -y -p "@playwright/mcp@latest" -- node -e "console.log('ok')") 2>$null
  if ($LASTEXITCODE -eq 0) { Add-Result "MCP-002" "playwright" "OK" "package available" } else { Add-Result "MCP-002" "playwright" "FAIL" "npx exit $LASTEXITCODE" }
} catch { Add-Result "MCP-002" "playwright" "FAIL" $_.Exception.Message }

# MCP-003 filesystem-docs (folders exist)
$missing = @()
foreach ($p in @("./docs","./specs","./samples")) {
  if (-not (Test-Path $p)) { $missing += $p }
}
if ($missing.Count -eq 0) { Add-Result "MCP-003" "filesystem-docs" "OK" "docs/specs/samples present" }
else { Add-Result "MCP-003" "filesystem-docs" "WARN" "missing: $($missing -join ',')" }

# MCP-004 github token presence
if ($env:GITHUB_MCP_TOKEN -and $env:GITHUB_MCP_TOKEN.Length -gt 20) {
  Add-Result "MCP-004" "github" "OK" "GITHUB_MCP_TOKEN present"
} else {
  Add-Result "MCP-004" "github" "WARN" "GITHUB_MCP_TOKEN not set"
}

if (-not $Quiet) {
  $results | Format-Table -AutoSize
}

$fail = ($results | Where-Object Status -eq "FAIL").Count
if ($fail -gt 0) { exit 1 } else { exit 0 }
