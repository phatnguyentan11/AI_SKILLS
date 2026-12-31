#Requires -Version 5.1
# Behavioral tests for sync-ai.ps1. Exits 0 when every case passes.
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "test-helpers.ps1")
$sync = Join-Path $PSScriptRoot "../sync-ai.ps1"
$unicodeText = "Ki" + [char]0x1EC3 + "m tra"

$root = New-TestDir
Write-TestFile $root ".ai/instructions/all.instructions.md" "---`nname: `"All`"`ndescription: `"All files`"`napplyTo: `"**`"`n---`n`n# All $unicodeText`n"
Write-TestFile $root ".ai/instructions/cs.instructions.md" "---`nname: `"CS`"`ndescription: `"C#`"`napplyTo: `"**/*.cs,**/*.csproj`"`n---`n`n# CS`n"
Write-TestFile $root ".ai/agents/reader.agent.md" "---`nname: Reader`ndescription: Reads code.`ntools: [read, search]`nskills: [demo]`n---`n`n# Reader`n`n- maxTurns: 15`n"
Write-TestFile $root ".ai/agents/worker.agent.md" "---`nname: Worker`ndescription: Works.`ntools: [read, edit, execute, web, `"playwright/*`"]`n---`n`n# Worker`n"
Write-TestFile $root ".ai/skills/demo/SKILL.md" "---`nname: demo`ndescription: Demo.`n---`n`n# Demo`n"
Write-TestFile $root ".ai/skills/demo/references/detail.md" "# Detail`n"
Write-TestFile $root ".ai/skills/demo/references/aa.md" "# aa`n"
Write-TestFile $root ".ai/skills/demo/references/a-b.md" "# a-b`n"
Write-TestFile $root ".ai/skills/demo/.hidden.md" "# hidden`n"
Write-TestFile $root ".ai/core-instructions.md" "# Core`n`nRead `.ai/governance/rules.md` and `.ai/instructions/cs.instructions.md`.`n"
Write-TestFile $root ".ai/skills/demo/references/links.md" "Use .ai/skills/demo/SKILL.md, .ai/agents/reader.agent.md, .ai/instructions/cs.instructions.md, .ai/core-instructions.md, .ai/governance/rules.md and .ai/skills/.`n"
Write-TestFile $root ".github/workflows/ci.yml" "name: ci"
Write-TestFile $root ".claude/settings.json" "{}"
Write-TestFile $root ".claude/agents/mine.md" "my own agent"

function Read-Out { param([string]$Path) [IO.File]::ReadAllText((Join-Path $root $Path)) }
function Invoke-Sync {
  param([switch]$Check)
  $arguments = @("-Root", $root)
  if ($Check) { $arguments += "-Check" }
  return Invoke-TestScript $sync $arguments
}

Assert-That ((Invoke-Sync -Check).ExitCode -eq 1) "check fails before the first sync"
Assert-That (-not (Test-Path (Join-Path $root ".claude/skills"))) "check writes nothing"
$run = Invoke-Sync
Assert-That ($run.ExitCode -eq 0) "sync succeeds" $run.Output
if ($run.ExitCode -ne 0) { Complete-Tests }
Assert-That ((Invoke-Sync -Check).ExitCode -eq 0) "check passes after sync"

# Default root: the repository that contains the script.
$null = New-Item -ItemType Directory -Path (Join-Path $root ".ai/scripts") -Force
Copy-Item $sync (Join-Path $root ".ai/scripts/sync-ai.ps1")
Copy-Item (Join-Path $PSScriptRoot "../yaml-list.ps1") (Join-Path $root ".ai/scripts/yaml-list.ps1")
$default = Invoke-TestScript (Join-Path $root ".ai/scripts/sync-ai.ps1") @("-Check")
Assert-That ($default.ExitCode -eq 0) "works without -Root" $default.Output

$all = Read-Out ".claude/rules/all.md"
Assert-That ($all -notmatch '(?m)^paths:' -and $all.Contains("# All $unicodeText")) "rule for every file has no paths and keeps UTF-8 text"
$cs = Read-Out ".claude/rules/cs.md"
Assert-That ($cs -match '(?s)^---\npaths:\n  - "\*\*/\*\.cs"\n  - "\*\*/\*\.csproj"\n---\n') "applyTo becomes paths" $cs

