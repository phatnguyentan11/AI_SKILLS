# Export GitHub org audit-log entries for Copilot Cloud Agent runs and forward to a SIEM HEC endpoint.
# - Requires GITHUB_TOKEN with audit_log read scope.
# - Requires SIEM_HEC_URL + SIEM_HEC_TOKEN env vars.
# - Read-only against GitHub; writes only to SIEM.
[CmdletBinding()]
param(
  [string]$Org = $env:GITHUB_ORG,
  [datetime]$Since = (Get-Date).AddDays(-1),
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if (-not $Org)                 { Write-Error "GITHUB_ORG not set"; exit 2 }
if (-not $env:GITHUB_TOKEN)    { Write-Error "GITHUB_TOKEN not set"; exit 2 }

$siemUrl   = $env:SIEM_HEC_URL
$siemToken = $env:SIEM_HEC_TOKEN
if (-not $DryRun) {
  if (-not $siemUrl)   { Write-Error "SIEM_HEC_URL not set"; exit 2 }
  if (-not $siemToken) { Write-Error "SIEM_HEC_TOKEN not set"; exit 2 }
}

$sinceStr = $Since.ToString("yyyy-MM-ddTHH:mm:ssZ")
$phrase   = "action:copilot OR actor:copilot OR action:workflows.completed_workflow_run"

$page = 1
$total = 0
do {
  $resp = gh api -X GET "/orgs/$Org/audit-log" -F per_page=100 -F page=$page -F phrase="$phrase created:>$sinceStr" 2>$null
  if ($LASTEXITCODE -ne 0) { Write-Error "gh api audit-log failed"; exit 2 }

  $entries = $resp | ConvertFrom-Json
  if (-not $entries -or $entries.Count -eq 0) { break }

  foreach ($e in $entries) {
    if ($DryRun) {
      $e | ConvertTo-Json -Compress | Write-Output
    } else {
      $payload = @{ event = $e; sourcetype = "github:copilot_cloud_agent" } | ConvertTo-Json -Compress -Depth 10
      $hdr = @{ Authorization = "Splunk $siemToken" }
      try {
        Invoke-RestMethod -Uri $siemUrl -Method Post -Headers $hdr -Body $payload -ContentType "application/json" -TimeoutSec 15 | Out-Null  # nocheck:BR-SKILL-001 EX-002
      } catch {
        Write-Warning "SIEM forward failed for entry $($e.'@timestamp'): $($_.Exception.Message)"
      }
    }
    $total++
  }
  $page++
} while ($entries.Count -eq 100)

Write-Host "[audit-export] processed $total entries since $sinceStr"
