# Shared helpers for the plain PowerShell tests in this folder. Dot-source it.
$script:passed = 0
$script:failed = 0
$script:tempDirs = New-Object System.Collections.Generic.List[string]
$script:engine = if (Get-Command pwsh -ErrorAction SilentlyContinue) { "pwsh" } else { "powershell" }

function New-TestDir {
  $dir = Join-Path ([IO.Path]::GetTempPath()) "ai-governance-test-$([guid]::NewGuid().ToString('N'))"
  $null = New-Item -ItemType Directory -Path $dir -Force
  $script:tempDirs.Add($dir)
  return $dir
}

function Write-TestFile {
  param([string]$Root, [string]$RelativePath, [string]$Content)
  $path = Join-Path $Root $RelativePath
  $null = New-Item -ItemType Directory -Path (Split-Path $path) -Force
  [IO.File]::WriteAllText($path, ($Content -replace "`r`n", "`n"), (New-Object Text.UTF8Encoding($false)))
}

function Invoke-TestScript {
  param([string]$Script, [string[]]$Arguments = @())
  $previous = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $output = & $script:engine -NoProfile -ExecutionPolicy Bypass -File $Script @Arguments 2>&1 | Out-String
  $ErrorActionPreference = $previous
  return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = $output }
}

function Assert-That {
  param([bool]$Condition, [string]$Label, [string]$Detail = "")
  if ($Condition) { $script:passed++; Write-Host "[PASS] $Label"; return }
  $script:failed++
  Write-Host "[FAIL] $Label $Detail"
}

function Complete-Tests {
  # Only folders created by New-TestDir are removed.
  foreach ($dir in $script:tempDirs) { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue }
  Write-Host "`n$($script:passed)/$($script:passed + $script:failed) passed."
  if ($script:failed -gt 0) { exit 1 }
  exit 0
}
