# approved-rule: file edits are allowed only while the user's latest message is exactly APPROVED
# (BR-PLAN-001, BR-IMPL-001).
# UserPromptSubmit: records or clears the approval of the session. PreToolUse: checks it, and stops the
# assistant from approving itself: no sent or scheduled APPROVED, no shell command that opens the gate.
# A failure of this script blocks.
# Exit 0 = allow, exit 2 = block (Claude Code / GitHub Copilot hook contract).
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
trap { [Console]::Error.WriteLine("[approved-rule] Hook failed ($($_.Exception.GetType().Name)). Blocked."); exit 2 }

$EDIT_TOOLS = @(
  "Edit", "Write", "MultiEdit", "NotebookEdit",
  "create", "str_replace", "insert", "str_replace_editor", "apply_patch",
  "create_file", "replace_string_in_file", "multi_replace_string_in_file",
  "insert_edit_into_file", "edit_notebook_file", "create_new_jupyter_notebook", "editFiles", "createFile"
)
# Tools that can put a message into this session, another session or a schedule.
$SEND_TOOLS = '^(Agent|Task|SubagentHandback|SendMessage|SendToProject|CronCreate|ScheduleWakeup|RemoteTrigger|send_to_terminal|write_bash|write_powershell|mcp__.*(send|schedul|trigger|cron|message|remind|routine|create_task).*)$'
# Assistant at command position, also behind a wrapper. Classes are bounded so a large command stays fast.
$ASSISTANT_CLI = '(?im)(^|[;&|({]|\bnpx[ \t]+(-\S+[ \t]+)*|\b(timeout|env|nohup|sudo|xargs)\b[^;&|\r\n]{0,200}?[ \t]|\bcmd(\.exe)?[ \t]+/c[ \t]+|\b(ba|z)?sh[ \t]+-l?c[ \t]+)[ \t]*["'']?(gh[ \t]+)?([^\s;&|({"'']*[\\/])?(claude|claude-code|copilot|codex|gemini)(\.(exe|cmd|ps1))?["'']?(\s|$)'
# APPROVED as a value: quoted, before another option or separator, or at the end of a line. Not inside a sentence.
$APPROVED_VALUE = '(?m)(^|[\s"''=])APPROVED(["'']|[ \t]*\r?$|[ \t]*[|;&<>]|[ \t]+-)'
$PATH_FIELDS = @("file_path", "filePath", "path", "notebook_path")

function Stop-WithBlock {
  param([string]$Reason)
  [Console]::Error.WriteLine("[approved-rule] $Reason")
  exit 2
}

function Get-ToolPaths {
  param($Node)
  if ($null -eq $Node) { return }
  if ($Node -is [string]) {
    foreach ($m in [regex]::Matches($Node, '(?m)^\*\*\* (?:Add File|Update File|Delete File|Move to): (.+?)\s*$')) { $m.Groups[1].Value }
    return
  }
  if ($Node -is [System.Collections.IEnumerable]) {
    foreach ($item in $Node) { Get-ToolPaths $item }
    return
  }
  if ($Node -isnot [System.Management.Automation.PSCustomObject]) { return }
  foreach ($prop in $Node.PSObject.Properties) {
    if ($PATH_FIELDS -contains $prop.Name -and $prop.Value -is [string]) { $prop.Value }
    elseif (@("input", "patch") -contains $prop.Name -or $prop.Value -isnot [string]) { Get-ToolPaths $prop.Value }
  }
}

function Test-SelfApproval {
  param([string]$Tool, $ToolInput)
  if ($Tool -match $SEND_TOOLS) {
    # Compare whole values, also inside a JSON body passed as text.
    $json = (ConvertTo-Json -InputObject $ToolInput -Depth 20 -Compress) -replace '\\+[nrt]', ' ' -replace '\\+"', '"' -replace '(?i)\{enter\}', ''
    if ($json -match '"\s*APPROVED\s*"') { Stop-WithBlock "Only the user may type APPROVED. It cannot be sent or scheduled." }
  }
  $command = [string]$(if ($ToolInput.command) { $ToolInput.command } else { $ToolInput.cmd })
  if (-not $command -or $ToolInput -is [string]) { return }
  if ($command -match 'ai-governance-approved') { Stop-WithBlock "The approval record must not be touched from a command." }
  if ($command -match '(&|(^|[;|]\s*)\.)\s+["'']?[^\s"'']*approved-rule\.ps1|\b(pwsh|powershell)(\.exe)?\b[^;|&\r\n]*[\\/]approved-rule\.ps1') { Stop-WithBlock "The approval hook must not be run by hand." }
  if ($command -cmatch $APPROVED_VALUE -and $command -match $ASSISTANT_CLI) { Stop-WithBlock "Another assistant session must not be started with APPROVED." }
}

