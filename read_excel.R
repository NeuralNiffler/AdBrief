# Excel Integration for Marketing Performance Reports
# This script reads data from Excel files and converts it to the format expected by the Quarto report

library(openxlsx)
library(dplyr)
library(purrr)

# Function to read and transform Excel file data
read_marketing_data_excel <- function(file_path) {

  # Check if file exists
  if (!file.exists(file_path)) {
    stop(paste("File not found:", file_path))
  }

  # Read the different sheets/tabs
  client_info <- read.xlsx(file_path, sheet = "Client Info")
  daily_stats <- read.xlsx(file_path, sheet = "Daily Stats")
  channel_performance <- read.xlsx(file_path, sheet = "Channel Performance")
  funnel_data <- read.xlsx(file_path, sheet = "Funnel Data")

  # Calculate summary metrics
  total_spend <- sum(channel_performance$spend, na.rm = TRUE)
  total_clicks <- sum(daily_stats$clicks, na.rm = TRUE)

  # Build the data structure matching the JSON/GSheets format
  report_data <- list(
    client_name = client_info$client_name[1],
    report_period = client_info$report_period[1],

    summary = list(
      total_spend = total_spend,
      total_clicks = total_clicks,
      prev_month_clicks = client_info$prev_month_clicks[1],
      roi = client_info$roi[1]
    ),

    daily_stats = daily_stats %>%
      select(date, clicks, cost) %>%
      mutate(date = as.character(date)) %>%
      as.list() %>%
      transpose(),

    channel_performance = channel_performance %>%
      select(channel, spend, revenue) %>%
      as.list() %>%
      transpose(),

    funnel_data = funnel_data %>%
      select(stage, count) %>%
      as.list() %>%
      transpose()
  )

  return(report_data)
}
