# governance-rule: blocks destructive or policy-breaking shell commands (BR-CLOUD-002, BR-AGENT-002, BR-MCP-001).
# Exit 0 = allow, exit 2 = block (Claude Code / GitHub Copilot hook contract).
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
trap { [Console]::Error.WriteLine("[governance-rule] Hook failed ($($_.Exception.GetType().Name)). Blocked."); exit 2 }
function Stop-Unreadable { [Console]::Error.WriteLine("[governance-rule] Cannot read the hook input. Blocked."); exit 2 }
$reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)
$raw = $reader.ReadToEnd()
if (-not $raw.Trim()) { Stop-Unreadable }
try { $payload = $raw | ConvertFrom-Json } catch { Stop-Unreadable }

$toolInput = $payload.tool_input
if ($toolInput -is [string]) {
  try { $toolInput = $toolInput | ConvertFrom-Json } catch { exit 0 }  # plain text, not a command
}
$command = [string]$(if ($toolInput.command) { $toolInput.command } else { $toolInput.cmd })
if (-not $command) { exit 0 }

$gitPush = '\bgit\b[^;|&\r\n]*\bpush\b[^;|&\r\n]*\s'
$rules = @(
  @{ Pattern = '\brm\s+(-[a-z]*[rf][a-z]*|--recursive|--force)\b'; Reason = 'rm -r / rm -f is blocked' },
  @{ Pattern = '\b(Remove-Item|ri|rd|rmdir|del|erase|rm)\b(?=[^;|\r\n]*\s-r(ec(urse)?)?\b)(?=[^;|\r\n]*\s-fo(rce)?\b)'; Reason = 'Remove-Item -Recurse -Force is blocked' },
  @{ Pattern = '\b(rd|rmdir)\s+/s\b'; Reason = 'rmdir /s is blocked' },
  @{ Pattern = $gitPush + '(--force|-[a-z]*f[a-z]*\b|\+\S)'; Reason = 'force push is blocked (BR-CLOUD-002)' },
  @{ Pattern = $gitPush + '\S*:(refs/heads/)?(main|master|prod\S*|release/\S*)(\s|$)'; Reason = 'direct push to a protected branch is blocked' },
  @{ Pattern = '--no-verify\b'; Reason = '--no-verify is blocked' },
  @{ Pattern = '\bgit\b[^;|&\r\n]*\breset\b[^;|&\r\n]*--hard\b'; Reason = 'git reset --hard is blocked' },
  @{ Pattern = '\bgit\b[^;|&\r\n]*\bcommit\b[^;|&\r\n]*\s--amend\b'; Reason = 'git commit --amend is blocked' },
  @{ Pattern = '\b(DROP|TRUNCATE)\s+(TABLE|DATABASE|SCHEMA)\b'; Reason = 'DROP/TRUNCATE is blocked' },
  @{ Pattern = '--dangerously-skip-permissions|\bbypassPermissions\b'; Reason = 'permission bypass is blocked (BR-AGENT-002)' },
  @{ Pattern = '\ballow-unrestricted-file-access\b'; Reason = 'unrestricted MCP file access is blocked (BR-MCP-001)' },
  @{ Pattern = '\b(curl|wget|iwr|irm|Invoke-(WebRequest|RestMethod))\b[^|]*\|\s*(sudo\s+)?(bash|sh|pwsh|powershell|iex|Invoke-Expression)\b'; Reason = 'piping a download into a shell is blocked' }
)

foreach ($rule in $rules) {
  if ($command -match $rule.Pattern) {
    [Console]::Error.WriteLine("[governance-rule] $($rule.Reason). Ask the user to run it themselves if it is really needed.")
    exit 2
  }
}
exit 0
