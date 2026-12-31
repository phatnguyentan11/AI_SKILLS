#Requires -Version 5.1
<#
.SYNOPSIS
    Converts a .docx/.docm document to Markdown without Python, pandoc, or Word.

.DESCRIPTION
    Read-only. Opens the document as a zip (System.IO.Compression) and parses word/document.xml
    with DTD processing prohibited. No network access, no module install.

    Output (UTF-8): <OutDir>/<file name>.md
      - Headings from style "Heading N"/"Title" or paragraph outline level -> #..######
      - Numbered/bulleted paragraphs -> "- " (indented by list level)
      - Tables -> Markdown tables (first row = header, cell paragraphs joined with <br>)
      - Content controls (w:sdt) are unwrapped; tracked deletions are dropped, insertions kept.
    Not extracted: images, text boxes/shapes, headers/footers, footnotes, comments, merged-cell spans.

    Exit codes: 0 ok, 2 unreadable document, 3 bad path or file type.

.PARAMETER Path
    Path to the .docx/.docm file.

.PARAMETER OutDir
    Output folder. Default: .artifacts/docx/<file name without extension> under the current directory.

.EXAMPLE
    powershell -File .claude/skills/brs-document-reading/scripts/read-docx.ps1 -Path "docs/tasks/<task>/BRS/requirements.docx"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Path,

    [string]$OutDir
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression

$MAX_PART_BYTES = 100MB
$MAX_HEADING_LEVEL = 6
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Stop-WithCode {
    param([int]$Code, [string]$Message)
    [Console]::Error.WriteLine("[read-docx] $Message")
    exit $Code
}

function Read-ZipXml {
    param($Zip, [string]$EntryName)
    $entry = $Zip.GetEntry($EntryName)
    if (-not $entry) { return $null }
    if ($entry.Length -gt $MAX_PART_BYTES) { throw "Part '$EntryName' exceeds $MAX_PART_BYTES bytes" }
    $settings = New-Object System.Xml.XmlReaderSettings
    $settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
    $settings.XmlResolver = $null
    $reader = [System.Xml.XmlReader]::Create($entry.Open(), $settings)
    try {
        $doc = New-Object System.Xml.XmlDocument
        $doc.Load($reader)
        return , $doc
    } finally {
        $reader.Dispose()
    }
}

function Get-RunText {
    param($Paragraph, $Ns, [string]$LineBreak)
    # Union XPath keeps document order; w:delText (tracked deletions) and w:instrText (field codes) are excluded.
    $sb = New-Object System.Text.StringBuilder
    foreach ($n in $Paragraph.SelectNodes(".//w:t | .//w:tab | .//w:br | .//w:cr", $Ns)) {
        switch ($n.LocalName) {
            "t"     { [void]$sb.Append($n.InnerText) }
            "tab"   { [void]$sb.Append(" ") }
            default { [void]$sb.Append($LineBreak) }
        }
    }
    return $sb.ToString().Trim()
}

function Get-HeadingLevel {
    param($Paragraph, $Ns)
    $style = $Paragraph.SelectSingleNode("w:pPr/w:pStyle", $Ns)
    if ($style) {
        $val = $style.GetAttribute("val", $Ns.LookupNamespace("w"))
        if ($val -match '(?i)^title$') { return 1 }
        if ($val -match '(?i)heading\s*(\d)') { return [math]::Min([int]$Matches[1], $MAX_HEADING_LEVEL) }
    }
    $outline = $Paragraph.SelectSingleNode("w:pPr/w:outlineLvl", $Ns)
    if ($outline) {
        $lvl = [int]$outline.GetAttribute("val", $Ns.LookupNamespace("w"))
        if ($lvl -lt 9) { return [math]::Min($lvl + 1, $MAX_HEADING_LEVEL) }
    }
    return 0
}

function Convert-Paragraph {
    param($Paragraph, $Ns)
    $text = Get-RunText $Paragraph $Ns "  `n"
    if (-not $text) { return $null }
    $level = Get-HeadingLevel $Paragraph $Ns
    if ($level -gt 0) { return ("#" * $level) + " " + ($text -replace "\s*`n\s*", " ") }
    $num = $Paragraph.SelectSingleNode("w:pPr/w:numPr", $Ns)
    if ($num) {
        $ilvl = $num.SelectSingleNode("w:ilvl", $Ns)
        $depth = $(if ($ilvl) { [int]$ilvl.GetAttribute("val", $Ns.LookupNamespace("w")) } else { 0 })
        return ("  " * $depth) + "- " + $text
    }
    return $text
}

