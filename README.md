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

Install the required packages in an R console:

```r
install.packages(c("shiny", "readxl", "DT"))
```

Then download and launch the app:

```r
shiny::runGitHub(
  repo = "YOUR_GITHUB_USERNAME/YOUR_REPOSITORY_NAME",
  ref = "HEAD",
  launch.browser = TRUE
)
```

Replace `YOUR_GITHUB_USERNAME` and `YOUR_REPOSITORY_NAME` with the actual repository owner and repository name. These are placeholders, not an existing app repository.

`ref = "HEAD"` uses the repository's default branch. The repository must contain `app.R` at its root unless you supply `subdir`.

> Running from GitHub downloads the application code and executes it in your local R session. It does not host the app on GitHub or remove the requirement to install R and the app's dependencies. Only run code from repositories you trust.

### Run from a specific branch, tag, or commit

Set `ref` to an existing reference in your repository:

```r
shiny::runGitHub(
  repo = "YOUR_GITHUB_USERNAME/YOUR_REPOSITORY_NAME",
  ref = "YOUR_BRANCH_TAG_OR_COMMIT",
  launch.browser = TRUE
)
```

Using a release tag or commit can help collaborators run the same code revision. Package versions must be managed separately if a fully reproducible environment is required.

### Run an app stored in a subfolder

For this repository structure:

```text
YOUR_REPOSITORY_NAME/
├── README.md
└── app/
    └── app.R
```

Run:

```r
shiny::runGitHub(
  repo = "YOUR_GITHUB_USERNAME/YOUR_REPOSITORY_NAME",
  ref = "HEAD",
  subdir = "app",
  launch.browser = TRUE
)
```

The examples above assume a publicly accessible repository. For a private repository, clone it using your organization's approved Git authentication method and run the local copy instead.

## Alternative Installation Methods

### Option 1: Clone with Git

In a terminal:

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/YOUR_REPOSITORY_NAME.git
cd YOUR_REPOSITORY_NAME
```

Then open R in that directory and run:

```r
install.packages(c("shiny", "readxl", "DT")) # First-time setup only
shiny::runApp(".", launch.browser = TRUE)
```

If `app.R` is in an `app` subfolder:

```r
shiny::runApp("app", launch.browser = TRUE)
```

To update the cloned code later, run `git pull` from the repository directory before restarting the app. Resolve any local changes before updating.

### Option 2: Download ZIP

1. Open the repository on GitHub.
2. Select **Code > Download ZIP**.
3. Extract the archive.
4. Open R or RStudio.
5. Install the required packages if needed.
6. Run the directory containing `app.R`:

```r
shiny::runApp(
  "path/to/extracted-repository",
  launch.browser = TRUE
)
```

### Option 3: Run an existing local copy

Save the application code as `app.R` in a project folder:

```text
excel-portfolio-viewer/
├── app.R
└── README.md
```

Set that folder as the working directory and run:

```r
shiny::runApp()
```

In RStudio, you can also open `app.R` and select **Run App**. Stop the app using the R console's stop control or interrupt command.

## Publish the Source Code on GitHub

For maintainers setting up a repository:

1. Create a GitHub repository.
2. Add the complete application code as `app.R` at the repository root.
3. Add this `README.md` alongside it.
4. Commit the files to the default branch.
5. Replace the placeholders in the launch examples with your actual repository details.
6. Test the `shiny::runGitHub()` command from a fresh R session with the dependencies installed.

Do not commit confidential workbooks, credentials, or other sensitive data. This app asks users to select a workbook at runtime; a sample workbook is not required in the repository.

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

## Configuration

### Change filter and preview columns

Edit these constants near the top of `app.R`:

```r
FILTER_COLUMNS  <- c(1, 4, 13, 14, 18)
PREVIEW_COLUMNS <- c(1, 4, 13, 14, 18, 22)
```

These settings use positions rather than names. Reordering the workbook columns changes which fields are used.

### Change the default page size

Edit the table options in `output$data_out`:

```r
pageLength = 8,
lengthMenu = c(8, 15, 25, 50)
```

### Change the full-width text threshold

Edit the condition in `output$pair_output`:

```r
wide <- nchar(value) > 140L ||
  grepl("\n", value, fixed = TRUE)
