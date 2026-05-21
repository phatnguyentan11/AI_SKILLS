#requires -Version 5.1
<#
.SYNOPSIS
  Post a sanitized Adaptive Card to a Microsoft Teams channel via Power Automate Workflow webhook.
.DESCRIPTION
  Reads webhook URL from env TEAMS_WEBHOOK_URL. Redacts secrets/PII patterns. Non-blocking on failure.
  Covered by approved exception EX-003 in .github/copilot/blocked-rules.md (BR-SKILL-001).
.PARAMETER PrUrl
  GitHub PR URL when Status=success. When Status=failed|blocked it may be any opaque label such as 'local://.github/plans/<ts>-<slug>/00-overview.md'.
.PARAMETER Title
  PR title. Sanitized + truncated to 200 chars.
.PARAMETER RiskClass
  low | medium | high | regulated. Default: low. A 'regulated' failure is rendered with the same color as 'high'.
.PARAMETER Summary
  Optional one-line plan summary. Sanitized + truncated to 280 chars.
.PARAMETER Status
  success | failed | blocked. Default: success. failed/blocked enables fail-notify mode (relaxes PrUrl validation, changes card title + color).
.PARAMETER RequiredAction
  Optional one-line instruction for the user (e.g. 'Fix BR-CLOUD-001 in .github/copilot/blocked-rules.md then re-run Implementer PR agent'). Shown as a bold card element on failed/blocked cards. Sanitized + truncated to 200 chars.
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

function Write-Warn($msg) { Write-Host "[teams-notify][warn] $msg" -ForegroundColor Yellow }
function Write-Info($msg) { Write-Host "[teams-notify] $msg" }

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
$webhook = $env:TEAMS_WEBHOOK_URL
if ([string]::IsNullOrWhiteSpace($webhook)) {
  return [pscustomobject]@{ status = 'skipped'; http_status = 0; payload_sha256 = $null }
}

# 3. Validate webhook host (Power Automate Workflow). Reject classic deprecated O365 connector.
$allowedHostPatterns = @(
  '^https://prod-\d+\.[a-z0-9-]+\.logic\.azure\.com[:/]',         # Power Automate Workflow (Logic Apps)
  '^https://default[a-z0-9-]+\.[0-9a-f-]+\.environment\.api\.powerplatform\.com[:/]',
  '^https://[a-z0-9-]+\.powerautomate\.com[:/]'
)
$hostOk = $false
foreach ($pat in $allowedHostPatterns) { if ($webhook -match $pat) { $hostOk = $true; break } }
if (-not $hostOk) {
  Write-Warn "TEAMS_WEBHOOK_URL host not in allowlist (Power Automate Workflow only). Classic O365 connectors are deprecated. Skipping."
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

$cardHeadline = switch ($Status) {
  'success' { 'PR ready for review' }
  'failed'  { 'FAIL: implementer-pr loop aborted' }
  'blocked' { 'BLOCKED: action required' }
  'pending' { "\u23f3 Pending \u2014 confirm in VS Code" }
}

# Risk badge color is escalated for non-success outcomes.
$effectiveRisk = if ($Status -ne 'success' -and $Status -ne 'pending' -and $RiskClass -eq 'low') { 'high' } else { $RiskClass }
$badgeColor = switch ($effectiveRisk) {
  'low'       { 'good' }
  'medium'    { 'warning' }
  'high'      { 'attention' }
  'regulated' { 'attention' }
  default     { 'default' }
}

# Open-URL action is only added in success mode (Teams requires a valid URL).
$isHttpUrl = $PrUrl -match '^https?://'

# 5. Build Adaptive Card payload (schema 1.5)
$card = [ordered]@{
  type    = 'message'
  attachments = @(
    [ordered]@{
      contentType = 'application/vnd.microsoft.card.adaptive'
      content     = [ordered]@{
        '$schema' = 'http://adaptivecards.io/schemas/adaptive-card.json'
        type    = 'AdaptiveCard'
        version = '1.5'
        body    = @(
          [ordered]@{ type = 'TextBlock'; size = 'Medium'; weight = 'Bolder'; text = $cardHeadline; wrap = $true; color = $badgeColor },
          [ordered]@{ type = 'TextBlock'; text = $safeTitle; wrap = $true },
          [ordered]@{ type = 'FactSet'; facts = @(
              [ordered]@{ title = 'Status'; value = $Status },
              [ordered]@{ title = 'Risk'; value = $RiskClass },
              [ordered]@{ title = 'Reference'; value = $safePrLabel },
              [ordered]@{ title = 'Time (UTC)'; value = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss') }
            )
          }
        )
        actions = @(
          if ($isHttpUrl) { [ordered]@{ type = 'Action.OpenUrl'; title = 'Open'; url = $PrUrl } }
        )
        msteams = [ordered]@{ width = 'Full' }
      }
    }
  )
}
if (-not [string]::IsNullOrWhiteSpace($safeSummary)) {
  $card.attachments[0].content.body += ,([ordered]@{ type = 'TextBlock'; text = $safeSummary; wrap = $true; isSubtle = $true })
}
if ($Status -ne 'success' -and $Status -ne 'pending' -and -not [string]::IsNullOrWhiteSpace($safeRequiredAction)) {
  $card.attachments[0].content.body += ,([ordered]@{ type = 'TextBlock'; text = "**Action required:** $safeRequiredAction"; wrap = $true; color = 'attention'; weight = 'Bolder' })
}

$json = $card | ConvertTo-Json -Depth 12 -Compress

# Final size guard: 4 KB
if ([System.Text.Encoding]::UTF8.GetByteCount($json) -gt 4096) {
  Write-Warn "Payload exceeds 4 KB after sanitize; dropping summary."
  $card.attachments[0].content.body = $card.attachments[0].content.body | Where-Object { $_.text -ne $safeSummary }
  $json = $card | ConvertTo-Json -Depth 12 -Compress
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

# 7. POST. Non-2xx is a warning, not a throw.
try {
  $resp = Invoke-RestMethod -Method Post -Uri $webhook -ContentType 'application/json; charset=utf-8' -Body $json -TimeoutSec 15 -ErrorAction Stop  # nocheck:BR-SKILL-001 EX-003
  $httpStatus = 200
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