$reader = Read-Out ".claude/agents/reader.md"
Assert-That ($reader -match '(?m)^name: reader$') "agent name is the file name"
Assert-That ($reader -match '(?m)^tools: Read, Grep, Glob$') "read-only agent gets read tools only" $reader
Assert-That ($reader -notmatch '(?m)^tools:.*(Edit|Write|Bash|PowerShell)') "read-only agent cannot edit or run commands"
Assert-That ($reader -match '(?m)^maxTurns: 15$' -and $reader -match '(?m)^skills:\n  - demo$') "maxTurns and skills are mapped" $reader
$worker = Read-Out ".claude/agents/worker.md"
Assert-That ($worker -match '(?m)^tools: Read, Edit, Write, NotebookEdit, Bash, PowerShell, WebFetch, WebSearch, mcp__playwright$') "write agent tools are mapped" $worker

Assert-That ((Read-Out ".claude/skills/demo/SKILL.md") -match 'Do not edit') "generated skill carries a notice"
Assert-That ((Read-Out ".claude/skills/demo/references/detail.md") -eq "# Detail`n") "references are copied unchanged"
Assert-That ((Read-Out ".claude/agents/mine.md") -eq "my own agent") "user files are kept"
$copilotAgent = Read-Out ".github/agents/reader.agent.md"
Assert-That ($copilotAgent -match '(?m)^tools: \[read, search\]$' -and $copilotAgent -match 'Do not edit') "Copilot agent keeps its YAML and carries a notice" $copilotAgent
Assert-That ((Read-Out ".github/instructions/cs.instructions.md") -match '(?m)^applyTo: "\*\*/\*\.cs') "Copilot instruction keeps applyTo"
Assert-That ((Read-Out ".github/copilot-instructions.md").Contains('.github/instructions/cs.instructions.md')) "core instructions are generated for Copilot"
Assert-That ((Read-Out ".github/skills/demo/references/links.md") -ceq "Use .github/skills/demo/SKILL.md, .github/agents/reader.agent.md, .github/instructions/cs.instructions.md, .github/copilot-instructions.md, .ai/governance/rules.md and .ai/skills/.`n") "Copilot copy links to its own folder" (Read-Out ".github/skills/demo/references/links.md")
Assert-That ((Read-Out ".claude/skills/demo/references/links.md") -ceq "Use .claude/skills/demo/SKILL.md, .claude/agents/reader.md, .claude/rules/cs.md, .ai/core-instructions.md, .ai/governance/rules.md and .ai/skills/.`n") "Claude copy links to its own folder" (Read-Out ".claude/skills/demo/references/links.md")
Assert-That ((Read-Out ".github/workflows/ci.yml") -eq "name: ci") "GitHub files are kept"
$listed = @((Read-Out ".claude/.sync-manifest") -split "`n" | Where-Object { $_ -like ".claude/*" })
$ordinal = [string[]]$listed.Clone()
[Array]::Sort($ordinal, [StringComparer]::Ordinal)
Assert-That (($listed -join "|") -ceq ($ordinal -join "|")) "manifest order does not depend on the platform"
Assert-That ($listed -contains ".claude/skills/demo/.hidden.md") "dotfiles are copied"

