# Graph 1 and the "one in four" figure:
# share of employees whose time with their current employer is at or above
# their jurisdiction's long service leave forfeit cliff (7 or 10 years).
#
# Input : data/raw/abs_tablebuilder/A_employees_7yr_10yr_split_by_state_2015-2026.xlsx
#         (ABS TableBuilder, Participation, Job Search and Mobility 2015-2026;
#          saved table "LSL_A_employees_7yr_10yr_split_by_state_2015-2026")
# Output: output/graph1_shares_by_state_year.csv
#         output/graph1_feb2026.csv
#         output/graph1.png
source("R/functions.R")
suppressPackageStartupMessages(library(ggplot2))

rules <- read_csv("data/manual/lsl_rules.csv", show_col_types = FALSE)
a <- read_tablebuilder("data/raw/abs_tablebuilder/A_employees_7yr_10yr_split_by_state_2015-2026.xlsx") %>%
  filter(state != "Total")

# Rows: Seven year split (label1) nested with Ten year split (label2).
# Months of tenure: "83 or less" = 0-83, "More than 83 to 167" = 84-167, "More than 167" = 168+
#                   "Less than 120" = 0-119, "120 to less than 240" = 120-239, "240 or more" = 240+
# Past 7 years  = all cells with Seven year split >= 84 months (excluding the Total block)
# Past 10 years = Total block, Ten year split >= 120 months
# Employees     = Total block, all three Ten year split categories
shares <- a %>%
  group_by(state, year) %>%
  summarise(
    employees = sum(value[label1 == "Total"]),
    past_7  = sum(value[label1 %in% c("More than 83 to 167", "More than 167")]),
    past_10 = sum(value[label1 == "Total" & label2 %in% c("120 to less than 240", "240 or more")]),
    .groups = "drop") %>%
  left_join(rules %>% select(jurisdiction, abbrev, forfeit_cliff_years), by = c("state" = "jurisdiction")) %>%
  mutate(past_own_cliff = if_else(forfeit_cliff_years == 7, past_7, past_10),
         share_past_7 = past_7 / employees,
         share_past_10 = past_10 / employees,
         share_past_own_cliff = past_own_cliff / employees)

# Aggregates: sum counts across states, then divide (not an average of shares)
agg <- function(df, label) df %>% group_by(year) %>%
  summarise(state = label, employees = sum(employees), past_own_cliff = sum(past_own_cliff), .groups = "drop") %>%
  mutate(share_past_own_cliff = past_own_cliff / employees)
groups <- bind_rows(
  agg(filter(shares, forfeit_cliff_years == 7), "Seven-year cliff jurisdictions"),
  agg(filter(shares, forfeit_cliff_years == 10), "Ten-year cliff jurisdictions"),
  agg(shares, "Australia"))

dir.create("output", showWarnings = FALSE)
out <- bind_rows(shares, groups) %>% arrange(state, year)
write_csv(out %>% mutate(across(starts_with("share"), ~ round(.x, 4))), "output/graph1_shares_by_state_year.csv")

feb26 <- shares %>% filter(year == 2026) %>%
  select(state, abbrev, forfeit_cliff_years, employees, share_past_7, share_past_10, share_past_own_cliff) %>%
  arrange(forfeit_cliff_years, desc(share_past_own_cliff))
write_csv(feb26 %>% mutate(across(starts_with("share"), ~ round(.x * 100, 1))), "output/graph1_feb2026.csv")

nat <- groups %>% filter(state == "Australia")
pooled <- sum(nat$past_own_cliff) / sum(nat$employees)
cat(sprintf("Feb 2026: %.1f%% of employees past their jurisdiction's forfeit cliff (%.0fk of %.0fk)\n",
            100 * nat$share_past_own_cliff[nat$year == 2026],
            nat$past_own_cliff[nat$year == 2026], nat$employees[nat$year == 2026]))
cat(sprintf("Seven-year jurisdictions: %.1f%%; ten-year jurisdictions: %.1f%%\n",
            100 * groups$share_past_own_cliff[groups$state == "Seven-year cliff jurisdictions" & groups$year == 2026],
            100 * groups$share_past_own_cliff[groups$state == "Ten-year cliff jurisdictions" & groups$year == 2026]))
cat(sprintf("Range 2015-2026: %.1f%% to %.1f%%; 12-year pooled: %.1f%%\n",
            100 * min(nat$share_past_own_cliff), 100 * max(nat$share_past_own_cliff), 100 * pooled))

