[CmdletBinding()]
param(
  [ValidateSet("Warn", "Strict")]
  [string]$Mode = "Warn"
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]

function Write-Info {
  param([string]$Message)
  Write-Host "[governance] $Message"
}

function Add-Failure {
  param([string]$Message)
  $failures.Add($Message) | Out-Null
  Write-Warning "[governance] $Message"
}

function Invoke-Step {
  param(
    [string]$Name,
    [scriptblock]$Action
  )

  Write-Info "Running: $Name"
  try {
    & $Action
    Write-Info "OK: $Name"
  } catch {
    Add-Failure "$Name failed: $($_.Exception.Message)"
  }
}

function Invoke-External {
  param(
    [string]$Name,
    [string]$Command,
    [string[]]$Arguments
  )

  Write-Info "Running: $Name"
  & $Command @Arguments
  if ($LASTEXITCODE -ne 0) {
    Add-Failure "$Name exited with code $LASTEXITCODE"
  } else {
    Write-Info "OK: $Name"
  }
}

# Strict mode: check shell env var OR git config key (ai-governance.strict)
if ($env:AI_GOVERNANCE_STRICT -match "^(1|true|yes)$") {
  $Mode = "Strict"
} else {
  $gitConfigStrict = git config --local --get "ai-governance.strict" 2>$null
  if ($gitConfigStrict -match "^(1|true|yes)$") {
    $Mode = "Strict"
  }
}

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) {
  Add-Failure "Cannot resolve git repository root."
} else {
  Set-Location $repoRoot
}

Write-Info "Local pre-push governance check started in $Mode mode."

$hasDotnet = [bool](
  Get-ChildItem -Recurse -File -Include *.sln,*.csproj -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch "[\\/](bin|obj)[\\/]" } |
    Select-Object -First 1
)
$hasPackage = Test-Path ".ai/core-instructions.md"

if ($hasPackage) {
  Invoke-Step "Validate package required files" {
    $requiredFiles = @(
      ".ai/core-instructions.md",
      ".ai/governance/blocked-rules.md",
      ".ai/skills/planning-governance/references/workflow-playbook.md",
      ".ai/instructions/banking-grade-engineering.instructions.md",
      ".ai/skills/system-analysis/references/codebase-analysis-playbook.md",
      ".ai/governance/azure-devops-mcp-playbook.md",
      ".ai/skills/deep-research-governance/references/deep-research-playbook.md",
      ".ai/skills/implement/SKILL.md",
      ".ai/hooks/approved-rule.ps1",
      ".ai/hooks/governance-rule.ps1",
      ".ai/hooks/secret-rule.ps1",
      ".ai/scripts/secret-patterns.ps1",
      ".ai/settings.json",
      ".ai/docs/system-overview.md",
      ".ai/docs/project-docs-base.md",
      ".ai/docs/project-changelog.md",
      ".ai/docs/feature-delivery-log.md"
    )

    foreach ($file in $requiredFiles) {
      if (-not (Test-Path $file)) {
        throw "Missing required package file: $file"
      }
    }
  }

  Invoke-Step "Validate skill folders" {
    if (-not (Test-Path ".ai/skills")) {
      throw "Missing .ai/skills directory."
    }

    foreach ($skill in Get-ChildItem ".ai/skills" -Directory) {
      $skillFile = Join-Path $skill.FullName "SKILL.md"
      if (-not (Test-Path $skillFile)) {
        throw "Missing SKILL.md in $($skill.FullName)"
      }
    }
  }

  Invoke-Step "Validate YAML frontmatter" {
    $frontmatterFiles = Get-ChildItem ".ai" -Recurse -File -Include *.instructions.md,*.agent.md,SKILL.md
    foreach ($file in $frontmatterFiles) {
      $firstLine = Get-Content $file.FullName -TotalCount 1
      if ($firstLine -ne "---") {
        throw "Missing YAML frontmatter in $($file.FullName)"
      }
    }
  }

  # A project may install one assistant only; each installed copy must match the source.
  if ((Test-Path ".github/.sync-manifest") -or (Test-Path ".claude/.sync-manifest")) {
    $engine = (Get-Process -Id $PID).Path
    Invoke-External "Assistant copies match .ai" $engine @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", ".ai/scripts/sync-ai.ps1", "-Check")
  } else {
    Add-Failure "No generated assistant folder found. Run .ai/scripts/sync-ai.ps1."
  }
} else {
  Write-Info "No package detected. Skipping package validation."
}

Invoke-Step "Scan for likely secrets" {
  . (Join-Path $PSScriptRoot "secret-patterns.ps1")
  $patterns = @($SECRET_PATTERNS | ForEach-Object { $_.Pattern }) + @(
    "(?i)(password|passwd|pwd|secret|token|api[_-]?key|client[_-]?secret)\s*[:=]\s*[""'][^""'\s]{12,}[""']"
  )

  $files = Get-ChildItem -Recurse -File -Force |
    Where-Object {
      $_.FullName -notmatch "[\\/]\.git[\\/]" -and
      $_.FullName -notmatch "[\\/](bin|obj|node_modules|dist|coverage)[\\/]" -and
      $_.FullName -notmatch "[\\/]scripts[\\/]tests[\\/]"  # test files intentionally contain secret-pattern test data
    }

  foreach ($pattern in $patterns) {
    $matches = $files | Select-String -Pattern $pattern -CaseSensitive -ErrorAction SilentlyContinue
    foreach ($match in $matches) {
      Add-Failure "$($match.Path):$($match.LineNumber): potential secret pattern"
    }
  }
}

