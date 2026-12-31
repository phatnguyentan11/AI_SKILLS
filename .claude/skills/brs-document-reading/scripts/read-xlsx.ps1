#Requires -Version 5.1
<#
.SYNOPSIS
    Converts every sheet of an .xlsx/.xlsm workbook to TSV plus an index, without Python or Excel.

.DESCRIPTION
    Read-only. Opens the workbook as a zip (System.IO.Compression) and parses the OpenXML parts
    with DTD processing prohibited. No network access, no module install.

    Output (UTF-8):
      <OutDir>/_index.md          sheet list: order, name, state, non-empty rows, last column, file
      <OutDir>/<NN>_<sheet>.tsv   header "row<TAB>A<TAB>B...", then one line per non-empty row;
                                  first column = Excel row number, so cells cite as <sheet>!R<row>/<col>

    Cell text: shared/inline strings, numbers (raw, dates stay as Excel serials), booleans,
    cached formula results. Tabs become spaces, line breaks become a literal "\n".
    Not extracted: merged-cell spans, colors/styles, comments, images, native charts.

    Exit codes: 0 ok, 2 unreadable workbook, 3 bad path or file type.

.PARAMETER Path
    Path to the .xlsx/.xlsm file.

.PARAMETER OutDir
    Output folder. Default: .artifacts/excel/<file name without extension> under the current directory.