# Graph 1 (dot plot). Filled dot = the jurisdiction's own cliff; unfilled = the other cliff.
nat26 <- nat$share_past_own_cliff[nat$year == 2026]
plot_df <- feb26 %>%
  mutate(group = if_else(forfeit_cliff_years == 7, "Seven-year forfeit cliff jurisdictions",
                         "Ten-year forfeit cliff jurisdictions"),
         label = if_else(abbrev == "ACT", "ACT", state),
         label = factor(label, levels = rev(label))) %>%
  pivot_longer(c(share_past_7, share_past_10), names_to = "measure", values_to = "share") %>%
  mutate(measure = if_else(measure == "share_past_7", "Over 7 years tenure", "Over 10 years tenure"),
         own = (measure == "Over 7 years tenure" & forfeit_cliff_years == 7) |
               (measure == "Over 10 years tenure" & forfeit_cliff_years == 10))
cols <- c("Over 10 years tenure" = "#2F5E7E", "Over 7 years tenure" = "#397B5B")
g <- ggplot(plot_df, aes(share, label)) +
  geom_vline(xintercept = nat26, linetype = "dashed", colour = "#5F5F5A", linewidth = 0.4) +
  geom_line(aes(group = label), colour = "#D9D9D3", linewidth = 1.2) +
  geom_point(aes(colour = measure, fill = ifelse(own, measure, NA)), shape = 21, size = 3, stroke = 1.1) +
  geom_text(data = filter(plot_df, own), aes(label = paste0(round(share * 100), "%")), vjust = -1.1, size = 3) +
  geom_text(data = data.frame(group = "Ten-year forfeit cliff jurisdictions", label = "Northern Territory"),
            aes(x = nat26 + 0.003, y = label), label = sprintf("National average %.1f%%", 100 * nat26),
            nudge_y = -0.3, hjust = 0, size = 3, colour = "#5F5F5A", inherit.aes = FALSE) +
  scale_colour_manual(values = cols, breaks = names(cols)) +
  scale_fill_manual(values = cols, na.value = "#F6F6F2", guide = "none") +
  scale_x_continuous(labels = function(x) paste0(x * 100, "%"), limits = c(0.08, 0.42)) +
  facet_grid(group ~ ., scales = "free_y", space = "free_y", switch = "y") +
  labs(title = "Graph 1: Share of workers that have reached their jurisdiction\u2019s long service leave forfeit cliff",
       x = NULL, y = NULL, colour = NULL,
       caption = "Source: ABS, Participation, Job Search and Mobility, 2026 (TableBuilder); author\u2019s calculations. Employees only, February 2026.") +
  theme_minimal(base_size = 10) +
  theme(plot.title.position = "plot", plot.caption.position = "plot",
        plot.background = element_rect(fill = "#F6F6F2", colour = NA), legend.position = "top",
        strip.placement = "outside", strip.text.y.left = element_text(angle = 0, face = "bold", hjust = 0),
        panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 10), plot.caption = element_text(hjust = 0, colour = "#5F5F5A"))
ggsave("output/graph1.png", g, width = 7.2, height = 4.7, dpi = 200)

# Robustness check: rebuild the same shares from the single-year tenure table
# (saved table "LSL_B_employees_single_year_tenure_by_state_2015-2026").
# Cells are perturbed independently in each table, so small differences are expected.
b <- read_tablebuilder("data/raw/abs_tablebuilder/B_employees_single_year_tenure_by_state_2015-2026.xlsx") %>%
  filter(state != "Total", label1 != "Total") %>%
  mutate(lower_months = case_when(label1 == "11 or less" ~ 0,
                                  TRUE ~ as.numeric(str_match(label1, "More than (\\d+)")[, 2]) + 1))
check <- b %>%
  left_join(rules %>% select(jurisdiction, forfeit_cliff_years), by = c("state" = "jurisdiction")) %>%
  group_by(state, year, forfeit_cliff_years) %>%
  summarise(employees = sum(value), past = sum(value[lower_months >= forfeit_cliff_years * 12]), .groups = "drop") %>%
  group_by(year) %>% summarise(share_single_year_table = sum(past) / sum(employees)) %>%
  left_join(nat %>% select(year, share_main_table = share_past_own_cliff), by = "year") %>%
  mutate(difference_pp = 100 * (share_single_year_table - share_main_table))
write_csv(check %>% mutate(across(where(is.double), ~ round(.x, 4))), "output/graph1_check_single_year_table.csv")
cat(sprintf("Check against single-year table: max difference %.2f percentage points\n", max(abs(check$difference_pp))))
