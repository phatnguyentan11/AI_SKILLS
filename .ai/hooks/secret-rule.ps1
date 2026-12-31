# secret-rule: blocks tool calls whose input contains a likely secret or card number, and calls that read
# a secret file: .env, private keys, ~/.ssh, ~/.aws (BR-LOG-002, BR-MCP-003). A failure of this script blocks.
# Never prints the matched value. Exit 0 = allow, exit 2 = block (Claude Code / GitHub Copilot hook contract).
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
trap { [Console]::Error.WriteLine("[secret-rule] Hook failed ($($_.Exception.GetType().Name)). Blocked."); exit 2 }
. (Join-Path $PSScriptRoot "../scripts/secret-patterns.ps1")
$IGNORED_FIELDS = @("old_string", "oldString", "old_str")  # text being removed

$PATH_FIELDS = @("file_path", "filePath", "path", "paths", "notebook_path", "glob", "uri", "includePattern", "files", "filePaths")
$READERS = 'cat|type|gc|Get-Content|bat|head|tail|less|more|nl|tac|strings|xxd|od|hexdump|base64|certutil|openssl|source|\.|cp|copy|Copy-Item|mv|move|Move-Item|scp|curl|Import-Csv|git(\s+(-[Cc]\s+\S+|--?[\w-]+(=\S+)?))*\s+(show|diff|blame)'
$SEARCHERS = 'grep|egrep|rg|sed|awk|findstr|jq|Select-String|sls'
# A command starts a line, follows a separator, bracket, quote or "=", or stands behind a wrapper.
$COMMAND_START = '(^|[\r\n;&|({`"''=])[ \t]*((sudo|xargs|time|env|nohup|timeout|command|do|then|if|while|!|\w+=[^\s"'']*)[ \t]+(-?\w+[ \t]+){0,2}?){0,4}'
$READ_COMMAND = [regex]"(?i)$COMMAND_START(?:(?<read>$READERS)|(?<search>$SEARCHERS))(\.exe)?[ \t]+(?<args>[^\r\n]*)"
# Parts between separators; a separator inside quotes does not split.
$COMMAND_PART = [regex]'(?>"(?:[^"\\]|\\.)*"|''[^'']*''|[^;&|\r\n"'']+|["''])+'

function Test-SecretPath {
  param([string]$Path)
  $normal = $Path.Trim() -replace '\\', '/'
  if ($normal -match '(^|/)\.(ssh|aws)(/|$)') { return $true }
  $leaf = ($normal -split '[/:]')[-1]
  if ($leaf -match '^\.env($|[.*?\[])' -and $leaf -ne '.env.example') { return $true }
  return $leaf -match '^[^\s]+\.(pem|key|pfx|p12)$' -or $leaf -match '^id_(rsa|dsa|ecdsa|ed25519)$'
}

function Get-PathValues {
  param($Node, [bool]$IsPath = $false)
  if ($null -eq $Node) { return }
  if ($Node -is [string]) { if ($IsPath) { $Node }; return }
  if ($Node -is [System.Collections.IEnumerable]) { foreach ($item in $Node) { Get-PathValues $item $IsPath }; return }
  if ($Node -isnot [System.Management.Automation.PSCustomObject]) { return }
  foreach ($prop in $Node.PSObject.Properties) { Get-PathValues $prop.Value ($PATH_FIELDS -contains $prop.Name) }
}

# File arguments of a search: the expression itself is not a file.
function Get-SearchedFiles {
  param([string[]]$Tokens)
  $hasExpression = $Tokens -match '^(-e|--regexp|-Pattern)$'
  for ($i = 0; $i -lt $Tokens.Count; $i++) {
    $token = $Tokens[$i]
    if ($token -match '^(-e|--regexp|-Pattern)$') { $i++; continue }
    if ($token -match '^-(Path|LiteralPath)$') { $i++; if ($i -lt $Tokens.Count) { $Tokens[$i] }; continue }
    if ($token.StartsWith('-') -and $token -ne '-') { continue }
    if (-not $hasExpression) { if ($token -notmatch '^\d+$') { $hasExpression = $true }; continue }
    $token
  }
}

