#requires -Version 5.1
<#
.SYNOPSIS
  Post a sanitized embed to a Discord channel via incoming webhook.
.DESCRIPTION
  Reads webhook URL from env DISCORD_WEBHOOK_URL. Redacts secrets/PII patterns. Non-blocking on failure.
  Silent skip when env is unset (no console output) per implementer-pr step-8 contract.
  Covered by approved exception EX-003 in .github/copilot/blocked-rules.md (BR-SKILL-001).
.PARAMETER PrUrl
  GitHub PR URL when Status=success. When Status=failed|blocked it may be any opaque label such as 'local://.github/plans/<ts>-<slug>/00-overview.md'.
.PARAMETER Title
  PR title. Sanitized + truncated to 200 chars.
.PARAMETER RiskClass
  low | medium | high | regulated. Default: low.
.PARAMETER Summary
  Optional one-line plan summary. Sanitized + truncated to 280 chars.
.PARAMETER Status
  success | failed | blocked. Default: success. failed/blocked enables fail-notify mode (relaxes PrUrl validation, changes embed title + color).
.PARAMETER RequiredAction
  Optional one-line instruction for the user (e.g. 'Fix BR-CLOUD-001 in .github/copilot/blocked-rules.md then re-run Implementer PR agent'). Shown as a bold embed field on failed/blocked cards. Sanitized + truncated to 200 chars.
.PARAMETER DryRun
  Print payload, do not POST.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$PrUrl,
  [Parameter(Mandatory=$true)][string]$Title,
  [ValidateSet('low','medium','high','regulated')][string]$RiskClass = 'low',
  [string]$Summary = '',
  [ValidateSet('success','failed','blocked','pending')][string]$Status = 'success',
  [string]$RequiredAction = '',
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

function Write-Warn($msg) { Write-Host "[discord-notify][warn] $msg" -ForegroundColor Yellow }
function Write-Info($msg) { Write-Host "[discord-notify] $msg" }

# 1. Validate PR URL shape. Success path requires a GitHub PR URL; fail/blocked path accepts any non-empty opaque label.
if ($Status -eq 'success') {
  if ($PrUrl -notmatch '^https://github\.com/[^/]+/[^/]+/pull/\d+$') {
    Write-Warn "Invalid PrUrl shape for Status=success; refusing to send."
    return [pscustomobject]@{ status = 'warning'; http_status = 0; payload_sha256 = $null }
  }
} else {
  if ([string]::IsNullOrWhiteSpace($PrUrl) -or $PrUrl.Length -gt 512) {
    Write-Warn "Invalid PrUrl for Status=$Status (must be non-empty and <=512 chars); refusing to send."
    return [pscustomobject]@{ status = 'warning'; http_status = 0; payload_sha256 = $null }
  }
}

# 2. Resolve webhook from env (never accept as parameter). SILENT skip when unset.
$webhook = $env:DISCORD_WEBHOOK_URL
if ([string]::IsNullOrWhiteSpace($webhook)) {
  return [pscustomobject]@{ status = 'skipped'; http_status = 0; payload_sha256 = $null }
}

# 3. Validate webhook host (Discord only).
$allowedHostPatterns = @(
  '^https://discord\.com/api/webhooks/\d+/[A-Za-z0-9_\-]+$',
  '^https://discordapp\.com/api/webhooks/\d+/[A-Za-z0-9_\-]+$',
  '^https://ptb\.discord\.com/api/webhooks/\d+/[A-Za-z0-9_\-]+$',
  '^https://canary\.discord\.com/api/webhooks/\d+/[A-Za-z0-9_\-]+$'
)
$hostOk = $false
foreach ($pat in $allowedHostPatterns) { if ($webhook -match $pat) { $hostOk = $true; break } }
if (-not $hostOk) {
  Write-Warn "DISCORD_WEBHOOK_URL host not in allowlist (discord.com / discordapp.com / ptb / canary). Skipping."
  return [pscustomobject]@{ status = 'warning'; http_status = 0; payload_sha256 = $null }
}

# 4. Sanitize helpers
function Remove-Ansi([string]$s) {
  if ([string]::IsNullOrEmpty($s)) { return $s }
  return ($s -replace "`e\[[0-9;]*[A-Za-z]", '')
}

function Redact-Secrets([string]$s) {
  if ([string]::IsNullOrEmpty($s)) { return $s }
  $patterns = @(
    @{ rx = '(?i)\b(eyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,})\b'; sub = '<redacted-jwt>' },
    @{ rx = '(?i)\b(gh[pousr]_[A-Za-z0-9]{20,})\b'; sub = '<redacted-gh-token>' },
    @{ rx = '\b(AKIA[0-9A-Z]{16})\b'; sub = '<redacted-aws-key>' },
    @{ rx = '(?i)\b(xox[bapors]-[A-Za-z0-9-]{10,})\b'; sub = '<redacted-slack-token>' },
    @{ rx = '(?i)\bbearer\s+[A-Za-z0-9_\-\.=]{16,}\b'; sub = 'bearer <redacted>' },
    @{ rx = '\b\d{13,19}\b'; sub = '<redacted-pan-like>' },
    @{ rx = '(?<!\d)\d{3,4}(?!\d)\s*\b(cvv|cvc|pin|otp)\b'; sub = '<redacted-cv>' },
    @{ rx = '(?i)\b(card[_-]?number|pan|cvv|pin|otp|password|access[_-]?token|refresh[_-]?token)\s*[:=]\s*\S+'; sub = '<redacted-secret>' },
    @{ rx = '\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b'; sub = '<redacted-email>' }
  )
  foreach ($p in $patterns) { $s = [regex]::Replace($s, $p.rx, $p.sub) }
  return $s
}