function Test-IsUnder {
  param([string]$Path, [string]$Folder)
  $root = [IO.Path]::GetFullPath($Folder).TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
  return $Path.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)
}

$reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)
$raw = $reader.ReadToEnd()
if (-not $raw.Trim()) { Stop-WithBlock "The hook input is empty." }
try { $payload = $raw | ConvertFrom-Json } catch { Stop-WithBlock "Cannot read the hook input." }

$sessionId = [string]$payload.session_id
$safeId = $sessionId -replace '[^A-Za-z0-9_-]', '_'
$markerDir = Join-Path ([IO.Path]::GetTempPath()) "ai-governance-approved"
$marker = Join-Path $markerDir $safeId

if ($payload.hook_event_name -eq "UserPromptSubmit") {
  if (-not $safeId) { exit 0 }
  $prompt = [string]$payload.prompt
  # Harness messages are not the user speaking: keep the current state.
  if ($prompt -match '^\s*<(task-notification|system-reminder|agent-message|teammate-message)\b') { exit 0 }
  if ($prompt.Trim() -ceq "APPROVED") {
    $null = New-Item -ItemType Directory -Path $markerDir -Force
    [IO.File]::WriteAllText($marker, [DateTime]::UtcNow.ToString("o"))
  } elseif (Test-Path -LiteralPath $marker) {
    Remove-Item -LiteralPath $marker
  }
  exit 0
}

$toolInput = $payload.tool_input
if ($toolInput -is [string]) {
  try { $toolInput = $toolInput | ConvertFrom-Json } catch { Write-Verbose "tool_input is plain text" }
}
if ($EDIT_TOOLS -notcontains [string]$payload.tool_name) {
  Test-SelfApproval ([string]$payload.tool_name) $toolInput
  exit 0
}
if ($toolInput -isnot [string] -and $toolInput.command -eq "view") { exit 0 }
if ($safeId -and (Test-Path -LiteralPath $marker)) { exit 0 }

# Not approved: only plans, Claude memory/plans and temp files may be written.
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "../.."))
$userHome = [Environment]::GetFolderPath("UserProfile")
$allowedFolders = @(
  (Join-Path $repoRoot "plan"), (Join-Path $repoRoot "plans"), (Join-Path $repoRoot ".ai/plans"),
  (Join-Path $userHome ".claude/plans"), [IO.Path]::GetTempPath()
)
if ($env:LOCALAPPDATA) { $allowedFolders += Join-Path $env:LOCALAPPDATA "Temp" }
$memoryPattern = '^' + [regex]::Escape([IO.Path]::GetFullPath((Join-Path $userHome ".claude/projects"))) + '[\\/][^\\/]+[\\/]memory[\\/]'

$baseDir = if ($payload.cwd) { [string]$payload.cwd } else { $repoRoot }
$paths = @(Get-ToolPaths $toolInput)
$blockedPaths = @($paths | Where-Object {
  $full = [IO.Path]::GetFullPath([IO.Path]::Combine($baseDir, $_))
  $isAllowed = $full -match $memoryPattern
  foreach ($folder in $allowedFolders) { if (Test-IsUnder $full $folder) { $isAllowed = $true } }
  (-not $isAllowed) -or $full -match '[\\/]ai-governance-approved([\\/]|$)'
})
if ($paths.Count -gt 0 -and $blockedPaths.Count -eq 0) { exit 0 }

Stop-WithBlock "No approval for this edit. Present the plan (scope, files, risks, verification) and wait until the user replies exactly APPROVED. Do not work around this with shell commands."
