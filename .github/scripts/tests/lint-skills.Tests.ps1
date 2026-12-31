#Requires -Version 5.1
# Behavioral tests for lint-skills.ps1. Exits 0 when every case passes.
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "test-helpers.ps1")
$lint = Join-Path $PSScriptRoot "../lint-skills.ps1"

function Test-Lint {
  param([string]$Label, [string]$File, [string]$Content, [string]$ExpectedProblem)
  $root = New-TestDir
  Write-TestFile $root "skills/known-skill/SKILL.md" "---`nname: known-skill`ndescription: Known.`n---`n`n# Known`n"
  Write-TestFile $root $File $Content
  $result = Invoke-TestScript $lint @("-Path", $root)
  if ($ExpectedProblem) {
    # Warnings wrap at the console width, so compare without whitespace.
    $isFound = ($result.Output -replace '\s+', '').Contains(($ExpectedProblem -replace '\s+', ''))
    Assert-That ($result.ExitCode -eq 1 -and $isFound) $Label $result.Output
  } else {
    Assert-That ($result.ExitCode -eq 0) $Label $result.Output
  }
}

function Get-Agent { param([string]$Yaml, [string]$Body = "# Agent") "---`nname: Test Agent`ndescription: Test.`n$Yaml`n---`n`n$Body`n" }

Test-Lint "valid agent" "agents/custom.agent.md" (Get-Agent "tools: [read, search]`nskills: [known-skill]") ""
Test-Lint "agent without tools" "agents/custom.agent.md" (Get-Agent "skills: [known-skill]") "missing 'tools'"
Test-Lint "agent with empty tools" "agents/custom.agent.md" (Get-Agent "tools: []") "missing 'tools'"
Test-Lint "unknown tool alias" "agents/custom.agent.md" (Get-Agent "tools: [read, serach]") "unknown tool 'serach'"
Test-Lint "wildcard tools" "agents/custom.agent.md" (Get-Agent 'tools: ["*"]') "unknown tool"
Test-Lint "MCP server tools" "agents/custom.agent.md" (Get-Agent 'tools: [read, "playwright/*"]') ""
Test-Lint "wrapped tools list" "agents/security-reviewer.agent.md" (Get-Agent "tools: [read,`n  search, edit]") "'tools' must be one line"
Test-Lint "block tools list" "agents/custom.agent.md" (Get-Agent "tools:`n  - read") "'tools' must be one line"
Test-Lint "duplicate tools key" "agents/security-reviewer.agent.md" (Get-Agent "tools: [read]`n`"tools`": [read, edit]") "'tools' must be one line"
Test-Lint "built-in tool as wildcard" "agents/security-reviewer.agent.md" (Get-Agent 'tools: [read, "edit/*"]') "unknown tool 'edit/*'"
Test-Lint "block skills list" "agents/custom.agent.md" (Get-Agent "tools: [read]`nskills:`n  - missing-skill") "'skills' must be one line"
Test-Lint "nested subagents" "agents/custom.agent.md" (Get-Agent "tools: [read, agent]") "must not spawn subagents"
Test-Lint "read-only role with edit" "agents/security-reviewer.agent.md" (Get-Agent "tools: [read, edit]") "read-only role"
Test-Lint "read-only role with execute" "agents/system-analyst.agent.md" (Get-Agent "tools: [read, execute]") "read-only role"
Test-Lint "code reviewer may execute" "agents/code-reviewer.agent.md" (Get-Agent "tools: [read, search, execute]") ""
Test-Lint "code reviewer may not edit" "agents/code-reviewer.agent.md" (Get-Agent "tools: [read, edit, execute]") "read-only role"
Test-Lint "unknown skill" "agents/custom.agent.md" (Get-Agent "tools: [read]`nskills: [missing-skill]") "unknown skill 'missing-skill'"
Test-Lint "tools declared in the body" "agents/custom.agent.md" (Get-Agent "tools: [read]" "- tools: ``Read``") "ignored in the body"
Test-Lint "permission bypass in the body" "agents/custom.agent.md" (Get-Agent "tools: [read]" "- permissionMode: ``bypassPermissions``") "BR-AGENT-001"
Test-Lint "skill name differs from folder" "skills/other/SKILL.md" "---`nname: another`ndescription: X.`n---`n`n# X`n" "must match its folder"
Test-Lint "unquoted colon in description" "skills/other/SKILL.md" "---`nname: other`ndescription: Run the loop: analyze.`n---`n`n# X`n" "quote the description"
Test-Lint "legacy prompt file" "prompts/old.prompt.md" "---`nname: old`ndescription: Old.`n---`n`n# Old`n" "legacy prompt"

Complete-Tests
