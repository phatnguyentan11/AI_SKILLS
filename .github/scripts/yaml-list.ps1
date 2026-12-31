# Reads a list field from YAML frontmatter, shared by lint-skills.ps1 and sync-claude.ps1. Dot-source it.
# Only the one-line form is accepted, so a wrapped, block or duplicated list cannot hide a tool.
function Get-YamlList {
  param([string]$Yaml, [string]$Name)
  $keys = [regex]::Matches($Yaml, "(?m)^(${Name}[ \t]*:|[`"'?])")
  if ($keys.Count -eq 0) { return @() }
  $match = [regex]::Match($Yaml, "(?m)^${Name}: \[(?<v>[^\[\]\r\n]*)\][ \t]*\r?$")
  if ($keys.Count -ne 1 -or -not $match.Success) { throw "'$Name' must be one line, for example: ${Name}: [a, b]" }
  return @($match.Groups["v"].Value -split ',' | ForEach-Object { $_.Trim().Trim('"', "'") } | Where-Object { $_ })
}
