# Lint .ai/skills/*/SKILL.md, .ai/agents/*.agent.md, .ai/instructions/*.instructions.md
# - YAML frontmatter present
# - name: lowercase-hyphen, <=64 chars, not containing forbidden tokens
# - description: <=1024 chars, present
# - body length (approx tokens) <= 5000 tokens (chars/4) for SKILL.md
# - SKILL.md name equals its folder name (Copilot does not load it otherwise)
# - agents: tools declared in YAML, known aliases, role limits, existing skills
#   (a missing tools field gives an agent every tool)
# - no *.prompt.md: Copilot no longer loads prompt files
[CmdletBinding()]
param(
  [string]$Path = ".ai",
  [switch]$WarningOnly
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "yaml-list.ps1")
$problems = New-Object System.Collections.Generic.List[string]
$TOOL_ALIASES = @("read", "search", "edit", "execute", "web", "todo")
$READ_ONLY_ROLES = @{
  "system-analyst" = @("edit", "execute"); "security-reviewer" = @("edit", "execute")
  "research-architect" = @("edit", "execute")
  "code-reviewer" = @("edit")
}

function Add-Problem { param([string]$m) $problems.Add($m) | Out-Null }

function Test-Agent {
  param([IO.FileInfo]$File, [string]$Yaml, [string]$Body)
  $label = $File.FullName
  $role = $File.Name -replace '\.agent\.md$', ''
  try {
    $tools = @(Get-YamlList $Yaml "tools")
    $skills = @(Get-YamlList $Yaml "skills")
  } catch {
    Add-Problem "${label}: $($_.Exception.Message)"
    return
  }
  if ($tools.Count -eq 0) { Add-Problem "${label}: missing 'tools' (the agent would get every tool)" }
  foreach ($tool in $tools) {
    if ($tool -eq "agent") { Add-Problem "${label}: agents must not spawn subagents"; continue }
    $isServer = $tool -match '^(?<server>[A-Za-z0-9_-]+)/\*$' -and ($TOOL_ALIASES + 'agent') -notcontains $Matches.server
    if ($TOOL_ALIASES -notcontains $tool -and -not $isServer) { Add-Problem "${label}: unknown tool '$tool'" }
    if ($READ_ONLY_ROLES.ContainsKey($role) -and $READ_ONLY_ROLES[$role] -contains $tool) { Add-Problem "${label}: read-only role must not have '$tool'" }
  }
  foreach ($skill in $skills) {
    if (-not (Test-Path (Join-Path $Path "skills/$skill/SKILL.md"))) { Add-Problem "${label}: unknown skill '$skill'" }
  }
  if ($Body -match '(?m)^- (tools|skills|model|mcpServers|permissionMode):') { Add-Problem "${label}: '$($Matches[1])' is ignored in the body; declare it in YAML" }
  if ("$Yaml`n$Body" -match '(?i)permissionMode\s*:\s*`?bypassPermissions') { Add-Problem "${label}: permissionMode bypassPermissions is forbidden (BR-AGENT-001)" }
}

