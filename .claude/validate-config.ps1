param(
  [string]$ClaudeDir = ".claude",
  [switch]$CheckEncoding
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
  param([string]$Message)
  $script:failures.Add($Message) | Out-Null
}

function Test-FrontmatterFile {
  param(
    [string]$Path,
    [bool]$RequireNameDescription
  )

  $lines = Get-Content -LiteralPath $Path
  if ($lines.Count -lt 3 -or $lines[0] -ne "---") {
    Add-Failure "${Path}: missing opening YAML frontmatter fence"
    return
  }

  $closingIndex = -1
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq "---") {
      $closingIndex = $i
      break
    }
  }

  if ($closingIndex -lt 0) {
    Add-Failure "${Path}: missing closing YAML frontmatter fence"
    return
  }

  if ($RequireNameDescription) {
    $frontmatter = $lines[1..($closingIndex - 1)]
    if (-not ($frontmatter | Select-String -Pattern "^name:\s+\S+" -Quiet)) {
      Add-Failure "${Path}: missing required name field"
    }
    if (-not ($frontmatter | Select-String -Pattern "^description:\s+.+" -Quiet)) {
      Add-Failure "${Path}: missing required description field"
    }
  }
}

if (-not (Test-Path -LiteralPath $ClaudeDir)) {
  Add-Failure "Claude directory not found: $ClaudeDir"
}

$skillsDir = Join-Path $ClaudeDir "skills"
if (Test-Path -LiteralPath $skillsDir) {
  $skillFiles = Get-ChildItem -LiteralPath $skillsDir -Recurse -File | Where-Object {
    $_.Name -eq "SKILL.md" -or $_.Name -eq "skill.md"
  }
  foreach ($file in $skillFiles) {
    Test-FrontmatterFile -Path $file.FullName -RequireNameDescription $true
  }
}

$agentsDir = Join-Path $ClaudeDir "agents"
if (Test-Path -LiteralPath $agentsDir) {
  $agentFiles = Get-ChildItem -LiteralPath $agentsDir -File -Filter "*.md"
  foreach ($file in $agentFiles) {
    Test-FrontmatterFile -Path $file.FullName -RequireNameDescription $true
  }
}

if ($CheckEncoding) {
  $markdownFiles = Get-ChildItem -LiteralPath $ClaudeDir -Recurse -File | Where-Object {
    $_.Extension -eq ".md" -and
    $_.FullName -notmatch "\\scripts\\" -and
    $_.FullName -notmatch "\\canvas-fonts\\"
  }
  foreach ($file in $markdownFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw
    if ($null -ne $content -and ($content.Contains([char]0x00E2) -or $content.Contains([char]0x00F0) -or $content.Contains([char]0x00C3) -or $content.Contains([char]0x00C4))) {
      Add-Failure "$($file.FullName): possible mojibake or encoding artifacts"
    }
  }
}

if ($failures.Count -gt 0) {
  Write-Host "Claude config validation failed:" -ForegroundColor Red
  foreach ($failure in $failures) {
    Write-Host " - $failure"
  }
  exit 1
}

Write-Host "Claude config validation passed." -ForegroundColor Green
