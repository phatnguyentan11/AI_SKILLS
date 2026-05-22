# PreToolUse hook: scan tool_input for likely secrets.
# Exit 0 = allow, exit 2 = block.
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$input = [Console]::In.ReadToEnd()
if (-not $input) { exit 0 }

try { $obj = $input | ConvertFrom-Json -ErrorAction Stop } catch { exit 0 }

# Concatenate all string-ish tool_input fields
$haystack = ""
if ($obj.tool_input) {
  foreach ($prop in $obj.tool_input.PSObject.Properties) {
    if ($prop.Value -is [string]) { $haystack += "`n" + $prop.Value }
  }
}
if (-not $haystack) { exit 0 }

$patterns = @(
  @{ p = '-----BEGIN (RSA|DSA|EC|OPENSSH|PRIVATE) KEY-----'; m = 'private key material' },
  @{ p = 'gh[pousr]_[A-Za-z0-9_]{30,}'; m = 'GitHub token' },
  @{ p = 'AKIA[0-9A-Z]{16}'; m = 'AWS access key id' },
  @{ p = 'xox[baprs]-[A-Za-z0-9-]{10,}'; m = 'Slack token' },
  @{ p = '(?i)(password|passwd|pwd|secret|token|api[_-]?key|client[_-]?secret)\s*[:=]\s*[''"][^''"\s]{12,}[''"]'; m = 'inline credential' },
  @{ p = '\b\d{16}\b'; m = '16-digit card-like number (BR-LOG-002)' }
)

foreach ($r in $patterns) {
  if ($haystack -match $r.p) {
    $report = @{ decision = "block"; reason = $r.m; rule = "secret-scan" } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    exit 2
  }
}

exit 0
[A-Z ]*PRIVATE