Invoke-Step "Scan for banking .NET policy violations" {
  $blockedRulesPath = ".ai/governance/blocked-rules.md"
  if (-not (Test-Path $blockedRulesPath)) {
    throw "Missing blocked rules source: $blockedRulesPath"
  }

  $scanRules = New-Object System.Collections.Generic.List[object]
  $inScanBlock = $false

  foreach ($line in Get-Content $blockedRulesPath) {
    $trimmed = $line.Trim()

    if ($trimmed -eq '```blocked-scan') {
      $inScanBlock = $true
      continue
    }

    if ($inScanBlock -and $trimmed -eq '```') {
      $inScanBlock = $false
      continue
    }

    if (-not $inScanBlock -or [string]::IsNullOrWhiteSpace($line)) {
      continue
    }

    $parts = $line -split "`t", 4
    if ($parts.Count -ne 4) {
      throw "Invalid blocked scan rule format in ${blockedRulesPath}: $line"
    }

    $scanRules.Add([pscustomobject]@{
      Id = $parts[0]
      Globs = $parts[1]
      Pattern = $parts[2]
      Message = $parts[3]
    }) | Out-Null
  }

  if ($scanRules.Count -eq 0) {
    throw "No blocked scan rules found in $blockedRulesPath"
  }

  $policyTargets = Get-ChildItem -Recurse -File -Force -Include *.cs,*.csproj,*.props,*.targets,*.json,*.jsonc,*.yml,*.yaml,*.agent.md,*.instructions.md,SKILL.md,*.ps1,*.sh,*.py,*.js,*.ts |
    Where-Object {
      $_.FullName -notmatch "[\\/]\.git[\\/]" -and
      $_.FullName -notmatch "[\\/](bin|obj|node_modules|dist|coverage|\.artifacts)[\\/]" -and
      $_.FullName -notmatch "[\\/]scripts[\\/]tests[\\/]"  # test files intentionally contain blocked patterns as test data
    }

  foreach ($rule in $scanRules) {
    $globs = @($rule.Globs -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $targetFiles = foreach ($file in $policyTargets) {
      foreach ($glob in $globs) {
        if ($glob -eq "*" -or $file.Name -like $glob) {
          $file
          break
        }
      }
    }

    $matches = $targetFiles | Select-String -Pattern $rule.Pattern -ErrorAction SilentlyContinue
    foreach ($match in $matches) {
      Add-Failure "$($match.Path):$($match.LineNumber): $($rule.Id): $($rule.Message)"
    }
  }
}

if ($hasDotnet) {
  $dotnet = Get-Command dotnet -ErrorAction SilentlyContinue
  if (-not $dotnet) {
    Add-Failure ".NET project detected, but dotnet CLI is not available. Skipping restore/build/test/audit."
  } else {
    $solution = Get-ChildItem -Recurse -File -Filter *.sln | Sort-Object FullName | Select-Object -First 1
    $projects = @(Get-ChildItem -Recurse -File -Filter *.csproj | Where-Object { $_.FullName -notmatch "[\\/](bin|obj)[\\/]" } | Sort-Object FullName)

    if ($solution) {
      $target = $solution.FullName
    } elseif ($projects.Count -gt 0) {
      $target = $projects[0].FullName
    } else {
      $target = $null
    }

    if ($target) {
      Invoke-External "dotnet restore" "dotnet" @("restore", $target)
      Invoke-External "dotnet build" "dotnet" @("build", $target, "--configuration", "Release", "--no-restore")
      Invoke-External "dotnet format verify" "dotnet" @("format", $target, "--verify-no-changes", "--no-restore")

      $testProjects = @($projects | Where-Object { $_.FullName -match "(?i)(test|tests)" })
      if ($testProjects.Count -eq 0) {
        Write-Info "No .NET test projects detected."
      } else {
        foreach ($testProject in $testProjects) {
          Invoke-External "dotnet test $($testProject.Name)" "dotnet" @("test", $testProject.FullName, "--configuration", "Release", "--no-build")
        }
      }

      Invoke-External "dotnet dependency vulnerability audit" "dotnet" @("list", $target, "package", "--vulnerable", "--include-transitive")
    } else {
      Add-Failure ".NET files were detected, but no solution/project target was found."
    }
  }
} else {
  Write-Info "No .NET application code detected. .NET build/test/lint/audit checks are not applicable."
}

Write-Host ""
if ($failures.Count -eq 0) {
  Write-Host "[governance] Pre-push governance check passed."
  exit 0
}

Write-Warning "[governance] Pre-push governance check found $($failures.Count) warning(s):"
foreach ($failure in $failures) {
  Write-Warning " - $failure"
}

if ($Mode -eq "Strict") {
  Write-Error "[governance] Strict mode is enabled. Blocking push."
  exit 1
}

Write-Warning "[governance] Warning mode is enabled. Push is allowed, but review the warnings before pushing regulated code."
exit 0