$files = Get-ChildItem -Path $Path -Recurse -File -Include SKILL.md,*.agent.md,*.prompt.md,*.instructions.md `
  | Where-Object { $_.FullName -notmatch "[\\/]\.git[\\/]" }

foreach ($file in $files) {
  if ($file.Name -like "*.prompt.md") {
    Add-Problem "$($file.FullName): legacy prompt file; create a skill in .ai/skills instead"
    continue
  }
  $raw = Get-Content $file.FullName -Raw
  if ($raw -notmatch "^---\r?\n") {
    Add-Problem "$($file.FullName): missing YAML frontmatter"
    continue
  }

  # Split frontmatter and body
  $match = [regex]::Match($raw, "^---\r?\n(?<fm>[\s\S]*?)\r?\n---\r?\n(?<body>[\s\S]*)$")
  if (-not $match.Success) {
    Add-Problem "$($file.FullName): malformed YAML frontmatter (no closing ---)"
    continue
  }

  $fm = $match.Groups["fm"].Value
  $body = $match.Groups["body"].Value

  # name
  $nameMatch = [regex]::Match($fm, "(?m)^name:\s*(?<v>.+?)\s*$")
  if (-not $nameMatch.Success) {
    Add-Problem "$($file.FullName): missing 'name'"
  } else {
    $name = $nameMatch.Groups["v"].Value.Trim('"',"'")
    if ($name.Length -gt 64) { Add-Problem "$($file.FullName): name length $($name.Length) > 64" }
    if ($file.Name -eq "SKILL.md") {
      if ($name -cne $file.Directory.Name) { Add-Problem "$($file.FullName): name '$name' must match its folder '$($file.Directory.Name)'" }
      if ($name -notmatch "^[a-z0-9][a-z0-9-]*$") {
        Add-Problem "$($file.FullName): SKILL.md name must be lowercase-hyphen, got '$name'"
      }
      if ($name -match "(?i)(anthropic|claude)") {
        Add-Problem "$($file.FullName): SKILL.md name must not contain 'anthropic' or 'claude'"
      }
    }
  }

  # description
  $descMatch = [regex]::Match($fm, "(?m)^description:\s*(?<v>.+?)\s*$")
  if (-not $descMatch.Success) {
    Add-Problem "$($file.FullName): missing 'description'"
  } else {
    $rawDesc = $descMatch.Groups["v"].Value
    if ($rawDesc -notmatch '^["'']' -and $rawDesc -match ':\s') { Add-Problem "$($file.FullName): quote the description, ': ' is not valid in plain YAML" }
    $desc = $rawDesc.Trim('"',"'")
    if ($desc.Length -gt 1024) { Add-Problem "$($file.FullName): description length $($desc.Length) > 1024" }
  }

  # body size for SKILL.md
  if ($file.Name -eq "SKILL.md") {
    $approxTokens = [int]($body.Length / 4)
    if ($approxTokens -gt 5000) {
      Add-Problem "$($file.FullName): body approx $approxTokens tokens > 5000; move content into reference/"
    }
  }

  if ($file.Name -like "*.agent.md") { Test-Agent $file $fm $body }
}

# Shared files live in .ai/. The Copilot side and the Claude side must not point to each other.
# Exceptions: GitHub only reads workflows and the pull request template from .github/.
$CLAUDE_LINK = '\.claude[/\\]|\bCLAUDE\.md'
$COPILOT_LINK = '\.github[/\\]+(?!workflows|pull_request_template)'
function Test-CrossReference {
  param([string[]]$Files, [string]$Pattern)
  $found = $Files | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | ForEach-Object { Select-String -LiteralPath $_ -Pattern $Pattern }
  foreach ($hit in $found) { Add-Problem "$($hit.Path):$($hit.LineNumber): cross reference '$($hit.Matches[0].Value)'; move the shared file to .ai/ and point there" }
}

# Every installed assistant must run all three hooks; a missing entry would switch a gate off silently.
$SHELL_TOOLS = @("Bash", "PowerShell", "Monitor")
$HOOKED_TOOLS = @{
  "approved-rule" = $SHELL_TOOLS + @("Edit", "Write", "NotebookEdit", "Agent", "SendMessage", "CronCreate", "ScheduleWakeup", "RemoteTrigger")
  "governance-rule" = $SHELL_TOOLS
  "secret-rule" = $SHELL_TOOLS + @("Read", "Grep", "Edit", "Write", "NotebookEdit")
}
function Test-HookWiring {
  param([string]$Config, [bool]$NeedsOnFailure)
  if (-not (Test-Path -LiteralPath $Config)) { Add-Problem "${Config}: missing hook configuration"; return }
  try { $settings = Get-Content -LiteralPath $Config -Raw | ConvertFrom-Json } catch { Add-Problem "${Config}: not valid JSON"; return }
  if ($settings.disableAllHooks) { Add-Problem "${Config}: disableAllHooks switches every gate off" }
  $required = @{ UserPromptSubmit = @("approved-rule"); PreToolUse = @("approved-rule", "governance-rule", "secret-rule") }
  foreach ($eventName in $required.Keys) {
    $wired = ConvertTo-Json -InputObject @($settings.hooks.$eventName) -Depth 10
    foreach ($hook in $required[$eventName]) {
      if ($wired -notmatch "\.ai/hooks/$hook\.ps1") { Add-Problem "${Config}: $hook.ps1 is not wired for $eventName" }
    }
    if ($NeedsOnFailure -and $eventName -eq "PreToolUse") {
      foreach ($hook in $required[$eventName]) {
        $wiredFor = @($settings.hooks.$eventName | Where-Object { (ConvertTo-Json $_ -Depth 10) -match "\.ai/hooks/$hook\.ps1" })
        foreach ($tool in $HOOKED_TOOLS[$hook]) {
          if ($wiredFor.Count -gt 0 -and -not ($wiredFor | Where-Object { -not $_.matcher -or $tool -cmatch $_.matcher })) { Add-Problem "${Config}: $hook.ps1 does not run on $tool" }
        }
      }
    }
    # Claude Code runs the tool when a hook fails, unless the entry says otherwise. Copilot denies it by itself.
    if (-not $NeedsOnFailure) { continue }
    foreach ($entry in $settings.hooks.$eventName) {
      foreach ($call in @(if ($entry.hooks) { $entry.hooks } else { $entry })) {
        if ((ConvertTo-Json $call -Depth 5) -match '\.ai/hooks/' -and $call.onFailure -ne "block") { Add-Problem "${Config}: a hook for $eventName lacks 'onFailure': 'block'" }
      }
    }
  }
}

$projectRoot = Split-Path (Resolve-Path -LiteralPath $Path).Path
foreach ($side in @(
    @{ Folder = ".github"; Config = "hooks/governance-hooks.json"; Forbidden = $CLAUDE_LINK },
    @{ Folder = ".claude"; Config = "settings.json"; Forbidden = $COPILOT_LINK; NeedsOnFailure = $true })) {
  $folder = Join-Path $projectRoot $side.Folder
  $config = Join-Path $folder $side.Config
  $manifest = Join-Path $folder ".sync-manifest"
  Test-CrossReference @($config) $side.Forbidden
  # Files the project owns are not checked, only the ones this package generates.
  if (-not (Test-Path -LiteralPath $manifest)) { continue }
  Test-HookWiring $config ([bool]$side.NeedsOnFailure)
  Test-CrossReference @(Get-Content -LiteralPath $manifest | Where-Object { $_ -and $_ -notmatch '^#' } | ForEach-Object { Join-Path $projectRoot $_ }) $side.Forbidden
}
Test-CrossReference @(Join-Path $projectRoot "CLAUDE.md") "^\s*@$COPILOT_LINK"
foreach ($source in "agents", "skills", "instructions", "core-instructions.md") {
  $location = Join-Path $Path $source
  if (-not (Test-Path -LiteralPath $location)) { continue }
  Test-CrossReference @(Get-ChildItem -LiteralPath $location -Recurse -File -Force | ForEach-Object { $_.FullName }) "$CLAUDE_LINK|$COPILOT_LINK"
}

if ($problems.Count -eq 0) {
  Write-Host "[lint-skills] OK ($($files.Count) files)"
  exit 0
}

Write-Warning "[lint-skills] $($problems.Count) problem(s):"
foreach ($p in $problems) { Write-Warning " - $p" }

if ($WarningOnly) { exit 0 } else { exit 1 }
