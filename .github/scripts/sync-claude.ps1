#Requires -Version 5.1
<#
.SYNOPSIS
    Generates the Claude Code files under .claude/ from the source files under .github/.

.DESCRIPTION
    .github/instructions/*.instructions.md -> .claude/rules/*.md   (applyTo becomes paths)
    .github/agents/*.agent.md              -> .claude/agents/*.md  (tools, skills, maxTurns)
    .github/skills/**                      -> .claude/skills/**    (copied in full)

    .claude/.sync-manifest lists the generated files. Only listed files are ever replaced
    or removed; other files under .claude/ (settings.json, your own agents) are untouched.

.PARAMETER Check
    Write nothing. Exit 1 when .claude/ does not match .github/. Used by CI.

.PARAMETER Root
    Repository root. Defaults to the repository of this script.

.EXAMPLE
    powershell -File .github/scripts/sync-claude.ps1
    powershell -File .github/scripts/sync-claude.ps1 -Check
#>
[CmdletBinding()]
param(
  [switch]$Check,
  [string]$Root = ""
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "yaml-list.ps1")
# PowerShell 5.1 does not set $PSScriptRoot while it binds parameter defaults.
if (-not $Root) { $Root = Join-Path $PSScriptRoot "../.." }
$Root = (Resolve-Path -LiteralPath $Root).Path
$MANIFEST = ".claude/.sync-manifest"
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
function Get-Notice { param([string]$Source) return "<!-- Generated from $Source by .github/scripts/sync-claude.ps1. Do not edit: change the source and run the script. -->" }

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
  $notice = Get-Notice ".github/instructions/$($File.Name)"
  # A Claude rule without paths is always loaded.
  if ($globs -contains "**") { return "$notice`n`n$($doc.Body)" }
  $paths = ($globs | ForEach-Object { "  - `"$_`"" }) -join "`n"
  return "---`npaths:`n$paths`n---`n`n$notice`n`n$($doc.Body)"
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
  return "---`n$($lines -join "`n")`n---`n`n$(Get-Notice ".github/agents/$($File.Name)")`n`n$($doc.Body)"
}

function Get-SourceFiles {
  param([string]$Folder, [string]$Filter, [switch]$Recurse)
  $path = Get-FullPath $Folder
  if (-not (Test-Path -LiteralPath $path)) { return @() }
  # -Force: Linux hides dotfiles, Windows does not. OS litter is never committed.
  return @(Get-ChildItem -LiteralPath $path -Filter $Filter -File -Recurse:$Recurse -Force | Where-Object { @(".DS_Store", "Thumbs.db") -notcontains $_.Name })
}

function Get-ExpectedFiles {
  $expected = [ordered]@{}
  foreach ($file in Get-SourceFiles ".github/instructions" "*.instructions.md") {
    $expected[".claude/rules/$($file.Name -replace '\.instructions\.md$', '.md')"] = ConvertTo-Rule $file
  }
  foreach ($file in Get-SourceFiles ".github/agents" "*.agent.md") {
    $expected[".claude/agents/$($file.Name -replace '\.agent\.md$', '.md')"] = ConvertTo-ClaudeAgent $file
  }
  $skillsRoot = Get-FullPath ".github/skills"
  foreach ($file in Get-SourceFiles ".github/skills" "*" -Recurse) {
    $relative = $file.FullName.Substring($skillsRoot.Length + 1).Replace('\', '/')
    $text = Read-Text $file.FullName
    if ($file.Name -eq "SKILL.md") {
      $doc = Split-Document $file.FullName
      $text = "---`n$($doc.Yaml)`n---`n`n$(Get-Notice ".github/skills/$relative")`n`n$($doc.Body)"
    }
    $expected[".claude/skills/$relative"] = $text
  }
  # Ordinal order is the same on every platform.
  $keys = [string[]]@($expected.Keys)
  [Array]::Sort($keys, [StringComparer]::Ordinal)
  $sorted = [ordered]@{}
  foreach ($key in $keys) { $sorted[$key] = $expected[$key] }
  return $sorted
}

function Get-ManifestFiles {
  $path = Get-FullPath $MANIFEST
  if (-not (Test-Path -LiteralPath $path)) { return @() }
  $claudeRoot = (Get-FullPath ".claude") + [IO.Path]::DirectorySeparatorChar
  return @((Read-Text $path) -split "`n" | Where-Object { $_ -and $_ -notmatch '^#' } | ForEach-Object {
    if (-not (Get-FullPath $_).StartsWith($claudeRoot, [StringComparison]::OrdinalIgnoreCase)) { throw "Manifest entry outside .claude/: $_" }
    $_
  })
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
  $expected = Get-ExpectedFiles
  $previous = @(Get-ManifestFiles)
  $stale = @($previous | Where-Object { -not $expected.Contains($_) })
  $changed = @($expected.Keys | Where-Object {
    $path = Get-FullPath $_
    -not (Test-Path -LiteralPath $path) -or (Read-Text $path).TrimStart([char]0xFEFF) -cne $expected[$_].TrimStart([char]0xFEFF)
  })
  $manifestText = "# Files generated by .github/scripts/sync-claude.ps1. Do not edit.`n$(@($expected.Keys) -join "`n")`n"
  $manifestPath = Get-FullPath $MANIFEST
  $isManifestCurrent = (Test-Path -LiteralPath $manifestPath) -and (Read-Text $manifestPath) -ceq $manifestText

  if ($Check) {
    foreach ($item in $changed) { Write-Host "[sync-claude] out of date: $item" }
    foreach ($item in $stale) { Write-Host "[sync-claude] no longer in .github/: $item" }
    if ($changed.Count + $stale.Count -gt 0 -or -not $isManifestCurrent) {
      Write-Host "[sync-claude] FAILED. Run: powershell -File .github/scripts/sync-claude.ps1"
      exit 1
    }
    Write-Host "[sync-claude] OK ($($expected.Count) files)"
    exit 0
  }

  $clashes = @($changed | Where-Object { $previous -notcontains $_ -and (Test-Path -LiteralPath (Get-FullPath $_)) })
  if ($clashes.Count -gt 0) { throw "These files were not generated by this script and would be overwritten: $($clashes -join ', ')" }

  foreach ($item in $changed) { Write-Text $item $expected[$item] }
  foreach ($item in $stale) {
    $path = Get-FullPath $item
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }
  }
  Write-Text $MANIFEST $manifestText
  Write-Host "[sync-claude] OK: $($changed.Count) written, $($stale.Count) removed, $($expected.Count) total."
  exit 0
} catch {
  Write-Host "[sync-claude] FAILED: $($_.Exception.Message)"
  exit 1
}
