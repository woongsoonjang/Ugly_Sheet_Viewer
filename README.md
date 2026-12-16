# Excel Portfolio Viewer

A read-only R Shiny application for exploring Excel workbooks through a searchable record table and a clean, card-based detail view.

Upload a workbook, filter records, and select a row to inspect every field without scrolling across a wide spreadsheet.

## Features

- Upload `.xlsx` and `.xls` workbooks.
- Automatically read the `To Publish` worksheet, or the first worksheet if that name is not present.
- Filter records using a configurable set of columns.
- Select all values, individual values, blank text, or missing values (`NA`).
- Search, sort, and paginate a preview table.
- Select one record to display all its fields.
- Search field names and values within the selected record.
- Hide empty fields.
- Display long or multiline values in full-width cards.
- Adapt the layout to narrower screens.

## Requirements

- R installed on your computer.
- RStudio is optional.
- The `shiny`, `readxl`, and `DT` packages.
- Internet access for package installation and for downloading the app from GitHub.
- Git is required only if you choose the Git clone method.

The app uses custom CSS embedded in `app.R`; no additional theme package is required.

## Quick Start: Run from GitHub

Install the required packages in an R console (only once):

```r

required_packages <- c("shiny", "readxl", "DT")

missing_packages <- setdiff(
  required_packages,
  rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  install.packages(
    missing_packages,
    repos = "https://cloud.r-project.org"
  )
}


```

Then download and launch the app:

```r
shiny::runGitHub(
  repo = "woongsoonjang/Ugly_Sheet_Viewer",
  ref = "main",
  launch.browser = TRUE
)
```

## Prepare Your Excel Workbook

### Worksheet selection

The app follows these rules:

1. Read the worksheet named exactly `To Publish`, if present.
2. Otherwise, read the first worksheet.

There is currently no worksheet selector in the interface.

### Expected structure

The app reads the sheet directly with `read_excel()`, using the first row as column names:

- One column per field.
- One row per record after the header.
- A single header row.

If the worksheet contains introductory text or titles above the table, clean the sheet or modify the `read_excel()` call with suitable `skip` or `range` arguments. The app does not automatically normalize merged cells or multirow headers.

Blank or duplicate column names are repaired using `.name_repair = "unique"`.

### Default columns

| Purpose | Column positions |
| --- | --- |
| Available filter fields | 1, 4, 13, 14, 18 |
| Preview table | 1, 4, 13, 14, 18, 22 |
| Selected-record title | Value in the first column |
| Detail cards | All columns |

Positions are one-based. Positions beyond the number of available columns are ignored.

## Using the App

### 1. Upload a workbook

Use **Browse...** under **Workbook** to select an Excel file. The sidebar displays the uploaded filename and the selected worksheet.

### 2. Filter records

Under **Filter records**:

- **Filter by** chooses the field to filter.
- **Value** chooses the matching value.
- **All values** disables the value filter.
- **(Blank text)** represents an empty or whitespace-only string.
- **Missing (NA)** selects missing values.
- **Clear filter** resets the value to **All values** without changing the selected filter field.

Changing the filter field resets the selected value. Only one dropdown field filter is active at a time.

Blank Excel cells may be read as `NA`; blank text and missing values are separate conditions. If multiple distinct whitespace-only strings exist, they can appear as separate choices with the same `(Blank text)` label. Literal cell values matching the special display labels can also produce visually duplicate labels.

### 3. Explore the table

In **Records**:

- Use **Search list** to search the columns displayed in the preview table.
- Click column headings to sort.
- Choose 8, 15, 25, or 50 rows per page.
- Use pagination to move between pages.
- Scroll horizontally when necessary.
- Click a row to display its complete details.

The summary badges have different scopes:

| Badge | Meaning |
| --- | --- |
| `filtered records` | Number of records after the sidebar dropdown filter |
| `total records` | Total number of records read from the worksheet |
| `fields` | Total number of columns read from the worksheet |

The table's own search result count appears below the table. **Search list** does not change the `filtered records` badge.

### 4. Read record details

After selecting a row:

- Use **Find in this record** to search field names or values in that record.
- Use **Hide empty fields** to hide blank or missing values.
- Short values appear in a two-column card layout on wider screens.
- Values longer than 140 characters, or containing a newline, span the full card grid.
- Narrower screens use a single-column detail layout.

The detail search does not filter the records table. Its search text and the empty-field setting remain active when you select another record.

`Data row` is the one-based position in the imported data, excluding the header. It is not the physical Excel worksheet row number.

## Internal Use Only and Disclaimer

This application is intended solely for internal use by our team and is not intended for public distribution or external use.

The application is provided “as is,” without warranties of any kind regarding its accuracy, reliability, completeness, or suitability for any particular purpose. Users are responsible for reviewing and validating all outputs before using them in analyses, reports, or decisions.

The developers and our team disclaim liability for any errors, omissions, losses, damages, or other consequences arising from the use of this application or reliance on its outputs.