```

### Customize the appearance

Edit the CSS variables inside `tags$style()`:

```css
:root {
  --page-bg: #f3f6f5;
  --surface: #ffffff;
  --text: #23332d;
  --muted: #64746d;
  --border: #dce5df;
  --accent: #285d48;
  --soft: #edf5f0;
}
```

Other useful selectors:

| Selector | Controls |
| --- | --- |
| `.app-layout` | Sidebar and main-content widths |
| `.detail-grid` | Detail-card columns and spacing |
| `.field-value` | Detail-value typography |
| `@media` rules | Responsive layout breakpoints |

## How It Works

```text
Upload workbook
    |
Choose worksheet and read data
    |
Build filter choices
    |
Filter using original data-row positions
    |
Display configured preview columns
    |
Map selected table row to the original data row
    |
Render every field as a detail card
```

Original row positions are tracked separately instead of inserting a `row_id` column into the uploaded data. This avoids overwriting a user-provided column with that name.

The preview table uses `escape = TRUE`, and detail values are rendered as text rather than inserted as executable HTML.

## Scope and Limitations

- Read-only: the app does not edit or save the source workbook.
- Excel formatting, cell colors, merged layouts, and original column widths are not reproduced.
- The app does not calculate or recalculate Excel formulas.
- No built-in authentication, role-based permissions, or audit logging.
- No download or export controls.
- No workbook merging or simultaneous multisheet browsing.
- No dedicated type-specific display formatting for currencies, percentages, or other specialized values.
- `server = TRUE` enables DT's server-side table processing, but the worksheet is still loaded into R memory. Large workbooks require separate performance testing.
- Upload-size limits and access policies depend on the execution or deployment environment.

### Source sharing versus hosting

GitHub launch instructions in this README describe running the app on the user's own computer. They do not provide a hosted application URL.

When running locally, the workbook is processed by the local R session; the app code contains no step that commits the workbook to GitHub. If deployed to a remote Shiny environment, uploaded workbooks are processed on that server instead. Review the hosting environment's security and retention policies before uploading sensitive data.

## Troubleshooting

| Problem | What to check |
| --- | --- |
| Required package is missing | Run `install.packages(c("shiny", "readxl", "DT"))`. |
| GitHub download fails or returns not found | Replace both placeholders; verify repository visibility, network access, and the requested reference. |
| GitHub download works but the app is not found | Confirm `app.R` is at the repository root, or set `subdir` to its folder. |
| A private repository cannot be downloaded | Authenticate and clone using an approved Git workflow, then run the local copy. |
| Unexpected worksheet is displayed | Check whether a worksheet named exactly `To Publish` exists. |
| Column names look incorrect | Confirm the first row contains the actual headers. |
| A field is absent from the preview table | Review `PREVIEW_COLUMNS`; all fields are available in the detail view. |
| A field is absent from the filter menu | Review `FILTER_COLUMNS`. |
| Detail cards seem to be missing | Clear the detail search and disable **Hide empty fields**. |
| Blank cells do not match the filter | Try **Missing (NA)** and **(Blank text)** separately. |
| Workbook cannot be read | Check file integrity, password protection, and whether the extension matches its actual format. |
| No records appear | Clear the sidebar filter and the table search. |

## Development Checklist

Before sharing or deploying the app, test with representative workbooks:

- Upload and workbook replacement.
- Expected worksheet selection.
- Workbooks with fewer than 22 columns.
- Empty and duplicate headers.
- Missing values, blank text, dates, and multiline text.
- Filter changes followed by row selection.
- Table search, sorting, pagination, and row selection in combination.
- Detail search and empty-field visibility.
- Narrow-screen layouts.
- Correct detail-to-record mapping after a workbook or filter change.

For reproducible deployments, add dependency management and record the R and package versions used for testing.