function Get-CellText {
    param($Cell, $Ns)
    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($p in $Cell.SelectNodes(".//w:p", $Ns)) {
        $t = Get-RunText $p $Ns "<br>"
        if ($t) { $parts.Add($t) }
    }
    return (($parts -join "<br>") -replace '\|', '\|')
}

function Convert-Table {
    param($Table, $Ns)
    $rows = New-Object System.Collections.Generic.List[object]
    $width = 0
    foreach ($tr in $Table.SelectNodes("w:tr", $Ns)) {
        $cells = @($tr.SelectNodes("w:tc | w:sdt/w:sdtContent/w:tc", $Ns) | ForEach-Object { Get-CellText $_ $Ns })
        if ($cells.Count -gt $width) { $width = $cells.Count }
        $rows.Add($cells)
    }
    if ($rows.Count -eq 0 -or $width -eq 0) { return $null }
    $lines = New-Object System.Collections.Generic.List[string]
    for ($i = 0; $i -lt $rows.Count; $i++) {
        $padded = @($rows[$i]) + @("") * ($width - @($rows[$i]).Count)
        $lines.Add("| " + ($padded -join " | ") + " |")
        if ($i -eq 0) { $lines.Add("|" + (" --- |" * $width)) }
    }
    return ($lines -join "`r`n")
}

function Convert-Blocks {
    param($Nodes, $Ns, $Out)
    foreach ($node in $Nodes) {
        $block = $null
        switch ($node.LocalName) {
            "p"   { $block = Convert-Paragraph $node $Ns }
            "tbl" { $block = Convert-Table $node $Ns }
            "sdt" { Convert-Blocks ($node.SelectNodes("w:sdtContent/*", $Ns)) $Ns $Out }
        }
        if ($block) { $Out.Add($block) }
    }
}

function Convert-Document {
    param($Zip)
    $doc = Read-ZipXml $Zip "word/document.xml"
    if (-not $doc) { throw "word/document.xml not found" }
    $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
    $ns.AddNamespace("w", $doc.DocumentElement.NamespaceURI)
    $body = $doc.DocumentElement.SelectSingleNode("w:body", $ns)
    if (-not $body) { throw "document body not found" }
    $blocks = New-Object System.Collections.Generic.List[string]
    Convert-Blocks $body.ChildNodes $ns $blocks
    return , $blocks
}

# ---- main ----
if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { Stop-WithCode 3 "File not found: $Path" }
$fullPath = (Resolve-Path -LiteralPath $Path).ProviderPath
$ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
if ($ext -notin @(".docx", ".docm")) { Stop-WithCode 3 "Only .docx/.docm is supported (got '$ext'). Re-save legacy .doc as .docx." }

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($fullPath)
if (-not $OutDir) { $OutDir = Join-Path (Get-Location).ProviderPath (Join-Path ".artifacts/docx" $baseName) }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$outFile = Join-Path $OutDir "$baseName.md"

# FileShare.ReadWrite so a document that is open in Word can still be read.
$stream = [System.IO.File]::Open($fullPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
try {
    $zip = New-Object System.IO.Compression.ZipArchive($stream, [System.IO.Compression.ZipArchiveMode]::Read)
} catch {
    $stream.Dispose()
    Stop-WithCode 2 "Not a readable .docx (password-protected, corrupt, or legacy format): $($_.Exception.Message)"
}

try {
    $blocks = Convert-Document $zip
    $header = "<!-- Source: $([System.IO.Path]::GetFileName($fullPath)) | generated $((Get-Date).ToString('yyyy-MM-dd HH:mm')) by read-docx.ps1 -->"
    [System.IO.File]::WriteAllText($outFile, $header + "`r`n`r`n" + ($blocks -join "`r`n`r`n") + "`r`n", $Utf8NoBom)
} catch {
    Stop-WithCode 2 "Failed to convert document: $($_.Exception.Message)"
} finally {
    $zip.Dispose()
    $stream.Dispose()
}

Write-Host "[read-docx] $($blocks.Count) block(s) -> $outFile"
exit 0
