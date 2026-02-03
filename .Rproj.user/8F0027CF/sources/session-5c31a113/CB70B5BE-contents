# Quick test script to verify the setup works
#
# This tests the report generation with dummy data (no Google Sheets needed)

cat("═══════════════════════════════════════════════════════════\n")
cat("  Testing Report Generation\n")
cat("═══════════════════════════════════════════════════════════\n\n")

# Check if required packages are installed
cat("📦 Checking packages...\n")

packages <- c("ggplot2", "dplyr", "jsonlite", "tidyr", "gt", "quarto", "here")
missing <- c()

for (pkg in packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    missing <- c(missing, pkg)
    cat(paste0("   ✗ ", pkg, " NOT installed\n"))
  } else {
    cat(paste0("   ✓ ", pkg, "\n"))
  }
}

if (length(missing) > 0) {
  stop("\n❌ Missing packages! Run: Rscript setup.R\n\n")
}

cat("\n✅ All packages installed!\n\n")

# Check if dummy data exists
cat("📄 Checking dummy data...\n")
if (!file.exists(here("data", "test", "dummy_data.json"))) {
  stop("   ✗ dummy_data.json not found\n\n")
}
cat("   ✓ dummy_data.json exists\n\n")

# Try to render the report
cat("📝 Rendering test report with dummy data...\n\n")

library(quarto)

tryCatch({
  quarto_render(
    input = here("marketing-performance.qmd"),
    output_file = "test_report.html",
    execute_params = list(use_dummy = TRUE)
  )
  
  target_path <- here("data", "test", "test_report.html")
  
  file.rename("test_report.html", target_path)

  cat("\n✅ Test successful! Report generated as test_report.html\n\n")
  cat("═══════════════════════════════════════════════════════════\n")
  cat("  Setup is working correctly! 🎉\n")
  cat("═══════════════════════════════════════════════════════════\n\n")

  cat("Next steps:\n")
  cat("1. Create a Google Sheet with your data (see GOOGLE_SHEETS_TEMPLATE.md)\n")
  cat("2. Run: Rscript generate_report.R \"YOUR_SHEET_URL\"\n\n")

}, error = function(e) {
  stop("\n❌ Error rendering report:\n   ", e$message, call. = FALSE)
})
