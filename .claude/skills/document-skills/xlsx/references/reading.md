# Excel Reading & Comprehension

Reading/understanding Excel files — structure discovery, data extraction, edge cases.

## 1. Quick Inspection (always do first)

```python
import pandas as pd
from openpyxl import load_workbook

def inspect_excel(path: str) -> dict:
    wb = load_workbook(path, read_only=True, data_only=True)
    info = {"sheets": {}}
    for name in wb.sheetnames:
        ws = wb[name]
        info["sheets"][name] = {
            "rows": ws.max_row,
            "cols": ws.max_column,
            "dim": ws.dimensions,
        }
    wb.close()
    return info
```

```python
# Preview each sheet
xl = pd.ExcelFile(path)
for sheet in xl.sheet_names:
    df = xl.parse(sheet, nrows=5)
    print(f"\n=== {sheet} ===")
    print(df.to_string())
```

## 2. Engine Selection

| Format         | Engine               | Install                       |
| -------------- | -------------------- | ----------------------------- |
| .xlsx / .xlsm  | `openpyxl` (default) | `pip install openpyxl`        |
| .xls (legacy)  | `xlrd`               | `pip install xlrd`            |
| .xlsb (binary) | `pyxlsb`             | `pip install pyxlsb`          |
| .ods           | `odf`                | `pip install odfpy`           |
| any            | `calamine` (fast)    | `pip install python-calamine` |

```python
# Fast read for large files
df = pd.read_excel("big.xlsx", engine="calamine")
```

## 3. Multi-Level / Merged Headers

```python
# Multi-row headers
df = pd.read_excel(path, header=[0, 1])   # rows 0 and 1 as header
df.columns = ["_".join(c).strip() for c in df.columns]  # flatten

# Skip non-header rows
df = pd.read_excel(path, skiprows=3, header=0)

# Detect header row automatically
raw = pd.read_excel(path, header=None)
# Find first row with most non-null values
header_row = raw.notna().sum(axis=1).idxmax()
df = pd.read_excel(path, header=header_row)
```

## 4. Merged Cells (openpyxl)

```python
from openpyxl import load_workbook

wb = load_workbook(path, data_only=True)
ws = wb.active

# Fill merged cell values forward
for merged in ws.merged_cells.ranges:
    top_left = ws.cell(merged.min_row, merged.min_col).value
    for row in ws.iter_rows(merged.min_row, merged.max_row,
                             merged.min_col, merged.max_col):
        for cell in row:
            cell.value = top_left   # note: read-only mode won't allow this
```

**Pandas workaround** — use `ffill` after reading:

```python
df = pd.read_excel(path)
df = df.ffill()   # forward-fill NaN from merged cells
```

## 5. Named Ranges & Tables

```python
wb = load_workbook(path, data_only=True)

# Named ranges
for name, defn in wb.defined_names.items():
    print(name, list(defn.destinations))

# Tables (ListObject)
ws = wb.active
for table in ws.tables.values():
    print(table.displayName, table.ref)
    df = pd.read_excel(path, sheet_name=ws.title,
                       usecols=table.ref, header=0)
```

## 6. Selected Columns / Rows

```python
# By column letter range
df = pd.read_excel(path, usecols="A:D,F")

# By column name
df = pd.read_excel(path, usecols=["Name", "Amount", "Date"])

# Limit rows (fast for large files)
df = pd.read_excel(path, nrows=1000)

# Skip footer rows
df = pd.read_excel(path, skipfooter=2)
```

## 7. AI-Friendly Summarization

Convert Excel to compact text for LLM context:

```python
def summarize_excel(path: str, max_rows: int = 20) -> str:
    xl = pd.ExcelFile(path)
    parts = []
    for sheet in xl.sheet_names:
        df = xl.parse(sheet)
        parts.append(f"## Sheet: {sheet} ({len(df)} rows × {len(df.columns)} cols)")
        parts.append(f"Columns: {', '.join(str(c) for c in df.columns)}")
        parts.append(f"Types:\n{df.dtypes.to_string()}")
        parts.append(f"Sample ({min(max_rows, len(df))} rows):\n{df.head(max_rows).to_string()}")
        null_pct = (df.isna().sum() / len(df) * 100).round(1)
        if null_pct.any():
            parts.append(f"Nulls (%):\n{null_pct[null_pct > 0].to_string()}")
    return "\n\n".join(parts)
```

## 8. Large File Handling

```python
# Chunked reading (no native xlsx chunk, use csv export or calamine)
import subprocess
# Convert to CSV first for streaming
subprocess.run(["python", "-c",
    "import pandas as pd; pd.read_excel('big.xlsx').to_csv('out.csv', index=False)"])

for chunk in pd.read_csv("out.csv", chunksize=10_000):
    process(chunk)
```

## 9. SheetJS (Node.js)

```bash
npm install xlsx
```

```js
const XLSX = require("xlsx");

// Read file
const wb = XLSX.readFile("data.xlsx");

// List sheets
console.log(wb.SheetNames);

// Sheet → JSON (array of objects)
const ws = wb.Sheets[wb.SheetNames[0]];
const data = XLSX.utils.sheet_to_json(ws);

// Sheet → array-of-arrays
const rows = XLSX.utils.sheet_to_json(ws, { header: 1 });

// Sheet → CSV
const csv = XLSX.utils.sheet_to_csv(ws);
```

## 10. Common Pitfalls

| Issue                    | Fix                                                                   |
| ------------------------ | --------------------------------------------------------------------- |
| Dates read as numbers    | `pd.read_excel(..., parse_dates=['col'])` or `openpyxl` cell `.value` |
| Formula values missing   | `load_workbook(data_only=True)` — shows last saved value              |
| File locked by Excel     | Close Excel first, or copy file                                       |
| `xlrd` can't open .xlsx  | Switch engine to `openpyxl`                                           |
| Merged header → NaN cols | `df.ffill(axis=1)` on header row                                      |

## Sources

- pandas `read_excel`: https://pandas.pydata.org/docs/reference/api/pandas.read_excel.html
- openpyxl tutorial: https://openpyxl.readthedocs.io/en/stable/tutorial.html
- SheetJS docs: https://docs.sheetjs.com/docs/getting-started/
