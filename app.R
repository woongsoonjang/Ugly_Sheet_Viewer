library(shiny)
library(readxl)
library(DT)

# --------------------------------------------------
# Configuration
# --------------------------------------------------

FILTER_COLUMNS  <- c(1, 4, 13, 14, 18)
PREVIEW_COLUMNS <- c(1, 4, 13, 14, 18, 22)

valid_columns <- function(indices, n) {
  indices[indices >= 1 & indices <= n]
}

cell_text <- function(x) {
  text <- as.character(x)
  text[is.na(text)] <- ""
  paste(text, collapse = ", ")
}

# --------------------------------------------------
# UI
# --------------------------------------------------

ui <- fluidPage(
  tags$head(
    tags$meta(
      name = "viewport",
      content = "width=device-width, initial-scale=1"
    ),

    tags$style(HTML("
      :root {
        --page-bg: #f3f6f5;
        --surface: #ffffff;
        --text: #23332d;
        --muted: #64746d;
        --border: #dce5df;
        --accent: #285d48;
        --soft: #edf5f0;
      }

      body {
        background: var(--page-bg);
        color: var(--text);
        font-family: -apple-system, BlinkMacSystemFont,
                     'Segoe UI', Arial, sans-serif;
        font-size: 15px;
        line-height: 1.6;
      }

      .app-shell {
        max-width: 1680px;
        margin: 0 auto;
        padding: 28px 18px 40px;
      }

      .app-header {
        margin-bottom: 24px;
      }

      .app-header h1 {
        margin: 0 0 6px;
        font-size: 29px;
        font-weight: 700;
        letter-spacing: -0.5px;
      }

      .app-header p,
      .muted {
        color: var(--muted);
      }

      .app-layout {
        display: grid;
        grid-template-columns: 280px minmax(0, 1fr);
        gap: 24px;
        align-items: start;
      }

      .main-content {
        min-width: 0;
      }

      .panel-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: 12px;
        padding: 22px;
        margin-bottom: 22px;
        box-shadow: 0 3px 12px rgba(25, 45, 35, 0.035);
      }

      .section-title {
        margin: 0 0 6px;
        font-size: 19px;
        font-weight: 650;
      }

      .section-note {
        color: var(--muted);
        font-size: 13px;
        margin-bottom: 18px;
      }

      .sidebar-note {
        font-size: 13px;
        color: var(--muted);
        background: var(--soft);
        border-radius: 8px;
        padding: 12px;
        margin: 14px 0 22px;
      }

      .control-label {
        font-weight: 600;
        margin-bottom: 7px;
      }

      .form-control,
      .selectize-input {
        border-color: var(--border);
        border-radius: 7px;
        box-shadow: none;
      }

      .form-control:focus,
      .selectize-input.focus {
        border-color: var(--accent);
        box-shadow: 0 0 0 3px rgba(40, 93, 72, 0.10);
      }

      .btn-default {
        background: #fff;
        border-color: #cbd8d0;
        color: var(--accent);
        border-radius: 7px;
      }

      .btn-default:hover {
        background: var(--soft);
        border-color: var(--accent);
        color: var(--accent);
      }

      .file-status {
        margin-top: 18px;
        font-size: 13px;
        color: var(--muted);
        overflow-wrap: anywhere;
      }

      .summary-line {
        display: flex;
        flex-wrap: wrap;
        gap: 9px;
        margin: 15px 0 20px;
      }

      .summary-chip {
        display: inline-block;
        padding: 5px 11px;
        background: var(--soft);
        color: var(--accent);
        border-radius: 6px;
        font-size: 13px;
        font-weight: 600;
      }

      table.dataTable {
        font-size: 14px;
      }

      table.dataTable thead th {
        background: #f1f5f2 !important;
        color: #304b3d;
        border-bottom: 1px solid var(--border) !important;
        padding: 12px 10px !important;
        white-space: normal !important;
      }

      table.dataTable tbody td {
        padding: 11px 10px !important;
        border-top: 1px solid #edf1ee;
        vertical-align: top;
      }

      table.dataTable tbody tr {
        cursor: pointer;
      }

      table.dataTable tbody tr:hover {
        background-color: #f2f7f4 !important;
      }

      table.dataTable tbody tr.selected,
      table.dataTable tbody tr.selected td {
        background-color: #dcece2 !important;
        color: #183e2b !important;
        box-shadow: none !important;
      }

      .dataTables_wrapper .dataTables_filter,
      .dataTables_wrapper .dataTables_length,
      .dataTables_wrapper .dataTables_info,
      .dataTables_wrapper .dataTables_paginate {
        font-size: 13px;
        margin-bottom: 10px;
      }

      .detail-toolbar {
        display: grid;
        grid-template-columns: minmax(180px, 1fr) auto;
        align-items: end;
        gap: 20px;
        margin-top: 20px;
      }

      .detail-toolbar .checkbox {
        margin-bottom: 22px;
      }

      .detail-grid {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 14px;
        margin-top: 10px;
      }

      .field-card {
        border: 1px solid var(--border);
        border-radius: 9px;
        padding: 15px 17px;
        min-width: 0;
      }

      .field-card.wide {
        grid-column: 1 / -1;
      }

      .field-label {
        color: var(--muted);
        font-size: 13px;
        font-weight: 600;
        margin-bottom: 7px;
        overflow-wrap: anywhere;
      }

      .field-value {
        color: var(--text);
        font-size: 16px;
        line-height: 1.7;
        white-space: pre-wrap;
        overflow-wrap: anywhere;
      }

      .field-value.empty {
        color: #89968f;
        font-size: 14px;
      }

      .empty-state {
        padding: 38px 20px;
        background: #f8faf9;
        border: 1px dashed #cddbd2;
        border-radius: 9px;
        color: var(--muted);
        text-align: center;
      }

      @media (max-width: 1000px) {
        .app-layout {
          grid-template-columns: 235px minmax(0, 1fr);
          gap: 16px;
        }

        .panel-card {
          padding: 18px;
        }

        .detail-grid {
          grid-template-columns: 1fr;
        }
      }

      @media (max-width: 760px) {
        .app-shell {
          padding: 20px 4px;
        }

        .app-layout,
        .detail-toolbar {
          grid-template-columns: 1fr;
        }

        .detail-toolbar {
          gap: 0;
        }

        .app-header h1 {
          font-size: 25px;
        }
      }
    "))
  ),

  div(
    class = "app-shell",

    div(
      class = "app-header",
      h1("Excel Portfolio Viewer"),
      p("Upload your workbook, filter the list, and select a record to explore.")
    ),

    div(
      class = "app-layout",

      # Left: upload and filters
      div(
        class = "panel-card",

        h2(class = "section-title", "Workbook"),
        p(class = "section-note", "Choose an Excel file to get started."),

        fileInput(
          "file",
          label = NULL,
          accept = c(".xlsx", ".xls"),
          buttonLabel = "Browse...",
          placeholder = "No file selected"
        ),

        div(
          class = "sidebar-note",
          "The app reads the 'To Publish' sheet when available. ",
          "Otherwise, it reads the first sheet."
        ),

        h2(class = "section-title", "Filter records"),
        p(class = "section-note", "Leave the value as All values to show everything."),

        selectInput(
          "selected_header",
          "Filter by",
          choices = character(0)
        ),

        selectInput(
          "selected_value",
          "Value",
          choices = c("All values" = "")
        ),

        actionButton(
          "reset_filter",
          "Clear filter",
          width = "100%"
        ),

        uiOutput("file_status")
      ),

      # Right: table and details
      div(
        class = "main-content",

        div(
          class = "panel-card",

          h2(class = "section-title", "Records"),
          p(
            class = "section-note",
            "Search the list or click a row to view its complete details."
          ),

          uiOutput("summary"),
          DTOutput("data_out")
        ),

        div(
          class = "panel-card",

          h2(class = "section-title", "Record details"),
          uiOutput("selected_record"),

          div(
            class = "detail-toolbar",

            textInput(
              "detail_search",
              "Find in this record",
              placeholder = "Search field names or values..."
            ),

            checkboxInput(
              "hide_empty",
              "Hide empty fields",
              value = TRUE
            )
          ),

          uiOutput("pair_output")
        )
      )
    )
  )
)

# --------------------------------------------------
# Server
# --------------------------------------------------

server <- function(input, output, session) {

  # Read the workbook without adding an internal column
  workbook <- reactive({
    req(input$file)

    tryCatch({
      sheets <- excel_sheets(input$file$datapath)

      validate(
        need(length(sheets) > 0, "No worksheets were found.")
      )

      selected_sheet <- if ("To Publish" %in% sheets) {
        "To Publish"
      } else {
        sheets[[1]]
      }

      df <- read_excel(
        input$file$datapath,
        sheet = selected_sheet,
        .name_repair = "unique"
      )

      validate(
        need(ncol(df) > 0, "The selected worksheet has no columns.")
      )

      list(
        data = as.data.frame(df),
        sheet = selected_sheet
      )
    }, error = function(e) {
      validate(
        need(FALSE, paste("Unable to read the workbook:", conditionMessage(e)))
      )
    })
  })

  data_reactive <- reactive({
    workbook()$data
  })

  # Update available filter columns when a workbook changes
  observeEvent(data_reactive(), {
    df <- data_reactive()

    idx <- valid_columns(FILTER_COLUMNS, ncol(df))

    if (!length(idx)) {
      idx <- seq_len(ncol(df))
    }

    headers <- names(df)[idx]

    freezeReactiveValue(input, "selected_header")

    updateSelectInput(
      session,
      "selected_header",
      choices = headers,
      selected = headers[[1]]
    )
  })

  # Use encoded choices so All values, blank cells,
  # and literal Excel values cannot collide
  filter_options <- reactive({
    df <- data_reactive()
    header <- input$selected_header

    req(length(header) == 1, header %in% names(df))

    values <- as.character(df[[header]])
    values <- sort(unique(values[!is.na(values)]))

    list(
      header = header,
      values = values
    )
  })

  observeEvent(filter_options(), {
    options <- filter_options()

    labels <- options$values
    labels[trimws(labels) == ""] <- "(Blank text)"

    choices <- c(
      "All values" = "",
      setNames(
        paste0("value_", seq_along(options$values)),
        labels
      ),
      "Missing (NA)" = "missing"
    )

    freezeReactiveValue(input, "selected_value")

    updateSelectInput(
      session,
      "selected_value",
      choices = choices,
      selected = ""
    )
  })

  observeEvent(input$reset_filter, {
    freezeReactiveValue(input, "selected_value")

    updateSelectInput(
      session,
      "selected_value",
      selected = ""
    )
  })

  # Preserve original row positions separately from user data
  filtered_row_ids <- reactive({
    df <- data_reactive()
    ids <- seq_len(nrow(df))

    header <- input$selected_header
    key <- input$selected_value

    if (
      is.null(header) ||
      !header %in% names(df) ||
      is.null(key) ||
      !nzchar(key)
    ) {
      return(ids)
    }

    values <- as.character(df[[header]])

    if (identical(key, "missing")) {
      return(ids[is.na(values)])
    }

    options <- filter_options()
    position <- match(
      key,
      paste0("value_", seq_along(options$values))
    )

    if (is.na(position)) {
      return(ids)
    }

    target <- options$values[[position]]
    keep <- !is.na(values) & values == target

    ids[keep]
  })

  filtered_data <- reactive({
    data_reactive()[filtered_row_ids(), , drop = FALSE]
  })

  preview_data <- reactive({
    df <- filtered_data()

    idx <- valid_columns(PREVIEW_COLUMNS, ncol(df))

    if (!length(idx)) {
      idx <- seq_len(ncol(df))
    }

    df[, idx, drop = FALSE]
  })

  output$file_status <- renderUI({
    req(input$file)
    wb <- workbook()

    div(
      class = "file-status",
      div("File: ", input$file$name),
      div("Sheet: ", wb$sheet)
    )
  })

  output$summary <- renderUI({
    req(input$file)

    total <- nrow(data_reactive())
    shown <- nrow(filtered_data())

    div(
      class = "summary-line",
      span(
        class = "summary-chip",
        paste(format(shown, big.mark = ","), "filtered records")
      ),
      span(
        class = "summary-chip",
        paste(format(total, big.mark = ","), "total records")
      ),
      span(
        class = "summary-chip",
        paste(ncol(data_reactive()), "fields")
      )
    )
  })

  output$data_out <- renderDT({
    validate(
      need(!is.null(input$file), "Upload an Excel workbook to view records.")
    )

    datatable(
      preview_data(),
      rownames = FALSE,
      escape = TRUE,
      class = "stripe hover",
      selection = list(
        mode = "single",
        target = "row",
        selected = NULL
      ),
      options = list(
        pageLength = 8,
        lengthMenu = c(8, 15, 25, 50),
        scrollX = TRUE,
        autoWidth = TRUE,
        order = list(),
        searchHighlight = TRUE,
        language = list(
          search = "Search list:",
          lengthMenu = "Show _MENU_ rows",
          info = "_START_–_END_ of _TOTAL_ records",
          infoEmpty = "No records",
          emptyTable = "No records match the selected filter.",
          zeroRecords = "No matching records found."
        )
      )
    )
  }, server = TRUE)

  # Store the selected original row, not the table position
  selected_id <- reactiveVal(NULL)

  # Clear details whenever the underlying table changes
  observeEvent(
    list(data_reactive(), filtered_row_ids()),
    {
      selected_id(NULL)
    },
    priority = 100
  )

  observeEvent(input$data_out_rows_selected, {
    selected <- input$data_out_rows_selected
    ids <- filtered_row_ids()

    if (
      length(selected) != 1L ||
      is.na(selected) ||
      selected < 1L ||
      selected > length(ids)
    ) {
      selected_id(NULL)
      return()
    }

    selected_id(ids[[selected]])
  }, ignoreNULL = FALSE)

  selected_row <- reactive({
    id <- selected_id()
    req(!is.null(id))

    df <- data_reactive()
    req(id >= 1L, id <= nrow(df))

    df[id, , drop = FALSE]
  })

  output$selected_record <- renderUI({
    id <- selected_id()

    if (is.null(id)) {
      return(
        p(
          class = "section-note",
          "Select a record from the table above."
        )
      )
    }

    row <- selected_row()
    title <- cell_text(row[[1]])

    if (!nzchar(trimws(title))) {
      title <- "Untitled record"
    }

    p(
      class = "section-note",
      paste0(title, " · Data row ", id)
    )
  })

  output$pair_output <- renderUI({
    if (is.null(selected_id())) {
      return(
        div(
          class = "empty-state",
          "Click a row in the records table to view its details."
        )
      )
    }

    row <- selected_row()
    headers <- names(row)
    values <- vapply(row, cell_text, character(1))

    keep <- rep(TRUE, length(headers))

    if (isTRUE(input$hide_empty)) {
      keep <- keep & nzchar(trimws(values))
    }

    query <- input$detail_search

    if (!is.null(query) && nzchar(trimws(query))) {
      query <- tolower(trimws(query))

      keep <- keep & (
        grepl(query, tolower(headers), fixed = TRUE) |
        grepl(query, tolower(values), fixed = TRUE)
      )
    }

    indices <- which(keep)

    if (!length(indices)) {
      return(
        div(
          class = "empty-state",
          "No fields match the current search or display settings."
        )
      )
    }

    cards <- lapply(indices, function(i) {
      value <- values[[i]]
      empty <- !nzchar(trimws(value))

      wide <- nchar(value) > 140L ||
        grepl("\n", value, fixed = TRUE)

      div(
        class = if (wide) "field-card wide" else "field-card",

        div(
          class = "field-label",
          headers[[i]]
        ),

        div(
          class = if (empty) "field-value empty" else "field-value",
          if (empty) "Not provided" else value
        )
      )
    })

    div(
      class = "detail-grid",
      do.call(tagList, cards)
    )
  })
}

shinyApp(ui, server)