[IO.File]::AppendAllText((Join-Path $root ".claude/agents/reader.md"), "edited by hand")
Assert-That ((Invoke-Sync -Check).ExitCode -eq 1) "check catches a hand edit"
$null = Invoke-Sync
Remove-Item -LiteralPath (Join-Path $root ".ai/agents/worker.agent.md")
Assert-That ((Invoke-Sync -Check).ExitCode -eq 1) "check catches a stale generated file"
$null = Invoke-Sync
Assert-That (-not (Test-Path (Join-Path $root ".claude/agents/worker.md"))) "stale generated file is removed"
Assert-That ((Test-Path (Join-Path $root ".claude/agents/mine.md")) -and (Test-Path (Join-Path $root ".claude/settings.json"))) "cleanup keeps user files"

Write-TestFile $root ".ai/agents/mine.agent.md" "---`nname: Mine`ndescription: Clash.`ntools: [read]`n---`n`n# Mine`n"
$clash = Invoke-Sync
Assert-That ($clash.ExitCode -eq 1 -and (Read-Out ".claude/agents/mine.md") -eq "my own agent") "a user file with the same name is not overwritten" $clash.Output
Remove-Item -LiteralPath (Join-Path $root ".ai/agents/mine.agent.md")

Write-TestFile $root ".ai/agents/open.agent.md" "---`nname: Open`ndescription: No limit.`n---`n`n# Open`n"
Assert-That ((Invoke-Sync).ExitCode -eq 1 -and -not (Test-Path (Join-Path $root ".claude/agents/open.md"))) "agent without tools is refused"

Remove-Item -LiteralPath (Join-Path $root ".ai/agents/open.agent.md")

Write-TestFile $root ".ai/agents/wrapped.agent.md" "---`nname: Wrapped`ndescription: X.`ntools: [read,`n  edit]`n---`n`n# Wrapped`n"
Assert-That ((Invoke-Sync).ExitCode -eq 1) "wrapped tools list is refused"
Remove-Item -LiteralPath (Join-Path $root ".ai/agents/wrapped.agent.md")
[IO.File]::WriteAllBytes((Join-Path $root ".ai/skills/demo/logo.png"), [byte[]](137, 80, 0, 255))
Assert-That ((Invoke-Sync).ExitCode -eq 1) "binary file is refused instead of corrupted"

Remove-Item -LiteralPath (Join-Path $root ".ai/skills/demo/logo.png")

[IO.File]::AppendAllText((Join-Path $root ".github/agents/reader.agent.md"), "edited by hand")
Assert-That ((Invoke-Sync -Check).ExitCode -eq 1) "check catches a hand edit of the Copilot copy"

# Rename that changes only the case.
$null = Invoke-Sync
$detail = Join-Path $root ".ai/skills/demo/references/detail.md"
Move-Item -LiteralPath $detail "$detail.tmp"; Move-Item -LiteralPath "$detail.tmp" (Join-Path $root ".ai/skills/demo/references/Detail.md")
$null = Invoke-Sync
$names = @(Get-ChildItem (Join-Path $root ".claude/skills/demo/references") | ForEach-Object { $_.Name })
Assert-That ($names -ccontains "Detail.md" -and $names -cnotcontains "detail.md") "a case-only rename reaches the copy" ($names -join ",")

# One assistant only.
$single = New-TestDir
Write-TestFile $single ".ai/core-instructions.md" "# Core`n"
Write-TestFile $single ".ai/agents/reader.agent.md" "---`nname: Reader`ndescription: Reads code.`ntools: [read]`n---`n`n# Reader`n"
$null = Invoke-TestScript $sync @("-Root", $single, "-Target", "Claude")
Assert-That ((Test-Path (Join-Path $single ".claude/agents/reader.md")) -and -not (Test-Path (Join-Path $single ".github"))) "one target writes one folder"
Assert-That ((Invoke-TestScript $sync @("-Root", $single, "-Check")).ExitCode -eq 0) "check covers only the installed target"
Assert-That ((Invoke-TestScript $sync @("-Root", $single, "-Check", "-Target", "All")).ExitCode -eq 1) "check of both targets fails when one is missing"

Complete-Tests
