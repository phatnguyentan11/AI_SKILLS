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
  $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
  $report = @{ decision = ($(if ($strict) { "block" } else { "warn" })); reason = ($problems -join ' | '); rule = "post-tool-use-lint"; run_id = $runId } | ConvertTo-Json -Compress
  [Console]::Error.WriteLine($report)
  if ($strict) { exit 2 }
}

# --- Secret scan on written file content (always blocking, independent of POST_LINT_STRICT) ---
# Catches secrets the LLM generates at write-time — before pre-push scan fires.
# Activate POST_LINT_STRICT=1 to also make lint checks above blocking.
function Test-LuhnNumber {
  param([string]$n)
  $digits = $n.ToCharArray() | ForEach-Object { [int]::Parse($_) }
  [Array]::Reverse($digits)
  $sum = 0
  for ($i = 0; $i -lt $digits.Length; $i++) {
    if ($i % 2 -eq 1) { $d = $digits[$i] * 2; if ($d -gt 9) { $d -= 9 }; $sum += $d }
    else { $sum += $digits[$i] }
  }
  return ($sum % 10 -eq 0)
}

$binaryExts = @('.png','.jpg','.jpeg','.gif','.webp','.ico','.pdf','.zip','.exe','.dll','.bin','.wasm')
if ($file -and (Test-Path $file) -and ($binaryExts -notcontains $ext)) {
  $fileInfo = Get-Item $file -ErrorAction SilentlyContinue
  if ($fileInfo -and $fileInfo.Length -lt 524288) {
    $content = Get-Content $file -Raw -ErrorAction SilentlyContinue
    if ($content) {
      $secretPatterns = @(
        @{ p = '-----BEGIN (RSA|DSA|EC|OPENSSH|PRIVATE) KEY-----'; m = 'private key material in written file' },
        @{ p = 'gh[pousr]_[A-Za-z0-9_]{30,}'; m = 'GitHub token in written file' },
        @{ p = 'AKIA[0-9A-Z]{16}'; m = 'AWS access key id in written file' },
        @{ p = 'xox[baprs]-[A-Za-z0-9-]{10,}'; m = 'Slack token in written file' },
        @{ p = '(?i)(password|passwd|pwd|secret|token|api[_-]?key|client[_-]?secret)\s*[:=]\s*[''"][^''"\s]{12,}[''"]'; m = 'inline credential in written file' }
      )
      foreach ($sp in $secretPatterns) {
        if ($content -match $sp.p) {
          $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
          $report = @{ decision = "block"; reason = $sp.m; rule = "secret-scan-on-write"; run_id = $runId } | ConvertTo-Json -Compress
          [Console]::Error.WriteLine($report)
          exit 2
        }
      }
      foreach ($m in [regex]::Matches($content, '\b(\d{16})\b')) {
        if (Test-LuhnNumber $m.Groups[1].Value) {
          $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
          $report = @{ decision = "block"; reason = "Luhn-valid 16-digit card number in written file (BR-LOG-002)"; rule = "secret-scan-on-write"; run_id = $runId } | ConvertTo-Json -Compress
          [Console]::Error.WriteLine($report)
          exit 2
        }
      }
    }
  }
}

exit 0
