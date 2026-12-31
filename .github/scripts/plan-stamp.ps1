# Plan approval stamp, shared by approve-plan.ps1 and plan-gate-check.ps1. Dot-source it.
# The hash covers the plan folder name and 00-overview.md without the stamp, with the status read as "draft",
# so it can be recomputed after approval and changes when the plan text or its folder changes.

$PLAN_STATUS_PATTERN = '(?m)^\|[ \t]*Status[ \t]*\|[ \t]*(?<status>\w+)[ \t]*\|[ \t]*$'
$PLAN_STAMP_PATTERN = '(?ms)^## Approved\n+\| Field.*?^\| Plan hash[ \t]*\|[ \t]*(?<hash>[0-9a-f]{64})[ \t]*\|[ \t]*(\n|\z)'

function Get-PlanText {
  param([string]$Path)
  return ([IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8) -replace "`r`n", "`n")
}

function Get-PlanStatus {
  param([string]$Text)
  return [regex]::Match($Text, $PLAN_STATUS_PATTERN).Groups["status"].Value
}

function Remove-PlanStamp {
  param([string]$Text)
  return [regex]::Replace($Text, $PLAN_STAMP_PATTERN, "").TrimEnd()
}

function Get-PlanHash {
  param([string]$Text, [string]$Slug)
  $status = New-Object regex $PLAN_STATUS_PATTERN
  $canonical = "$Slug`n" + $status.Replace((Remove-PlanStamp $Text), "| Status | draft |", 1)
  $sha = [Security.Cryptography.SHA256]::Create()
  try { $bytes = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($canonical)) } finally { $sha.Dispose() }
  return ([BitConverter]::ToString($bytes) -replace '-', '').ToLowerInvariant()
}

function Get-StampHash {
  param([string]$Text)
  $stamps = [regex]::Matches($Text, $PLAN_STAMP_PATTERN)
  if ($stamps.Count -ne 1) { return "" }
  return $stamps[0].Groups["hash"].Value
}

function Test-PlanStamp {
  param([string]$Text, [string]$Slug)
  return (Get-StampHash $Text) -ceq (Get-PlanHash $Text $Slug)
}
