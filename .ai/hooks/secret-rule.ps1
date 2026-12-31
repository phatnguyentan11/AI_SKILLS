# secret-rule: blocks tool calls whose input contains a likely secret or card number (BR-LOG-002, BR-MCP-003).
# Never prints the matched value. Exit 0 = allow, exit 2 = block (Claude Code / GitHub Copilot hook contract).
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$IGNORED_FIELDS = @("old_string", "oldString", "old_str")  # text being removed

function Get-Strings {
  param($Node)
  if ($null -eq $Node) { return }
  if ($Node -is [string]) { $Node; return }
  if ($Node -is [System.Collections.IEnumerable]) { foreach ($item in $Node) { Get-Strings $item }; return }
  if ($Node -isnot [System.Management.Automation.PSCustomObject]) { return }
  foreach ($prop in $Node.PSObject.Properties) {
    if ($IGNORED_FIELDS -notcontains $prop.Name) { Get-Strings $prop.Value }
  }
}

function Test-Luhn {
  param([string]$Digits)
  $sum = 0
  for ($i = 0; $i -lt $Digits.Length; $i++) {
    $digit = [int][string]$Digits[$Digits.Length - 1 - $i]
    if ($i % 2 -eq 1) { $digit *= 2; if ($digit -gt 9) { $digit -= 9 } }
    $sum += $digit
  }
  return ($sum % 10) -eq 0
}

function Stop-WithBlock {
  param([string]$Kind)
  [Console]::Error.WriteLine("[secret-rule] Possible $Kind in the tool input. Use an environment variable, a key vault reference or synthetic data.")
  exit 2
}

$reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)
$raw = $reader.ReadToEnd()
if (-not $raw.Trim()) { exit 0 }
try { $text = @(Get-Strings ($raw | ConvertFrom-Json).tool_input) -join "`n" } catch { $text = $raw }
if (-not $text) { exit 0 }

$patterns = @(
  @{ Pattern = '-----BEGIN ([A-Z]+ )*PRIVATE KEY-----'; Kind = 'private key' },
  @{ Pattern = '\bgh[pousr]_[A-Za-z0-9_]{30,}'; Kind = 'GitHub token' },
  @{ Pattern = '\bAKIA[0-9A-Z]{16}\b'; Kind = 'AWS access key' },
  @{ Pattern = '\bxox[baprs]-[A-Za-z0-9-]{10,}'; Kind = 'Slack token' },
  @{ Pattern = '(?i)(password|passwd|pwd|secret|token|api[_-]?key)["'']?\s*[:=]\s*["''](?![$<{%]|KEY[-_]VAULT|ENV_)[^"''\s]{8,}["'']'; Kind = 'inline credential' }
)
foreach ($p in $patterns) {
  if ($text -cmatch $p.Pattern) { Stop-WithBlock $p.Kind }
}

foreach ($m in [regex]::Matches($text, '(?<![\d.])(\d{16}|3[4678]\d{13})(?![\d.]\d|\d)')) {
  if (Test-Luhn $m.Value) { Stop-WithBlock "card number" }
}
exit 0
