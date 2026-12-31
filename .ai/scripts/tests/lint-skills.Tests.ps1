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

$HOOKS = "approved-rule", "governance-rule", "secret-rule"
function Get-HookConfig {
  param([string[]]$Names = $HOOKS)
  $calls = @($Names | ForEach-Object { "{ `"command`": `".ai/hooks/$_.ps1`", `"onFailure`": `"block`" }" }) -join ", "
  return "{ `"hooks`": { `"UserPromptSubmit`": [{ `"command`": `".ai/hooks/approved-rule.ps1`", `"onFailure`": `"block`" }], `"PreToolUse`": [$calls] } }"
}
function Write-HookConfig {
  param([string]$Root)
  Write-TestFile $Root ".github/hooks/governance-hooks.json" (Get-HookConfig)
  Write-TestFile $Root ".claude/settings.json" (Get-HookConfig)
}

function Test-HookWiring {
  param([string]$Label, [string]$Folder, [string]$Config, [string]$Content, [string]$ExpectedProblem)
  $root = New-TestDir
  Write-TestFile $root ".ai/skills/known-skill/SKILL.md" "---`nname: known-skill`ndescription: Known.`n---`n`n# Known`n"
  Write-TestFile $root "$Folder/.sync-manifest" "# none`n"
  if ($Content) { Write-TestFile $root "$Folder/$Config" $Content }
  $result = Invoke-TestScript $lint @("-Path", (Join-Path $root ".ai"))
  $isFound = -not $ExpectedProblem -or ($result.Output -replace '\s+', '').Contains(($ExpectedProblem -replace '\s+', ''))
  Assert-That ($isFound -and ($result.ExitCode -eq 0) -eq (-not $ExpectedProblem)) $Label $result.Output
}

Test-HookWiring "Copilot hooks wired" ".github" "hooks/governance-hooks.json" (Get-HookConfig) ""
Test-HookWiring "Claude hooks wired" ".claude" "settings.json" (Get-HookConfig) ""
Test-HookWiring "Copilot hook config missing" ".github" "hooks/governance-hooks.json" "" "missing hook configuration"
Test-HookWiring "Claude hook config missing" ".claude" "settings.json" "" "missing hook configuration"
Test-HookWiring "Copilot hook config empty" ".github" "hooks/governance-hooks.json" "{}" "approved-rule.ps1 is not wired"
Test-HookWiring "one hook removed" ".claude" "settings.json" (Get-HookConfig "approved-rule", "secret-rule") "governance-rule.ps1 is not wired"
Test-HookWiring "broken hook config" ".claude" "settings.json" "{ nope" "not valid JSON"
Test-HookWiring "Claude hook lets failures through" ".claude" "settings.json" ((Get-HookConfig) -replace ', "onFailure": "block"', '') "onFailure"
Test-HookWiring "Claude matcher misses a tool" ".claude" "settings.json" ((Get-HookConfig) -replace '(\{ )("command": "\.ai/hooks/secret-rule)', '$1"matcher": "Bash|PowerShell|Monitor|Edit|Write|MultiEdit|NotebookEdit", $2') "secret-rule.ps1 does not run on Read"
Test-HookWiring "Copilot has no onFailure field" ".github" "hooks/governance-hooks.json" ((Get-HookConfig) -replace ', "onFailure": "block"', '') ""
Test-HookWiring "hooks switched off" ".claude" "settings.json" ((Get-HookConfig) -replace '^\{', '{ "disableAllHooks": true,') "disableAllHooks"

function Test-CrossReference {
  param([string]$Label, [string]$File, [string]$Content, [bool]$IsAllowed, [bool]$IsGenerated = $false)
  $root = New-TestDir
  Write-TestFile $root ".ai/skills/known-skill/SKILL.md" "---`nname: known-skill`ndescription: Known.`n---`n`n# Known`n"
  Write-TestFile $root $File $Content
  # Only generated files, hook configurations and the shared source are checked.
  if ($IsGenerated) { Write-TestFile $root "$(($File -split '/')[0])/.sync-manifest" "$File`n"; Write-HookConfig $root }
  $result = Invoke-TestScript $lint @("-Path", (Join-Path $root ".ai"))
  $isReported = ($result.Output -replace '\s+', '').Contains("crossreference")
  Assert-That ($isReported -ne $IsAllowed -and ($result.ExitCode -eq 0) -eq $IsAllowed) $Label $result.Output
}

Test-CrossReference "Copilot file must not point to Claude" ".github/skills/x/references/a.md" "See .claude/skills/x." $false $true
Test-CrossReference "Copilot hook config must not point to Claude" ".github/hooks/governance-hooks.json" '{ "run": ".claude/hook.ps1" }' $false
Test-CrossReference "backslash path is found" ".github/agents/a.md" "See .claude\rules\x.md" $false $true
Test-CrossReference "Claude file must not point to Copilot" ".claude/settings.json" '{ "run": ".github/hooks/a.ps1" }' $false
Test-CrossReference "CLAUDE.md must not import Copilot files" "CLAUDE.md" "@.github/copilot-instructions.md" $false
Test-CrossReference "shared skill must not point to one assistant" ".ai/skills/known-skill/references/a.md" "See .github/skills/x." $false
Test-CrossReference "shared core must not point to one assistant" ".ai/core-instructions.md" "See .claude/rules." $false
Test-CrossReference "each side may point to itself and to .ai" ".claude/rules/a.md" "See .claude/skills/x and .ai/governance/y.md." $true $true
Test-CrossReference "GitHub workflows may be named anywhere" ".claude/rules/a.md" "CI: .github/workflows/ci.yml, .github/pull_request_template.md" $true $true
Test-CrossReference "project files are not checked" ".github/CODEOWNERS" "/.claude/ @security" $true
Test-CrossReference "project text in CLAUDE.md is not checked" "CLAUDE.md" "See .github/CONTRIBUTING.md" $true
Test-CrossReference "worktrees are not checked" ".claude/worktrees/a/.github/agents/a.md" "See .github/skills/x" $true
Test-CrossReference "workflows may check both sides" ".github/workflows/ci.yml" "path: .claude/" $true

Complete-Tests
