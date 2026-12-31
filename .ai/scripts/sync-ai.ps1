#Requires -Version 5.1
<#
.SYNOPSIS
    Generates the GitHub Copilot and Claude Code files from the shared source in .ai/.

.DESCRIPTION
    Source                                 GitHub Copilot                     Claude Code
    .ai/core-instructions.md               .github/copilot-instructions.md    imported by CLAUDE.md
    .ai/instructions/*.instructions.md     .github/instructions/              .claude/rules/*.md
    .ai/agents/*.agent.md                  .github/agents/                    .claude/agents/*.md
    .ai/skills/**                          .github/skills/                    .claude/skills/

    A link to a source agent, instruction or skill becomes a link inside the folder of that
    assistant, so neither side points to the other. Links to other .ai/ files stay as they are.

    <target>/.sync-manifest lists the generated files. Only listed files are ever replaced
    or removed; other files (workflows, settings.json, your own agents) are untouched.

.PARAMETER Check
    Write nothing. Exit 1 when a generated folder does not match .ai/. Used by CI.

.PARAMETER Target
    Copilot, Claude or All. Default: the targets that already have a manifest, or both.

.PARAMETER Root
    Repository root. Defaults to the repository of this script.

.EXAMPLE
    powershell -File .ai/scripts/sync-ai.ps1
    powershell -File .ai/scripts/sync-ai.ps1 -Check
#>
[CmdletBinding()]
param(
  [switch]$Check,
  [ValidateSet("Auto", "Copilot", "Claude", "All")]
  [string]$Target = "Auto",
  [string]$Root = ""
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "yaml-list.ps1")
# PowerShell 5.1 does not set $PSScriptRoot while it binds parameter defaults.
if (-not $Root) { $Root = Join-Path $PSScriptRoot "../.." }
$Root = (Resolve-Path -LiteralPath $Root).Path
$FOLDERS = [ordered]@{ Copilot = ".github"; Claude = ".claude" }
$TOOL_MAP = @{
  read = @("Read"); search = @("Grep", "Glob"); edit = @("Edit", "Write", "NotebookEdit")
  execute = @("Bash", "PowerShell"); web = @("WebFetch", "WebSearch"); todo = @("TodoWrite")
}
$utf8 = New-Object Text.UTF8Encoding($false)

function Read-Text {
  param([string]$Path)
  $text = [IO.File]::ReadAllText($Path, $utf8)
  if ($text.Contains([char]0)) { throw "$Path is a binary file; only text files are supported." }
  return $text -replace "`r`n", "`n"
}
function Get-FullPath { param([string]$Relative) return [IO.Path]::GetFullPath((Join-Path $Root $Relative)) }
function Get-Notice { param([string]$Source) return "<!-- Generated from $Source by .ai/scripts/sync-ai.ps1. Do not edit: change the source and run the script. -->" }

# Points links to agents, instructions and skills at the copy of the same assistant.
function Convert-Links {
  param([string]$Text, [string]$Assistant)
  if ($Assistant -eq "Copilot") {
    $Text = $Text -replace '\.ai/core-instructions\.md', '.github/copilot-instructions.md'
    return $Text -replace '\.ai(?<s>[/\\])(?<kind>agents|instructions|skills)(?=[/\\][\w-]+[./\\])', '.github${s}${kind}'
  }
  $Text = $Text -replace '\.ai/agents/([\w-]+)\.agent\.md', '.claude/agents/$1.md'
  $Text = $Text -replace '\.ai/instructions/([\w-]+)\.instructions\.md', '.claude/rules/$1.md'
  return $Text -replace '\.ai(?<s>[/\\])skills(?=[/\\][\w-]+[./\\])', '.claude${s}skills'
}

function Add-Notice {
  param([string]$Path, [string]$Source, [string]$Assistant)
  $doc = Split-Document $Path
  return "---`n$($doc.Yaml)`n---`n`n$(Get-Notice $Source)`n`n$(Convert-Links $doc.Body $Assistant)"
}

function Split-Document {
  param([string]$Path)
  $match = [regex]::Match((Read-Text $Path), '^---\n(?<yaml>[\s\S]*?)\n---\n(?<body>[\s\S]*)$')
  if (-not $match.Success) { throw "$Path has no YAML frontmatter." }
  return [pscustomobject]@{ Yaml = $match.Groups["yaml"].Value; Body = $match.Groups["body"].Value.TrimStart("`n") }
}

function Get-Field {
  param([string]$Yaml, [string]$Name)
  return [regex]::Match($Yaml, "(?m)^${Name}:[ \t]*(?<v>.*?)[ \t]*$").Groups["v"].Value
}

function ConvertTo-Rule {
  param([IO.FileInfo]$File)
  $doc = Split-Document $File.FullName
  $globs = @((Get-Field $doc.Yaml "applyTo").Trim('"', "'") -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  if ($globs.Count -eq 0) { throw "$($File.Name): missing 'applyTo'." }
  $notice = Get-Notice ".ai/instructions/$($File.Name)"
  $body = Convert-Links $doc.Body "Claude"
  # A Claude rule without paths is always loaded.
  if ($globs -contains "**") { return "$notice`n`n$body" }
  $paths = ($globs | ForEach-Object { "  - `"$_`"" }) -join "`n"
  return "---`npaths:`n$paths`n---`n`n$notice`n`n$body"
}

function ConvertTo-ClaudeTools {
  param([string[]]$Tools, [string]$FileName)
  foreach ($tool in $Tools) {
    if ($TOOL_MAP.ContainsKey($tool)) { $TOOL_MAP[$tool] }
    elseif ($tool -match '^(?<server>[A-Za-z0-9_-]+)/\*$' -and -not $TOOL_MAP.ContainsKey($Matches.server)) { "mcp__$($Matches.server)" }
    else { throw "${FileName}: tool '$tool' has no Claude Code mapping." }
  }
}

function ConvertTo-ClaudeAgent {
  param([IO.FileInfo]$File)
  $doc = Split-Document $File.FullName
  $tools = @(Get-YamlList $doc.Yaml "tools")
  # Without a tools field Claude Code would grant every tool.
  if ($tools.Count -eq 0) { throw "$($File.Name): missing 'tools'." }
  $lines = @(
    "name: $($File.Name -replace '\.agent\.md$', '')",
    "description: $(Get-Field $doc.Yaml 'description')",
    "tools: $(@(ConvertTo-ClaudeTools $tools $File.Name) -join ', ')"
  )
  $skills = @(Get-YamlList $doc.Yaml "skills")
  if ($skills.Count -gt 0) { $lines += "skills:"; $lines += $skills | ForEach-Object { "  - $_" } }
  $turns = [regex]::Match($doc.Body, '(?m)^- maxTurns: (?<n>\d+)')
  if ($turns.Success) { $lines += "maxTurns: $($turns.Groups['n'].Value)" }
  return "---`n$($lines -join "`n")`n---`n`n$(Get-Notice ".ai/agents/$($File.Name)")`n`n$(Convert-Links $doc.Body "Claude")"
}

function Get-SourceFiles {
  param([string]$Folder, [string]$Filter, [switch]$Recurse)
  $path = Get-FullPath $Folder
  if (-not (Test-Path -LiteralPath $path)) { return @() }
  # -Force: Linux hides dotfiles, Windows does not. OS litter is never committed.
  return @(Get-ChildItem -LiteralPath $path -Filter $Filter -File -Recurse:$Recurse -Force | Where-Object { @(".DS_Store", "Thumbs.db") -notcontains $_.Name })
}

function Add-SkillFiles {
  param([System.Collections.IDictionary]$Expected, [string]$Assistant)
  $skillsRoot = Get-FullPath ".ai/skills"
  foreach ($file in Get-SourceFiles ".ai/skills" "*" -Recurse) {
    $relative = $file.FullName.Substring($skillsRoot.Length + 1).Replace('\', '/')
    $text = if ($file.Name -eq "SKILL.md") { Add-Notice $file.FullName ".ai/skills/$relative" $Assistant }
      else { Convert-Links (Read-Text $file.FullName) $Assistant }
    $Expected["$($FOLDERS[$Assistant])/skills/$relative"] = $text
  }
}

function Get-ExpectedFiles {
  param([string]$Assistant)
  $isCopilot = $Assistant -eq "Copilot"
  $expected = [ordered]@{}
  $core = Get-FullPath ".ai/core-instructions.md"
  if ($isCopilot -and (Test-Path -LiteralPath $core)) {
    $expected[".github/copilot-instructions.md"] = "$(Get-Notice '.ai/core-instructions.md')`n`n$(Convert-Links (Read-Text $core) $Assistant)"
  }
  foreach ($file in Get-SourceFiles ".ai/instructions" "*.instructions.md") {
    if ($isCopilot) { $expected[".github/instructions/$($file.Name)"] = Add-Notice $file.FullName ".ai/instructions/$($file.Name)" $Assistant; continue }
    $expected[".claude/rules/$($file.Name -replace '\.instructions\.md$', '.md')"] = ConvertTo-Rule $file
  }
  foreach ($file in Get-SourceFiles ".ai/agents" "*.agent.md") {
    # Both conversions refuse an agent without tools.
    $claudeAgent = ConvertTo-ClaudeAgent $file
    if ($isCopilot) { $expected[".github/agents/$($file.Name)"] = Add-Notice $file.FullName ".ai/agents/$($file.Name)" $Assistant; continue }
    $expected[".claude/agents/$($file.Name -replace '\.agent\.md$', '.md')"] = $claudeAgent
  }
  Add-SkillFiles $expected $Assistant
  # Ordinal order is the same on every platform.
  $keys = [string[]]@($expected.Keys)
  [Array]::Sort($keys, [StringComparer]::Ordinal)
  $sorted = [ordered]@{}
  foreach ($key in $keys) { $sorted[$key] = $expected[$key] }
  return $sorted
}

function Get-ManifestFiles {
  param([string]$Folder)
  $path = Get-FullPath "$Folder/.sync-manifest"
  if (-not (Test-Path -LiteralPath $path)) { return @() }
  $targetRoot = (Get-FullPath $Folder) + [IO.Path]::DirectorySeparatorChar
  return @((Read-Text $path) -split "`n" | Where-Object { $_ -and $_ -notmatch '^#' } | ForEach-Object {
    if (-not (Get-FullPath $_).StartsWith($targetRoot, [StringComparison]::OrdinalIgnoreCase)) { throw "Manifest entry outside $Folder/: $_" }
    $_
  })
}

function Get-Assistants {
  if ($Target -eq "All") { return @($FOLDERS.Keys) }
  if ($Target -ne "Auto") { return @($Target) }
  $installed = @($FOLDERS.Keys | Where-Object { Test-Path -LiteralPath (Get-FullPath "$($FOLDERS[$_])/.sync-manifest") })
  if ($installed.Count -gt 0) { return $installed }
  return @($FOLDERS.Keys)
}

# Compares one assistant folder with the source. Writes nothing.
function Get-SyncState {
  param([string]$Assistant)
  $folder = $FOLDERS[$Assistant]
  $expected = Get-ExpectedFiles $Assistant
  $previous = @(Get-ManifestFiles $folder)
  $changed = @($expected.Keys | Where-Object {
    $path = Get-FullPath $_
    -not (Test-Path -LiteralPath $path) -or (Read-Text $path).TrimStart([char]0xFEFF) -cne $expected[$_].TrimStart([char]0xFEFF) -or
      ($previous -contains $_ -and $previous -cnotcontains $_)  # renamed by case only
  })
  $manifest = "# Files generated by .ai/scripts/sync-ai.ps1. Do not edit.`n$(@($expected.Keys) -join "`n")`n"
  $manifestPath = Get-FullPath "$folder/.sync-manifest"
  return [pscustomobject]@{
    Folder = $folder; Expected = $expected; Changed = $changed; Manifest = $manifest
    Stale = @($previous | Where-Object { @($expected.Keys) -cnotcontains $_ })
    Clashes = @($changed | Where-Object { $previous -notcontains $_ -and (Test-Path -LiteralPath (Get-FullPath $_)) })
    IsManifestCurrent = (Test-Path -LiteralPath $manifestPath) -and (Read-Text $manifestPath) -ceq $manifest
  }
}

function Write-Text {
  param([string]$Relative, [string]$Text)
  $path = Get-FullPath $Relative
  $null = New-Item -ItemType Directory -Path (Split-Path $path) -Force
  # PowerShell 5.1 needs a BOM to read non-ASCII scripts, and .gitattributes keeps *.ps1 as CRLF.
  if ($Relative -like "*.ps1") {
    [IO.File]::WriteAllText($path, ($Text.TrimStart([char]0xFEFF) -replace "`n", "`r`n"), (New-Object Text.UTF8Encoding($true)))
    return
  }
  [IO.File]::WriteAllText($path, $Text, $utf8)
}

try {
  $states = @(Get-Assistants | ForEach-Object { Get-SyncState $_ })
  $total = ($states | ForEach-Object { $_.Expected.Count } | Measure-Object -Sum).Sum

  if ($Check) {
    foreach ($state in $states) {
      foreach ($item in $state.Changed) { Write-Host "[sync-ai] out of date: $item" }
      foreach ($item in $state.Stale) { Write-Host "[sync-ai] no longer in .ai/: $item" }
    }
    if (@($states | Where-Object { $_.Changed.Count + $_.Stale.Count -gt 0 -or -not $_.IsManifestCurrent }).Count -gt 0) {
      Write-Host "[sync-ai] FAILED. Run: powershell -File .ai/scripts/sync-ai.ps1"
      exit 1
    }
    Write-Host "[sync-ai] OK ($total files in $(@($states.Folder) -join ', '))"
    exit 0
  }

  # Refuse before anything is written, so a clash on one side leaves both sides unchanged.
  $clashes = @($states | ForEach-Object { $_.Clashes })
  if ($clashes.Count -gt 0) { throw "These files were not generated by this script and would be overwritten: $($clashes -join ', ')" }

  foreach ($state in $states) {
    # Stale first: on Windows a name that differs only by case is the same file.
    foreach ($item in $state.Stale) {
      $path = Get-FullPath $item
      if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }
    }
    foreach ($item in $state.Changed) { Write-Text $item $state.Expected[$item] }
    Write-Text "$($state.Folder)/.sync-manifest" $state.Manifest
    Write-Host "[sync-ai] $($state.Folder): $($state.Changed.Count) written, $($state.Stale.Count) removed, $($state.Expected.Count) total."
  }
  exit 0
} catch {
  Write-Host "[sync-ai] FAILED: $($_.Exception.Message)"
  exit 1
}
