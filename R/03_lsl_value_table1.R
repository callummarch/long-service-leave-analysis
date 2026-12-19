# Table 1: value of long service leave at each jurisdiction's forfeit cliff.
# Value = weeks accrued at the forfeit cliff x full-time adult average weekly
#         ordinary time earnings (persons, original), May 2026.
#
# Input : data/raw/abs_awe/63020013A.xlsx ... 63020013H.xlsx
#         (ABS, Average Weekly Earnings, Australia, May 2026, Tables 13a-13h)
#         data/manual/lsl_rules.csv
# Output: output/table1_lsl_value_at_forfeit_cliff.csv
source("R/functions.R")
rules <- read_csv("data/manual/lsl_rules.csv", show_col_types = FALSE)

read_awe <- function(path) {
  raw <- as.data.frame(read_excel(path, sheet = "Data1", col_names = FALSE, .name_repair = "minimal"))
  header <- unlist(raw[1, ])
  col <- which(grepl("^Earnings; Persons; Full Time; Adult; Ordinary time earnings", header))
  state <- str_trim(str_match(header[col], "earnings ;\\s*(.+?)\\s*;")[, 2])
  dates <- as.Date(as.numeric(raw[11:nrow(raw), 1]), origin = "1899-12-30")
  vals <- as.numeric(raw[11:nrow(raw), col])
  tibble(state = state, series_id = raw[10, col], date = dates, awe = vals) %>% filter(!is.na(awe))
}
awe <- bind_rows(lapply(list.files("data/raw/abs_awe", pattern = "^63020013[A-H]\\.xlsx$", full.names = TRUE), read_awe))
latest <- awe %>% filter(date == max(date))
stopifnot(format(unique(latest$date), "%Y-%m") == "2026-05")

table1 <- rules %>%
  left_join(latest, by = c("jurisdiction" = "state")) %>%
  mutate(weeks_at_forfeit_cliff = round(forfeit_cliff_years * weeks_per_year, 2),
         value_at_forfeit_cliff = weeks_at_forfeit_cliff * awe,
         value_rounded = round(value_at_forfeit_cliff, -2)) %>%
  select(jurisdiction, vesting_years, pro_rata_years, forfeit_cliff_years, weeks_per_year,
         weeks_at_forfeit_cliff, awe_may_2026 = awe, series_id, value_at_forfeit_cliff, value_rounded) %>%
  arrange(jurisdiction)
write_csv(table1 %>% mutate(value_at_forfeit_cliff = round(value_at_forfeit_cliff)), "output/table1_lsl_value_at_forfeit_cliff.csv")
print(table1 %>% select(jurisdiction, weeks_at_forfeit_cliff, awe_may_2026, value_rounded), n = 8)
