# PreToolUse hook: validate a tool_input JSON from stdin against destructive-command rules.
# Exit 0 = allow, exit 2 = block (Claude Code / Copilot agent contract).
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$rawInput = [Console]::In.ReadToEnd()
if (-not $rawInput) { exit 0 }

try {
  $obj = $rawInput | ConvertFrom-Json -ErrorAction Stop
} catch {
  # Not JSON, allow (other tools have other shapes)
  exit 0
}

$cmd = ""
if ($obj.tool_input) {
  if ($obj.tool_input.command) { $cmd = [string]$obj.tool_input.command }
  elseif ($obj.tool_input.cmd) { $cmd = [string]$obj.tool_input.cmd }
}

if (-not $cmd) { exit 0 }

$blocked = @(
  @{ p = '(?i)\brm\s+(-[rRfF]+|--recursive|--force)'; msg = 'rm -rf is blocked' },
  @{ p = '(?i)\bgit\s+push\s+(--force|-f\b|--no-verify)'; msg = 'destructive git push flag (BR-CLOUD-002)' },
  @{ p = '(?i)--no-verify\b'; msg = '--no-verify is blocked' },
  @{ p = '(?i)\bgit\s+reset\s+--hard\b'; msg = 'git reset --hard is blocked without explicit approval' },
  @{ p = '(?i)\b(DROP|TRUNCATE)\s+(TABLE|DATABASE|SCHEMA)\b'; msg = 'DDL DROP/TRUNCATE blocked without approval' },
  @{ p = '(?i)--dangerously-skip-permissions'; msg = 'dangerously-skip-permissions blocked (BR-AGENT-002)' },
  @{ p = '(?i)\ballow-unrestricted-file-access\b'; msg = 'unrestricted file access blocked (BR-MCP-001)' },
  @{ p = '(?i)\bcurl\s+[^|]+\|\s*(bash|sh|pwsh|powershell)\b'; msg = 'curl-pipe-shell blocked' },
  @{ p = '(?i)\bgit\s+commit\b.*--amend\b'; msg = 'git commit --amend rewrites history; blocked without explicit approval' },
  @{ p = '(?i)\bgit\s+push\s+\S+\s+HEAD:(main|master|release\/|prod)'; msg = 'direct push to protected branch via HEAD:<branch> is blocked (BR-CLOUD-002)' }
)

foreach ($r in $blocked) {
  if ($cmd -match $r.p) {
    $runId = if ($env:AI_RUN_ID) { $env:AI_RUN_ID } else { "" }
    $report = @{
      decision = "block"
      reason = $r.msg
      rule = "validate-command"
      run_id = $runId
      command_excerpt = ($cmd.Substring(0, [Math]::Min(200, $cmd.Length)))
    } | ConvertTo-Json -Compress
    [Console]::Error.WriteLine($report)
    exit 2
  }
}

exit 0
