# Setup script - Install all required R packages
#
# Run this once before using the report generator:
#   Rscript setup.R

cat("═══════════════════════════════════════════════════════════\n")
cat("  Marketing Performance Report - Setup\n")
cat("═══════════════════════════════════════════════════════════\n\n")

# List of required packages
packages <- c(
  "here",           # Utility
  "ggplot2",           # Visualizations
  "dplyr",             # Data manipulation
  "jsonlite",          # JSON handling
  "tidyr",             # Data reshaping
  "gt",                # Beautiful tables
  "googlesheets4",     # Google Sheets integration
  "quarto"             # Quarto rendering
)

cat("📦 Checking and installing required packages...\n\n")

for (pkg in packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    cat(paste0("   Installing ", pkg, "...\n"))
    install.packages(pkg, repos = "https://cloud.r-project.org/", quiet = TRUE)
  } else {
    cat(paste0("   ✓ ", pkg, " already installed\n"))
  }
}

cat("\n✅ All packages installed!\n\n")

cat("═══════════════════════════════════════════════════════════\n")
cat("  Next Steps:\n")
cat("═══════════════════════════════════════════════════════════\n\n")

cat("1. Create a Google Sheet with your data\n")
cat("   - See GOOGLE_SHEETS_TEMPLATE.md for structure\n\n")

cat("2. Generate your first report:\n")
cat('   Rscript generate_report.R "YOUR_GOOGLE_SHEET_URL"\n\n')

cat("3. The report will be saved as marketing-performance.html\n\n")

cat("═══════════════════════════════════════════════════════════\n")
