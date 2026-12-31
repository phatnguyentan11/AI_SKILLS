#Requires -Version 5.1
# Behavioral tests for the approved-rule hook. Exits 0 when every case passes.
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "test-helpers.ps1")
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$hook = Join-Path $repoRoot ".github/hooks/approved-rule.ps1"
$run = [guid]::NewGuid().ToString("N")
$source = Join-Path $repoRoot "src/App.cs"

function Invoke-Hook {
  param($Payload)
  $json = if ($Payload -is [string]) { $Payload } else { $Payload | ConvertTo-Json -Depth 10 -Compress }
  $previous = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $null = $json | & $script:engine -NoProfile -ExecutionPolicy Bypass -File $hook 2>&1
  $ErrorActionPreference = $previous
  return $LASTEXITCODE
}

function Send-Prompt {
  param([string]$Session, [string]$Text)
  $null = Invoke-Hook @{ hook_event_name = "UserPromptSubmit"; session_id = "test-$run-$Session"; prompt = $Text }
}

function Invoke-Tool {
  param([string]$Session, [string]$Tool, [hashtable]$ToolInput)
  return Invoke-Hook @{ hook_event_name = "PreToolUse"; session_id = "test-$run-$Session"; cwd = $repoRoot; tool_name = $Tool; tool_input = $ToolInput }
}

# Only the exact word unlocks edits.
$prompts = @(
  @("APPROVED", 0), @(" APPROVED ", 0), @("APPROVE", 2), @("Approved", 2), @("APPROVED.", 2), @("APPROVED!", 2),
  @("OK APPROVED", 2), @("APPROVED`nand rename the class", 2), @("LGTM", 2)
)
$i = 0
foreach ($case in $prompts) {
  $i++
  Send-Prompt "p$i" $case[0]
  $actual = Invoke-Tool "p$i" "Edit" @{ file_path = $source }
  Assert-That ($actual -eq $case[1]) "prompt '$($case[0] -replace "`n", ' ')' gives $($case[1])" "got $actual"
}

# Every edit tool of both assistants is locked without approval.
foreach ($tool in @("Edit", "Write", "MultiEdit", "create_file", "replace_string_in_file", "editFiles")) {
  Assert-That ((Invoke-Tool "none" $tool @{ filePath = $source }) -eq 2) "$tool is locked"
}
Assert-That ((Invoke-Tool "none" "NotebookEdit" @{ notebook_path = "a.ipynb" }) -eq 2) "NotebookEdit is locked"
Assert-That ((Invoke-Tool "none" "Write" @{ content = "x" }) -eq 2) "edit without a path is locked"
Assert-That ((Invoke-Tool "none" "str_replace_editor" @{ command = "view"; path = $source }) -eq 0) "view command is allowed"
Assert-That ((Invoke-Tool "none" "Write" @{ file_path = (Join-Path $repoRoot ".claude/settings.json") }) -eq 2) "hook configuration is locked"

# Approval belongs to one session.
Send-Prompt "a" "APPROVED"
Assert-That ((Invoke-Tool "b" "Edit" @{ file_path = $source }) -eq 2) "approval does not leak to another session"
Send-Prompt "a" "<system-reminder>note</system-reminder>"
Assert-That ((Invoke-Tool "a" "Edit" @{ file_path = $source }) -eq 0) "harness message keeps the approval"
Send-Prompt "a" "what changed?"
Assert-That ((Invoke-Tool "a" "Edit" @{ file_path = $source }) -eq 2) "a question locks edits again"

Assert-That ((Invoke-Hook "{not json") -eq 2) "unreadable input is blocked"

Get-ChildItem (Join-Path ([IO.Path]::GetTempPath()) "ai-governance-approved") -Filter "test-$run-*" -ErrorAction SilentlyContinue | Remove-Item
Complete-Tests
