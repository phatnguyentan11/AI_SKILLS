# Lint .github/skills/*/SKILL.md, .github/agents/*.agent.md, .github/prompts/*.prompt.md
# - YAML frontmatter present
# - name: lowercase-hyphen, <=64 chars, not containing forbidden tokens
# - description: <=1024 chars, present
# - body length (approx tokens) <= 5000 tokens (chars/4) for SKILL.md
[CmdletBinding()]
param(
  [string]$Path = ".github",
  [switch]$WarningOnly
)

$ErrorActionPreference = "Stop"
$problems = New-Object System.Collections.Generic.List[string]

function Add-Problem { param([string]$m) $problems.Add($m) | Out-Null }

$files = Get-ChildItem -Path $Path -Recurse -File -Include SKILL.md,*.agent.md,*.prompt.md,*.instructions.md `
  | Where-Object { $_.FullName -notmatch "[\\/]\.git[\\/]" }

foreach ($file in $files) {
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
    $desc = $descMatch.Groups["v"].Value.Trim('"',"'")
    if ($desc.Length -gt 1024) { Add-Problem "$($file.FullName): description length $($desc.Length) > 1024" }
  }

  # body size for SKILL.md
  if ($file.Name -eq "SKILL.md") {
    $approxTokens = [int]($body.Length / 4)
    if ($approxTokens -gt 5000) {
      Add-Problem "$($file.FullName): body approx $approxTokens tokens > 5000; move content into reference/"
    }
  }

  # agent permissionMode bypass check
  if ($file.Name -like "*.agent.md") {
    if ($fm -match "(?i)permissionMode\s*:\s*bypassPermissions") {
      Add-Problem "$($file.FullName): permissionMode bypassPermissions is forbidden (BR-AGENT-001)"
    }
  }
}

if ($problems.Count -eq 0) {
  Write-Host "[lint-skills] OK ($($files.Count) files)"
  exit 0
}

Write-Warning "[lint-skills] $($problems.Count) problem(s):"
foreach ($p in $problems) { Write-Warning " - $p" }

if ($WarningOnly) { exit 0 } else { exit 1 }