.EXAMPLE
    powershell -File .claude/skills/brs-document-reading/scripts/read-xlsx.ps1 -Path "docs/tasks/<task>/BRS/requirements.xlsx"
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
$REL_NAMESPACES = @(
    "http://schemas.openxmlformats.org/officeDocument/2006/relationships",
    "http://purl.oclc.org/ooxml/officeDocument/relationships"
)
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Stop-WithCode {
    param([int]$Code, [string]$Message)
    [Console]::Error.WriteLine("[read-xlsx] $Message")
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

function New-NsManager {
    param($Doc)
    # Use the document's own root namespace so both Transitional and Strict OOXML work.
    $ns = New-Object System.Xml.XmlNamespaceManager($Doc.NameTable)
    $ns.AddNamespace("x", $Doc.DocumentElement.NamespaceURI)
    return , $ns
}

function Resolve-PartName {
    param([string]$Target)
    if ($Target.StartsWith("/")) { return $Target.TrimStart("/") }
    return "xl/" + $Target
}

function Get-RelationshipId {
    param($Node)
    foreach ($relNs in $REL_NAMESPACES) {
        $id = $Node.GetAttribute("id", $relNs)
        if ($id) { return $id }
    }
    return $null
}

function Get-SharedStrings {
    param($Zip)
    $list = New-Object System.Collections.Generic.List[string]
    $doc = Read-ZipXml $Zip "xl/sharedStrings.xml"
    if (-not $doc) { return , $list }
    $ns = New-NsManager $doc
    foreach ($si in $doc.SelectNodes("/x:sst/x:si", $ns)) {
        # x:t = plain string, x:r/x:t = rich-text runs; phonetic x:rPh is skipped on purpose.
        $sb = New-Object System.Text.StringBuilder
        foreach ($t in $si.SelectNodes("x:t | x:r/x:t", $ns)) { [void]$sb.Append($t.InnerText) }
        $list.Add($sb.ToString())
    }
    return , $list
}

function Get-SheetList {
    param($Zip)
    $wb = Read-ZipXml $Zip "xl/workbook.xml"
    if (-not $wb) { throw "xl/workbook.xml not found" }
    $rels = Read-ZipXml $Zip "xl/_rels/workbook.xml.rels"
    if (-not $rels) { throw "xl/_rels/workbook.xml.rels not found" }
    $targets = @{}
    foreach ($rel in $rels.DocumentElement.ChildNodes) {
        if ($rel.LocalName -eq "Relationship") { $targets[$rel.GetAttribute("Id")] = $rel.GetAttribute("Target") }
    }
    $ns = New-NsManager $wb
    foreach ($s in $wb.SelectNodes("/x:workbook/x:sheets/x:sheet", $ns)) {
        $target = $targets[(Get-RelationshipId $s)]
        $state = $s.GetAttribute("state")
        [pscustomobject]@{
            Name  = $s.GetAttribute("name")
            State = $(if ($state) { $state } else { "visible" })
            Part  = $(if ($target) { Resolve-PartName $target } else { $null })
        }
    }
}

function ConvertTo-ColumnIndex {
    param([string]$CellRef)
    $n = 0
    foreach ($ch in $CellRef.ToCharArray()) {
        $code = [int]$ch
        if ($code -lt 65 -or $code -gt 90) { break }
        $n = $n * 26 + ($code - 64)
    }
    return $n
}

function ConvertTo-ColumnName {
    param([int]$Index)
    $name = ""
    while ($Index -gt 0) {
        $m = ($Index - 1) % 26
        $name = ([string][char](65 + $m)) + $name
        $Index = [int][math]::Floor(($Index - 1) / 26)
    }
    return $name
}

function Get-CellText {
    param($Cell, $Ns, $Shared)
    $type = $Cell.GetAttribute("t")
    if ($type -eq "inlineStr") {
        $sb = New-Object System.Text.StringBuilder
        foreach ($t in $Cell.SelectNodes("x:is/x:t | x:is/x:r/x:t", $Ns)) { [void]$sb.Append($t.InnerText) }
        return $sb.ToString()
    }
    $v = $Cell.SelectSingleNode("x:v", $Ns)
    if (-not $v) { return "" }
    $raw = $v.InnerText
    if ($type -eq "s") {
        $i = [int]$raw
        if ($i -ge 0 -and $i -lt $Shared.Count) { return $Shared[$i] }
        return ""
    }
    if ($type -eq "b") { if ($raw -eq "1") { return "TRUE" } else { return "FALSE" } }
    return $raw   # n, str (formula string), e (error), d (ISO date)
}

function Format-CellText {
    param([string]$Text)
    return ($Text -replace "`t", " " -replace "`r`n|`n|`r", "\n").Trim()
}

function Read-SheetRows {
    param($Doc, $Shared)
    $ns = New-NsManager $Doc
    $rows = New-Object System.Collections.Generic.List[object]
    $maxCol = 0
    $prevRow = 0
    foreach ($row in $Doc.SelectNodes("/x:worksheet/x:sheetData/x:row", $ns)) {
        $rAttr = $row.GetAttribute("r")
        $rowNo = $(if ($rAttr) { [int]$rAttr } else { $prevRow + 1 })
        $prevRow = $rowNo
        $cells = @{}
        $prevCol = 0
        foreach ($c in $row.SelectNodes("x:c", $ns)) {
            $ref = $c.GetAttribute("r")
            $col = $(if ($ref) { ConvertTo-ColumnIndex $ref } else { $prevCol + 1 })
            $prevCol = $col
            $text = Format-CellText (Get-CellText $c $ns $Shared)
            if ($text -eq "") { continue }
            $cells[$col] = $text
            if ($col -gt $maxCol) { $maxCol = $col }
        }
        if ($cells.Count -gt 0) { $rows.Add([pscustomobject]@{ Row = $rowNo; Cells = $cells }) }
    }
    return [pscustomobject]@{ Rows = $rows; MaxCol = $maxCol }
}

function Write-Tsv {
    param($Sheet, [string]$OutFile)
    $sb = New-Object System.Text.StringBuilder
    $header = @("row")
    if ($Sheet.MaxCol -gt 0) { $header += @(1..$Sheet.MaxCol | ForEach-Object { ConvertTo-ColumnName $_ }) }
    [void]$sb.AppendLine($header -join "`t")
    foreach ($r in $Sheet.Rows) {
        $vals = New-Object string[] ($Sheet.MaxCol + 1)
        $vals[0] = [string]$r.Row
        foreach ($k in $r.Cells.Keys) { $vals[$k] = $r.Cells[$k] }
        [void]$sb.AppendLine(($vals -join "`t").TrimEnd([char[]]"`t"))
    }
    [System.IO.File]::WriteAllText($OutFile, $sb.ToString(), $Utf8NoBom)
}

function ConvertTo-SafeFileName {
    param([string]$Name)
    $safe = ($Name -replace '[\\/:*?"<>|\s]+', '_').Trim('.', '_')
    if (-not $safe) { return "sheet" }
    return $safe
}

function Write-Index {
    param([string]$SourceName, $Entries, [string]$OutFile)
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("# $SourceName")
    $lines.Add("")
    $lines.Add("Generated: $((Get-Date).ToString('yyyy-MM-dd HH:mm')) by read-xlsx.ps1. Cite cells as ``<sheet>!R<row>`` / column letter.")
    $lines.Add("")
    $lines.Add("| # | Sheet | State | Non-empty rows | Last column | File |")
    $lines.Add("| - | ----- | ----- | -------------- | ----------- | ---- |")
    foreach ($e in $Entries) {
        $lines.Add("| $($e.Order) | $($e.Name -replace '\|', '\|') | $($e.State) | $($e.Rows) | $($e.LastCol) | $($e.File) |")
    }
    [System.IO.File]::WriteAllText($OutFile, ($lines -join "`r`n") + "`r`n", $Utf8NoBom)
}

function Convert-Workbook {
    param($Zip, [string]$Dir)
    $shared = Get-SharedStrings $Zip
    $entries = New-Object System.Collections.Generic.List[object]
    $order = 0
    foreach ($sheet in @(Get-SheetList $Zip)) {
        $order++
        $entry = [pscustomobject]@{ Order = $order; Name = $sheet.Name; State = $sheet.State; Rows = 0; LastCol = "-"; File = "-" }
        $doc = $(if ($sheet.Part -and $sheet.Part -like "xl/worksheets/*") { Read-ZipXml $Zip $sheet.Part } else { $null })
        if (-not $doc) {
            $entry.State = "$($sheet.State); skipped (chartsheet or missing part)"
            $entries.Add($entry)
            continue
        }
        $data = Read-SheetRows $doc $shared
        $fileName = "{0:D2}_{1}.tsv" -f $order, (ConvertTo-SafeFileName $sheet.Name)
        Write-Tsv $data (Join-Path $Dir $fileName)
        $entry.Rows = $data.Rows.Count
        $entry.LastCol = $(if ($data.MaxCol -gt 0) { ConvertTo-ColumnName $data.MaxCol } else { "-" })
        $entry.File = $fileName
        $entries.Add($entry)
    }
    return , $entries
}

# ---- main ----
if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { Stop-WithCode 3 "File not found: $Path" }
$fullPath = (Resolve-Path -LiteralPath $Path).ProviderPath
$ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
if ($ext -notin @(".xlsx", ".xlsm")) { Stop-WithCode 3 "Only .xlsx/.xlsm is supported (got '$ext'). Re-save legacy .xls as .xlsx." }

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($fullPath)
if (-not $OutDir) { $OutDir = Join-Path (Get-Location).ProviderPath (Join-Path ".artifacts/excel" $baseName) }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# FileShare.ReadWrite so a workbook that is open in Excel can still be read.
$stream = [System.IO.File]::Open($fullPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
try {
    $zip = New-Object System.IO.Compression.ZipArchive($stream, [System.IO.Compression.ZipArchiveMode]::Read)
} catch {
    $stream.Dispose()
    Stop-WithCode 2 "Not a readable .xlsx (password-protected, corrupt, or legacy format): $($_.Exception.Message)"
}

try {
    $entries = Convert-Workbook $zip $OutDir
    Write-Index ([System.IO.Path]::GetFileName($fullPath)) $entries (Join-Path $OutDir "_index.md")
} catch {
    Stop-WithCode 2 "Failed to convert workbook: $($_.Exception.Message)"
} finally {
    $zip.Dispose()
    $stream.Dispose()
}

Write-Host "[read-xlsx] $($entries.Count) sheet(s) -> $OutDir"
foreach ($e in $entries) { Write-Host ("  {0,2}. {1} [{2}] rows={3} lastCol={4} -> {5}" -f $e.Order, $e.Name, $e.State, $e.Rows, $e.LastCol, $e.File) }
exit 0
