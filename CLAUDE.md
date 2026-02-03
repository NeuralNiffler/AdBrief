# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Quarto-based R project that generates marketing performance reports. The system processes JSON data containing marketing metrics (clicks, spend, revenue, conversions) and produces visualizations and summary statistics for client reporting.

## Key Commands

### Setup

``` bash
# Install all required R packages (run once)
Rscript setup.R
```

### Generate Reports

``` bash
# Test mode with dummy JSON data
Rscript generate_report.R --test

# Test mode with dummy Excel data
Rscript generate_report.R --test --format xlsx

# From local Excel file (primary workflow)
Rscript generate_report.R --file ./data/client_data.xlsx

# From local JSON file
Rscript generate_report.R --file ./data/client_data.json

# With custom output filename
Rscript generate_report.R --file data.xlsx --output client_report_jan2025.html

# Direct Quarto render (uses test mode with JSON by default)
quarto render marketing-performance.qmd
```

### Development

``` bash
# Preview with live reload
quarto preview marketing-performance.qmd
```

The project uses RStudio. Open `marketing-performance.Rproj` to work in the RStudio IDE with proper project settings.

### Testing

Das Integrationstesting wird durch einen Menschen durchgeführt. Du must nur allfällige Unit Tests durchführen.

## Architecture

### Data Flow

**Production (Excel/JSON File):**
1. **Input**: Client data in Excel file (4 tabs: Client Info, Daily Stats, Channel Performance, Funnel Data) or JSON file
2. **Integration**: `read_excel.R` reads Excel files via `openxlsx` package and converts to internal data structure
3. **Orchestration**: `generate_report.R` coordinates reading data and rendering
4. **Processing**: R code chunks in `.qmd` file parse data and transform for visualization
5. **Output**: HTML report with visualizations and tables

**Development (Dummy Data):** 1. **Input**: `dummy_data.json / dummy_data.xlsx` (test data matching production structure) 2. **Processing**: Direct JSON parsing in `.qmd` file 3. **Output**: HTML report for testing

### Main Components

**generate_report.R**: Main automation script
- Accepts command-line arguments: `--test`, `--file`, `--format`, `--output`
- Calls `read_excel.R` to load and transform Excel data
- Supports both test mode (dummy data) and production mode (client files)
- Invokes Quarto rendering with parameters
- Provides user-friendly console output

**read_excel.R**: Excel integration layer
- `read_marketing_data_excel()`: Reads Excel files with 4 tabs (Client Info, Daily Stats, Channel Performance, Funnel Data)
- Transforms Excel sheets into the internal data structure
- Uses `openxlsx::read.xlsx()` for data loading
- Calculates summary metrics (`total_spend` from channel data, `total_clicks` from daily data)

**marketing-performance.qmd**: The main Quarto document containing: - Data ingestion from JSON (currently from `dummy_data.json`, designed to accept `params$raw_data` in production) - Four main visualizations: 1. **Click Development Chart**: Time series area/line chart showing daily clicks with trend line 2. **Channel Efficiency**: Grouped bar chart comparing spend vs revenue per channel 3. **Funnel Metrics Table**: GT table showing cost-per-unit at each stage (CPM → CPC → CPL → CAC) 4. **Management Summary**: Dynamic text with inline R calculations showing traffic growth and CPC analysis

**dummy_data.json / dummy_data.xlsx**: Test data files with required structure:
- `client_name`, `report_period`
- `summary`: `total_spend`, `total_clicks`, `prev_month_clicks`, `roi`
- `daily_stats`: Array/table of `{date, clicks, cost}` objects
- `channel_performance`: Array/table of `{channel, spend, revenue}` objects
- `funnel_data`: Array/table of `{stage, count}` objects for the conversion funnel

**Important**: `total_spend` should equal the sum of `channel_performance$spend`, as channel data represents complete monthly budgets while daily stats may be incomplete.

### R Libraries Used