# Only commands that read are checked, so naming a secret file (for example in .gitignore) stays possible.
function Test-ReadsSecret {
  param([string]$Command)
  if ($Command -match '\bgit\b') {
    # A commit message is text, unless the shell expands a command inside it.
    $Command = [regex]::Replace($Command, '(?s)(-F\s+-\s*|-m\s+"\$\(cat\s+)<<-?[ \t]*["''](\w+)["''].*?\n\s*\2\b', '-F x ')
    $Command = [regex]::Replace($Command, '(?<=\s)(-[a-z]*m|--message)(=|\s+)("(?:[^"\\]|\\.)*"|''[^'']*'')', { param($m) if ($m.Value -match '\$\(|`') { $m.Value } else { '-m x' } })
  }
  foreach ($m in [regex]::Matches($Command, '<[ \t]*["'']?([^\s"''<>]+)|ReadAll\w*\(\s*["'']([^"'']+)')) {
    if (Test-SecretPath ($m.Groups[1].Value + $m.Groups[2].Value)) { return $true }
  }
  foreach ($part in $COMMAND_PART.Matches($Command)) {
    for ($verb = $READ_COMMAND.Match($part.Value); $verb.Success; $verb = $READ_COMMAND.Match($part.Value, $verb.Groups['args'].Index)) {
      $arguments = $verb.Groups['args'].Value
      if ($verb.Groups['search'].Success) {
        $tokens = @([regex]::Matches($arguments, '"[^"]*"|''[^'']*''|[^\s"'']+') | ForEach-Object { $_.Value.Trim('"', "'") })
        $files = @(Get-SearchedFiles $tokens)
      } else {
        if ($verb.Groups['read'].Value -eq 'openssl') { $arguments = $arguments -replace '-(keyout|out)\s+\S+', '' }
        $files = @($arguments -split '[\s"''()=,>@]+' | Where-Object { $_ })
        # Creating .env from the example is the normal project setup.
        if ($verb.Groups['read'].Value -match '^(cp|copy|Copy-Item|mv|move|Move-Item)$') {
          $operands = @($files | Where-Object { -not $_.StartsWith('-') })
          if ($operands.Count -eq 2 -and ($operands[0] -split '[/\\]')[-1] -eq '.env.example') { continue }
        }
      }
      foreach ($file in $files) { if (Test-SecretPath $file) { return $true } }
    }
  }
  return $false
}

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

function Stop-WithReason {
  param([string]$Reason)
  [Console]::Error.WriteLine("[secret-rule] $Reason")
  exit 2
}

function Stop-WithBlock {
  param([string]$Kind)
  Stop-WithReason "Possible $Kind in the tool input. Use an environment variable, a key vault reference or synthetic data."
}

$reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)
$raw = $reader.ReadToEnd()
if (-not $raw.Trim()) { Stop-WithReason "The hook input is empty." }
try { $payload = $raw | ConvertFrom-Json } catch { Stop-WithReason "Cannot read the hook input." }
$toolInput = $payload.tool_input
if ($toolInput -is [string]) {
  try { $toolInput = $toolInput | ConvertFrom-Json } catch { Write-Verbose "tool_input is plain text" }
}

$isWrite = [string]$payload.tool_name -match '(?i)^(Edit|Write|MultiEdit|NotebookEdit|create.*|insert.*|str_replace.*|replace_.*|multi_replace.*|apply_patch|edit.*)$' -and $toolInput.command -ne "view"
$command = [string]$(if ($toolInput.command) { $toolInput.command } else { $toolInput.cmd })
$readsSecret = (-not $isWrite -and @(Get-PathValues $toolInput | Where-Object { Test-SecretPath $_ }).Count -gt 0) -or ($command -and (Test-ReadsSecret $command))
if ($readsSecret) { Stop-WithReason "Reading secret files (.env, private keys, .ssh, .aws) is blocked. Ask the user for the setting names; .env.example is readable." }

$text = @(Get-Strings $toolInput) -join "`n"
if (-not $text) { exit 0 }

$patterns = $SECRET_PATTERNS + @(
  @{ Pattern = '(?i)(password|passwd|pwd|secret|token|api[_-]?key)["'']?\s*[:=]\s*["''](?![$<{%]|KEY[-_]VAULT|ENV_)[^"''\s]{8,}["'']'; Kind = 'inline credential' }
)
foreach ($p in $patterns) {
  if ($text -cmatch $p.Pattern) { Stop-WithBlock $p.Kind }
}

foreach ($m in [regex]::Matches($text, '(?<![\d.])(\d{16}|3[4678]\d{13})(?![\d.]\d|\d)')) {
  if (Test-Luhn $m.Value) { Stop-WithBlock "card number" }
}
exit 0
