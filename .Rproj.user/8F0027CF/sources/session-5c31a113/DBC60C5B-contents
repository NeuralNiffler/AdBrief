#!/usr/bin/env Rscript
# Main script to generate marketing performance reports
#
# Modes:
#   Test:  Rscript generate_report.R --test [--format json|xlsx]
#   File:  Rscript generate_report.R --file path/to/data.json|xlsx [--output name.html]

library(quarto)

# Source the data readers
source("read_excel.R")

# Parse command line arguments
parse_args <- function(args) {
  list_args <- list(
    test = FALSE,
    format = "json",
    file = NULL,
    sheet = NULL,
    output = "marketing-performance.html"
  )

  i <- 1
  while (i <= length(args)) {
    if (args[i] == "--test") {
      list_args$test <- TRUE
    } else if (args[i] == "--format") {
      i <- i + 1
      list_args$format <- args[i]
    } else if (args[i] == "--file") {
      i <- i + 1
      list_args$file <- args[i]
    } else if (args[i] == "--sheet") {
      i <- i + 1
      list_args$sheet <- args[i]
    } else if (args[i] == "--output") {
      i <- i + 1
      list_args$output <- args[i]
    }
    i <- i + 1
  }
  return(list_args)
}

args <- commandArgs(trailingOnly = TRUE)

if (length(args) == 0) {
  cat("Usage: Rscript generate_report.R [OPTIONS]\n\n")
  cat("Options:\n")
  cat("  --test                    Test mode with dummy data\n")
  cat("  --format json|xlsx        Data format: json (default) or xlsx\n")
  cat("  --file <path>             Load from local file (auto-detects .json or .xlsx)\n")
  cat("  --sheet <url>             Load from Google Sheets URL\n")
  cat("  --output <filename.html>  Output filename (default: marketing-performance.html)\n\n")
  cat("Examples:\n")
  cat("  Rscript generate_report.R --test\n")
  cat("  Rscript generate_report.R --test --format xlsx\n")
  cat("  Rscript generate_report.R --file ./data/client_data.xlsx\n")
  cat("  Rscript generate_report.R --file ./data/client_data.json\n")
  cat('  Rscript generate_report.R --sheet "https://docs.google.com/spreadsheets/d/..."\n')
  cat("  Rscript generate_report.R --file data.xlsx --output client_report_jan2025.html\n")
  quit(status = 1)
}

parsed <- parse_args(args)

cat("═══════════════════════════════════════════════════════════\n")
cat("  Marketing Performance Report Generator\n")
cat("═══════════════════════════════════════════════════════════\n\n")

# Load data based on mode
report_data <- tryCatch({
  if (parsed$test) {
    # Test mode with dummy data
    cat("📋 Test Mode - Using dummy data\n")
    if (parsed$format == "xlsx") {
      cat("   Format: Excel (data/test/dummy_data.xlsx)\n\n")
      read_marketing_data_excel("data/test/dummy_data.xlsx")
    } else {
      cat("   Format: JSON (data/test/dummy_data.json)\n\n")
      jsonlite::fromJSON("data/test/dummy_data.json", simplifyVector = FALSE)
    }
  } else if (!is.null(parsed$file)) {
    # File mode
    cat("📁 File Mode\n")
    cat(paste0("   File: ", parsed$file, "\n\n"))

    # Determine file type by extension
    if (grepl("\\.xlsx$", parsed$file, ignore.case = TRUE)) {
      read_marketing_data_excel(parsed$file)
    } else if (grepl("\\.json$", parsed$file, ignore.case = TRUE)) {
      jsonlite::fromJSON(parsed$file, simplifyVector = FALSE)
    } else {
      stop("Unsupported file format. Use .json or .xlsx")
    }
  }  else {
    stop("Please specify one of: --test, --file, or --sheet")
  }
}, error = function(e) {
  cat("\n❌ Error loading data:\n")
  cat(paste0("   ", e$message, "\n\n"))
  quit(status = 1)
})

cat("✅ Data loaded successfully!\n")
cat(paste0("   Client: ", report_data$client_name, "\n"))
cat(paste0("   Period: ", report_data$report_period, "\n"))
cat(paste0("   Total Clicks: ", report_data$summary$total_clicks, "\n"))
cat(paste0("   Total Spend: CHF ", round(report_data$summary$total_spend, 2), "\n\n"))

cat("📝 Rendering Quarto report...\n\n")

# Render the report with the data
tryCatch({
  quarto_render(
    input = "marketing-performance.qmd",
    output_file = parsed$output,
    execute_params = list(
      mode = "prod",
      format = "json",
      raw_data = report_data
    )
  )

  cat("\n✅ Report generated successfully!\n")
  cat(paste0("   Output: ", parsed$output, "\n\n"))

  cat("═══════════════════════════════════════════════════════════\n")
  cat("  Done! 🎉\n")
  cat("═══════════════════════════════════════════════════════════\n")
}, error = function(e) {
  cat("\n❌ Error rendering report:\n")
  cat(paste0("   ", e$message, "\n\n"))
  quit(status = 1)
})