function Limit-Length([string]$s, [int]$max) {
  if ([string]::IsNullOrEmpty($s)) { return $s }
  if ($s.Length -le $max) { return $s }
  return $s.Substring(0, $max - 1) + "\u2026"
}

$safeTitle          = Limit-Length (Redact-Secrets (Remove-Ansi $Title))          200
$safeSummary        = Limit-Length (Redact-Secrets (Remove-Ansi $Summary))        280
$safePrLabel        = Limit-Length (Redact-Secrets (Remove-Ansi $PrUrl))          512
$safeRequiredAction = Limit-Length (Redact-Secrets (Remove-Ansi $RequiredAction)) 200

$embedTitle = switch ($Status) {
  'success' { 'PR ready for review' }
  'failed'  { 'FAIL: implementer-pr loop aborted' }
  'blocked' { 'BLOCKED: action required' }
  'pending' { "\u23f3 Pending \u2014 confirm in VS Code" }
}

# Discord embed color (decimal RGB). Failure escalates to red regardless of risk class.
$embedColor = if ($Status -ne 'success') {
  if ($Status -eq 'blocked') { 10038562 }   # dark red
  elseif ($Status -eq 'pending') { 16776960 }  # yellow
  else { 15548997 }   # red-orange
} else {
  switch ($RiskClass) {
    'low'       { 5763719 }   # green
    'medium'    { 16776960 }  # yellow
    'high'      { 15548997 }  # red-orange
    'regulated' { 10038562 }  # dark red
    default     { 5793266 }   # blurple
  }
}

$isHttpUrl = $PrUrl -match '^https?://'

# 5. Build Discord embed payload
$embed = [ordered]@{
  title       = $embedTitle
  description = $safeTitle
  color       = $embedColor
  fields      = @(
    [ordered]@{ name = 'Status';    value = $Status;    inline = $true },
    [ordered]@{ name = 'Risk';      value = $RiskClass; inline = $true },
    [ordered]@{ name = 'Time (UTC)'; value = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss'); inline = $true },
    [ordered]@{ name = 'Reference'; value = $safePrLabel; inline = $false }
  )
  footer      = [ordered]@{ text = 'implementer-pr' }
  timestamp   = (Get-Date).ToUniversalTime().ToString('o')
}
if ($isHttpUrl) { $embed.url = $PrUrl }
if (-not [string]::IsNullOrWhiteSpace($safeSummary)) {
  $embed.fields += ,([ordered]@{ name = 'Summary'; value = $safeSummary; inline = $false })
}
if ($Status -ne 'success' -and $Status -ne 'pending' -and -not [string]::IsNullOrWhiteSpace($safeRequiredAction)) {
  $embed.fields += ,([ordered]@{ name = '**Action required**'; value = $safeRequiredAction; inline = $false })
}

$payload = [ordered]@{
  username = 'implementer-pr'
  embeds   = @($embed)
}

$json = $payload | ConvertTo-Json -Depth 12 -Compress

# Final size guard: 4 KB (Discord allows 6000 total embed chars; we cap tighter for parity).
if ([System.Text.Encoding]::UTF8.GetByteCount($json) -gt 4096) {
  Write-Warn "Payload exceeds 4 KB after sanitize; dropping summary field."
  $embed.fields = $embed.fields | Where-Object { $_.name -ne 'Summary' }
  $payload.embeds = @($embed)
  $json = $payload | ConvertTo-Json -Depth 12 -Compress
}

# 6. Compute payload hash for audit
$sha = [System.Security.Cryptography.SHA256]::Create()
$hashBytes = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($json))
$payloadSha = ($hashBytes | ForEach-Object { $_.ToString('x2') }) -join ''

if ($DryRun) {
  Write-Info "DRY RUN payload (sha256 $payloadSha):"
  Write-Output $json
  return [pscustomobject]@{ status = 'skipped'; http_status = 0; payload_sha256 = $payloadSha }
}

# 7. POST. Non-2xx (incl. 429 rate-limit) is a warning, not a throw.
try {
  $resp = Invoke-RestMethod -Method Post -Uri $webhook -ContentType 'application/json; charset=utf-8' -Body $json -TimeoutSec 15 -ErrorAction Stop  # nocheck:BR-SKILL-001 EX-003
  $httpStatus = 204  # Discord returns 204 No Content on success by default
  if ($resp -is [System.Net.Http.HttpResponseMessage]) { $httpStatus = [int]$resp.StatusCode }
  Write-Info "Posted (sha256 $payloadSha)."
  return [pscustomobject]@{ status = 'posted'; http_status = $httpStatus; payload_sha256 = $payloadSha }
}
catch {
  $code = 0
  if ($_.Exception.Response -and $_.Exception.Response.StatusCode) { $code = [int]$_.Exception.Response.StatusCode }
  Write-Warn "POST failed: $($_.Exception.Message)"
  return [pscustomobject]@{ status = 'warning'; http_status = $code; payload_sha256 = $payloadSha }
}
