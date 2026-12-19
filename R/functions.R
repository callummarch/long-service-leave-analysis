# Helper functions shared by the analysis scripts.
suppressPackageStartupMessages({
  library(readxl); library(dplyr); library(tidyr); library(readr); library(stringr)
})

# Read one ABS TableBuilder Excel download into a long data frame.
# Each wafer (state) is its own sheet named "Data N. <state>"; the matching
# "RSE N. <state>" sheet holds relative standard errors.
# Returns: state, label1, label2 (NA if one row variable), year, value
read_tablebuilder <- function(path, type = c("Data", "RSE")) {
  type <- match.arg(type)
  sheets <- excel_sheets(path)
  sheets <- sheets[startsWith(sheets, paste0(type, " "))]
  bind_rows(lapply(sheets, function(sh) {
    raw <- read_excel(path, sheet = sh, col_names = FALSE, .name_repair = "minimal")
    raw <- as.data.frame(raw, stringsAsFactors = FALSE)
    names(raw) <- paste0("c", seq_along(raw))
    # Wafer name is the row just above "Reference year"
    yr_row <- which(raw$c1 == "Reference year")[1]
    state <- raw$c1[yr_row - 1]
    yr_cols <- which(grepl("^February \\d{4}$", unlist(raw[yr_row, ])))
    years <- as.integer(sub("February ", "", unlist(raw[yr_row, yr_cols])))
    lab_cols <- setdiff(2:(min(yr_cols) - 1), integer(0))
    end_row <- which(grepl("^Data source", raw$c1))[1] - 1
    body <- raw[(yr_row + 2):end_row, c(lab_cols, yr_cols), drop = FALSE]
    names(body) <- c(paste0("label", seq_along(lab_cols)), years)
    body <- body %>% fill(starts_with("label"), .direction = "down")
    if (!"label2" %in% names(body)) body$label2 <- NA_character_
    body %>%
      pivot_longer(as.character(years), names_to = "year", values_to = "value") %>%
      mutate(state = state, year = as.integer(year), value = as.numeric(value)) %>%
      select(state, label1, label2, year, value)
  }))
}
