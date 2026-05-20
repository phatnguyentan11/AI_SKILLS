# PostToolUse hook: run quick lint/format if Edit/Write touched code.
# Non-blocking by default (exit 0 with warning); set $env:POST_LINT_STRICT=1 for blocking.
[CmdletBinding()]
param()

$ErrorActionPreference = "SilentlyContinue"
$input = [Console]::In.ReadToEnd()
if (-not $input) { exit 0 }
try { $obj = $input | ConvertFrom-Json } catch { exit 0 }

$file = $null
if ($obj.tool_input.file_path)   { $file = [string]$obj.tool_input.file_path }
elseif ($obj.tool_input.filePath){ $file = [string]$obj.tool_input.filePath }
if (-not $file -or -not (Test-Path $file)) { exit 0 }

$ext = [System.IO.Path]::GetExtension($file).ToLowerInvariant()
$strict = ($env:POST_LINT_STRICT -match "^(1|true|yes)$")
$problems = @()

switch -Regex ($ext) {
  '\.cs$' {
    if (Get-Command dotnet -ErrorAction SilentlyContinue) {
      $out = & dotnet format $file --verify-no-changes --no-restore 2>&1
      if ($LASTEXITCODE -ne 0) { $problems += "dotnet format: $($out -join ' ')" }
    }
  }
  '\.(ts|tsx|js|jsx)$' {
    if (Get-Command npx -ErrorAction SilentlyContinue -and (Test-Path "package.json")) {
      $out = & npx --no-install eslint $file 2>&1
      if ($LASTEXITCODE -ne 0) { $problems += "eslint: $($out -join ' ')" }
    }
  }
  '\.(ps1|psm1)$' {
    if (Get-Module -ListAvailable PSScriptAnalyzer) {
      $out = Invoke-ScriptAnalyzer -Path $file -Severity Error
      if ($out) { $problems += "PSScriptAnalyzer: $($out.Count) error(s)" }
    }
  }
}

if ($problems.Count -gt 0) {
  $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = ($problems -join ' | '); rule = "post-tool-use-lint" } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  if ($strict) { exit 2 }
}
exit 0