-   `ggplot2`: All visualizations (area charts, bar charts)
-   `dplyr`: Data manipulation and filtering
-   `jsonlite`: JSON parsing with `fromJSON()` (for JSON input files)
-   `tidyr`: Data reshaping (especially `pivot_longer()` for channel chart)
-   `gt`: Professional table formatting with styling
-   `openxlsx`: Excel file reading with `read.xlsx()`
-   `quarto`: Programmatic report rendering with `quarto_render()`
-   `here`: Path management for portable file references
-   `purrr`: Data transformation with `transpose()` for list conversions

### Quarto Parameters

The report accepts three parameters in the YAML header:

``` yaml
params:
  mode: "test"          # "test" for dummy data, "prod" for production data
  format: "json"        # "json" or "xlsx" (used in test mode)
  raw_data: NULL        # Data structure (only used in prod mode, passed by generate_report.R)
```

When rendering programmatically:

``` r
# Production mode with external data
quarto_render(
  "marketing-performance.qmd",
  execute_params = list(
    mode = "prod",
    raw_data = data_from_file
  )
)

# Test mode with dummy JSON
quarto_render(
  "marketing-performance.qmd",
  execute_params = list(mode = "test", format = "json")
)

# Test mode with dummy Excel
quarto_render(
  "marketing-performance.qmd",
  execute_params = list(mode = "test", format = "xlsx")
)
```

## Code Conventions

### Quarto Chunk Options

All chunks use:

``` r
#| echo: false          # Hide code in output
#| message: false       # Suppress R messages
#| warning: false       # Suppress R warnings
```

Chart chunks additionally specify:

``` r
#| fig-width: 8
#| fig-height: 4
```

### Color Scheme

-   Primary blue: `#3498db` (area fill), `#2980b9` (lines/points)
-   Success green: `#27ae60` (revenue), `#d5f5e3` (highlight background)
-   Alert red: `#c0392b` (spend)
-   Neutral gray: `#95a5a6` (trend lines), `#7f8c8d` (axis text)

### Swiss Formatting

-   Thousand separator: `'` (apostrophe, not comma)
-   Decimal separator: `.` (period)
-   Currency: `CHF` prefix in tables

## Excel/JSON Integration

### Template Structure

Clients provide data via Excel files with 4 tabs (or JSON files with equivalent structure):

1.  **Client Info** (single row in Excel, object in JSON):
    -   `client_name`, `report_period`, `prev_month_clicks`, `roi`
2.  **Daily Stats** (multiple rows in Excel, array in JSON):
    -   `date`, `clicks`, `cost`
    -   One row per day (typically 28-31 days, but can be partial for testing)
3.  **Channel Performance** (multiple rows in Excel, array in JSON):
    -   `channel`, `spend`, `revenue`
    -   One row per marketing channel (Google Ads, Meta, LinkedIn, etc.)
    -   **Important**: The sum of all `spend` values equals `total_spend`
4.  **Funnel Data** (4 rows in Excel, array in JSON):
    -   `stage`, `count`
    -   Must include exactly: "1. Impressions", "2. Clicks", "3. Leads", "4. Sales"

### Data Transformation

`read_excel.R` transforms Excel files into the internal data structure:
- Reads 4 separate sheets using `openxlsx::read.xlsx()`
- Calculates summary metrics:
  - `total_spend` = sum of `channel_performance$spend` (complete monthly budget)
  - `total_clicks` = sum of `daily_stats$clicks`
- Converts dataframes to nested lists matching the `dummy_data.json` structure
- Uses `purrr::transpose()` to convert rows to list of objects

For JSON files:
- Direct parsing with `jsonlite::fromJSON(simplifyVector = FALSE)`
- No transformation needed as structure already matches expected format

## Scalability Notes

**Current implementation (Phase 1):**
- Manual execution per client: `Rscript generate_report.R --file client_data.xlsx`
- Suitable for 1-20 clients with manual workflow
- Clients provide Excel or JSON files via email/file sharing

**Future phases:**
- **Phase 2**: Web form interface for direct Excel/CSV upload
- **Phase 3**: Direct API integration with Google Ads, Meta Ads, LinkedIn APIs for zero-touch automation
- **Phase 4**: Batch processing for multiple clients with automated delivery
