# PreToolUse hook: scan tool_input for likely secrets.
# Exit 0 = allow, exit 2 = block.
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Returns $true if the digit string passes the Luhn (mod-10) check.
# Used to distinguish real PANs from order IDs, phone numbers, etc.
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

$rawInput = [Console]::In.ReadToEnd()
if (-not $rawInput) { exit 0 }

try { $obj = $rawInput | ConvertFrom-Json -ErrorAction Stop } catch { exit 0 }

# Helper: extract all strings from a PSObject or primitive
function Get-Strings {
  param($value)
  $out = ""
  if ($value -is [string]) { return $value }
  if ($value -is [System.Object[]]) {
    foreach ($item in $value) { $out += "`n" + (Get-Strings $item) }
    return $out
  }
  if ($value -and $value.PSObject) {
    foreach ($prop in $value.PSObject.Properties) {
      $out += "`n" + (Get-Strings $prop.Value)
    }
    return $out
  }
  return $out
}

# Scan tool_input (what was sent to the tool — file content, commands, diffs)
$haystack = ""
if ($obj.tool_input) {
  $haystack += Get-Strings $obj.tool_input
}

# Scan tool_result (PostToolUse: tool output — command stdout, API responses, read content)
# tool_result can be a string, an object with .text/.output, or an array of content blocks
if ($obj.tool_result) {
  $haystack += Get-Strings $obj.tool_result
}

if (-not $haystack.Trim()) { exit 0 }

# Credential pattern stored separately to avoid single-quote escaping issues
$credPattern = '(?i)(password|passwd|pwd|secret|token|api[_-]?key|client[_-]?secret)' `
             + '\s*[:=]\s*["' + "'" + '][^"' + "'" + '\s$%<{#][^"' + "'" + '\s]{7,}["' + "'" + ']'

$patterns = @(
  @{ p = '-----BEGIN (RSA|DSA|EC|OPENSSH|PRIVATE) KEY-----'; m = 'private key material' },
  @{ p = 'gh[pousr]_[A-Za-z0-9_]{30,}'; m = 'GitHub token' },
  @{ p = 'AKIA[0-9A-Z]{16}'; m = 'AWS access key id' },
  @{ p = 'xox[baprs]-[A-Za-z0-9-]{10,}'; m = 'Slack token' },
  @{ p = $credPattern; m = 'inline credential' }
)

foreach ($r in $patterns) {
  if ($haystack -match $r.p) {
    $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
    $report = @{ decision = "block"; reason = $r.m; rule = "secret-scan"; run_id = $runId } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    exit 2
  }
}

# 16-digit PAN check (Visa, Mastercard, Discover) — Luhn-validated to reduce false positives on order IDs, phone numbers.
foreach ($m in [regex]::Matches($haystack, '\b(\d{16})\b')) {
  if (Test-LuhnNumber $m.Groups[1].Value) {
    $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
    $report = @{ decision = "block"; reason = "Luhn-valid 16-digit card number detected (BR-LOG-002)"; rule = "secret-scan"; run_id = $runId } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    exit 2
  }
}

# 15-digit PAN check (American Express prefix 34/37, Diners Club prefix 36/38) — Luhn-validated.
foreach ($m in [regex]::Matches($haystack, '\b(3[4678]\d{13})\b')) {
  if (Test-LuhnNumber $m.Groups[1].Value) {
    $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
    $report = @{ decision = "block"; reason = "Luhn-valid 15-digit card number detected (Amex/Diners, BR-LOG-002)"; rule = "secret-scan"; run_id = $runId } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    exit 2
  }
}

exit 0
