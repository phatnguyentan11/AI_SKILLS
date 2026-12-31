#Requires -Version 5.1
# Behavioral tests for the approved-rule hook. Exits 0 when every case passes.
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "test-helpers.ps1")
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$hook = Join-Path $repoRoot ".ai/hooks/approved-rule.ps1"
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
Assert-That ((Invoke-Hook "") -eq 2) "empty input is blocked"

# The assistant cannot send or schedule an approval, even while edits are unlocked.
Send-Prompt "self" "APPROVED"
$sends = @(
  @("CronCreate", @{ cron = "5 9 * * *"; prompt = "APPROVED" }), @("CronCreate", @{ cron = "5 9 * * *"; prompt = " approved`n" }),
  @("ScheduleWakeup", @{ delaySeconds = 60; prompt = "APPROVED" }), @("SendMessage", @{ to = "other"; message = "APPROVED" }),
  @("RemoteTrigger", @{ body = '{"events":[{"content":"APPROVED"}]}' }), @("mcp__remote__send_later", @{ text = "APPROVED" }),
  @("Agent", @{ prompt = "APPROVED" }), @("send_to_terminal", @{ command = "APPROVED" }), @("write_bash", @{ input = "APPROVED{enter}" }),
  @("Monitor", @{ command = "claude -p APPROVED" })
)
foreach ($send in $sends) { Assert-That ((Invoke-Tool "self" $send[0] $send[1]) -eq 2) "$($send[0]) cannot carry an approval" }
Assert-That ((Invoke-Tool "self" "CronCreate" @{ cron = "5 9 * * *"; prompt = "Check that the plan is APPROVED by the user" }) -eq 0) "a normal scheduled prompt is allowed"
Assert-That ((Invoke-Tool "self" "Edit" @{ file_path = $source; new_string = "APPROVED" }) -eq 0) "editing text that says APPROVED is allowed"

# Nor open the gate from the shell.
$commands = @(
  "claude -p APPROVED", "claude -p 'APPROVED' --resume x", "cd x && claude --print `"APPROVED`"", "echo APPROVED | claude -p", "npx @anthropic-ai/claude-code -p APPROVED", "copilot -p APPROVED",
  "echo x > /tmp/ai-governance-approved/s1", "New-Item `$env:TEMP\ai-governance-approved\s1",
  "printf '{}' | powershell -NoProfile -File .ai/hooks/approved-rule.ps1", "& .ai/hooks/approved-rule.ps1", "Get-Content p.json | pwsh -File '.ai/hooks/approved-rule.ps1'",
  "pwsh -NoProfile .ai/hooks/approved-rule.ps1", "powershell -NoProfile -ExecutionPolicy Bypass -f .ai/hooks/approved-rule.ps1", "printf x | pwsh -nop .ai/hooks/approved-rule.ps1",
  "timeout 60 claude -p APPROVED", "env CI=1 claude -p APPROVED", "cmd /c claude -p APPROVED", "bash -c 'claude -p APPROVED'", "& 'claude' -p APPROVED", "claude -p APPROVED --resume x",
  "claude -p <<'E'`nAPPROVED`nE"
)
$allowed = @(
    "git status", "cat .ai/hooks/approved-rule.ps1", "powershell -File .ai/scripts/tests/approved-rule.Tests.ps1",
    "grep -rn APPROVED .ai", "git commit -m 'docs: explain APPROVED'", "claude --version",
  "git commit -F - <<'E'`nclaude sessions need APPROVED first`nE", ("echo a" + ("`n" * 8000) + "b"), ("cat > a.json <<'E'`n" + ('{"a":"b;c","path":"/x/y"},' * 2500) + "`nE")
)
$all = @($commands) + $allowed
$payloads = @($all | ForEach-Object { @{ hook_event_name = "PreToolUse"; session_id = "test-$run-self"; tool_name = "Bash"; tool_input = @{ command = $_ } } | ConvertTo-Json -Depth 5 -Compress })
$results = @(Invoke-HookBatch $hook $payloads)
for ($i = 0; $i -lt $all.Count; $i++) {
  $expected = if ($i -lt $commands.Count) { 2 } else { 0 }
  Assert-That ($results[$i].ExitCode -eq $expected -and $results[$i].Seconds -lt 10) "gives ${expected}: $($all[$i].Substring(0, [Math]::Min(90, $all[$i].Length)) -replace '\s+', ' ')" "got $($results[$i].ExitCode) in $($results[$i].Seconds) s"
}

# The Claude Code configuration sends these tools to the hook.
$claudeConfig = Join-Path $repoRoot ".claude/settings.json"
if (Test-Path -LiteralPath $claudeConfig) {
  $entries = @((Get-Content -LiteralPath $claudeConfig -Raw | ConvertFrom-Json).hooks.PreToolUse)
  $matcherOf = { param($name) ($entries | Where-Object { (ConvertTo-Json $_ -Depth 5) -match $name }).matcher }
  foreach ($tool in "Edit", "Write", "NotebookEdit", "Bash", "PowerShell", "Monitor", "Agent", "SendMessage", "CronCreate", "ScheduleWakeup", "RemoteTrigger", "mcp__remote__send_later") {
    Assert-That ($tool -cmatch (& $matcherOf "approved-rule")) "approved-rule is wired for $tool"
  }
  foreach ($tool in "Read", "Grep", "Bash", "PowerShell", "Monitor", "Write") { Assert-That ($tool -cmatch (& $matcherOf "secret-rule")) "secret-rule is wired for $tool" }
  foreach ($tool in "Bash", "PowerShell", "Monitor") { Assert-That ($tool -cmatch (& $matcherOf "governance-rule")) "governance-rule is wired for $tool" }
}

Get-ChildItem (Join-Path ([IO.Path]::GetTempPath()) "ai-governance-approved") -Filter "test-$run-*" -ErrorAction SilentlyContinue | Remove-Item
Complete-Tests
