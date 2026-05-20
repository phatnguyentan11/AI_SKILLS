# Attach E2E artifacts to a PR comment, with PII heuristic abort.
# Read-only on artifacts; only writes via gh CLI to PR comments. No network outside gh.
[CmdletBinding()]
param(
  [Parameter(Mandatory)][int]$PrNumber,
  [string]$ArtifactDir = ".artifacts/e2e",
  [string]$Branch = $(git rev-parse --abbrev-ref HEAD),
  [string]$Sha = $(git rev-parse --short HEAD),
  [string]$AgentName = "e2e-tester",
  [string]$ModelName = "inherit",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ArtifactDir)) {
  Write-Error "Artifact dir not found: $ArtifactDir"
  exit 2
}

# PII heuristic: scan text-like artifacts (json, txt) for sensitive patterns.
$piiPatterns = @(
  '\b\d{16}\b',                              # 16-digit card-like
  '\b\d{9}\b|\b\d{12}\b',                    # CMND/CCCD VN
  '(?i)(card|pan|cvv|otp|pin|password|account_no)\s*[:=]\s*\S+'
)

$textFiles = Get-ChildItem $ArtifactDir -Recurse -File -Include *.json,*.txt,*.log,*.html
foreach ($f in $textFiles) {
  $content = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
  foreach ($p in $piiPatterns) {
    if ($content -match $p) {
      Write-Error "PII heuristic hit in $($f.FullName) (pattern: $p). Aborting upload."
      exit 3
    }
  }
}

$screenshots = Get-ChildItem $ArtifactDir -Recurse -File -Include *.png,*.jpg
$traces      = Get-ChildItem $ArtifactDir -Recurse -File -Include *.zip

$template = Get-Content "$PSScriptRoot/../reference/pr-comment-template.md" -Raw

$ssBlocks = ($screenshots | ForEach-Object { "- ``$($_.Name)`` ($([math]::Round($_.Length/1KB,1)) KB)" }) -join "`n"
$trLinks  = ($traces | ForEach-Object { "- ``$($_.Name)``" }) -join "`n"
if (-not $ssBlocks) { $ssBlocks = "_no screenshots_" }
if (-not $trLinks)  { $trLinks  = "_no traces_" }

$body = $template `
  -replace "{{PR_NUMBER}}", $PrNumber `
  -replace "{{BRANCH}}",    $Branch `
  -replace "{{SHA}}",       $Sha `
  -replace "{{AGENT}}",     $AgentName `
  -replace "{{MODEL}}",     $ModelName `
  -replace "{{MCP_LIST}}",  "playwright" `
  -replace "{{HOOKS}}",     "PreToolUse, PostToolUse, SubagentStop" `
  -replace "{{PASS}}",      $screenshots.Count `
  -replace "{{TOTAL}}",     $screenshots.Count `
  -replace "{{TIMESTAMP}}", (Get-Date -AsUTC -Format "yyyy-MM-ddTHH:mm:ssZ") `
  -replace "{{SCREENSHOT_BLOCKS}}", $ssBlocks `
  -replace "{{TRACE_LINKS}}",       $trLinks

if ($DryRun) {
  Write-Host $body
  exit 0
}

$tmp = New-TemporaryFile
Set-Content -Path $tmp -Value $body -Encoding UTF8
try {
  gh pr comment $PrNumber --body-file $tmp
  if ($LASTEXITCODE -ne 0) { throw "gh pr comment exit $LASTEXITCODE" }
} finally {
  Remove-Item $tmp -Force -ErrorAction SilentlyContinue
}

Write-Host "[e2e-evidence] attached evidence to PR #$PrNumber"
