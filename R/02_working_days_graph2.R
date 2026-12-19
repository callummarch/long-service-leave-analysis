# Graph 2: total working days per year by OECD country, with Australia
# under current long service leave rules and under the proposal.
#
# Input : data/raw/oecd/PF2_3_Additional_leave_entitlements_of_working_parents.xls
#         (OECD Family Database, Table PF2.3.A, updated January 2020)
#         data/manual/assumptions.csv
# Output: output/graph2_working_days.csv
source("R/functions.R")
a <- read_csv("data/manual/assumptions.csv", show_col_types = FALSE)
par <- setNames(a$value, a$parameter)

raw <- read_excel("data/raw/oecd/PF2_3_Additional_leave_entitlements_of_working_parents.xls",
                  col_names = FALSE, .name_repair = "minimal")
raw <- as.data.frame(raw); names(raw) <- c("country", "statutory", "collective", "holidays")
oecd <- raw[4:45, ] %>%
  mutate(country = str_trim(str_remove(country, "\\s*\\(.*\\)$")),
         statutory_leave = as.numeric(statutory),
         # Where OECD gives a range of public holidays (Germany 10-13, Cyprus 14-17), use the maximum
         public_holidays = as.numeric(sapply(strsplit(as.character(holidays), "-"), function(x) max(as.numeric(x)))),
         lsl = 0) %>%
  select(country, statutory_leave, public_holidays, lsl)

# Australia: replace the OECD row with the essay's assumptions
# (20 days annual leave, about 10 public holidays rather than OECD's 8),
# plus workforce-weighted long service leave.
lsl_days <- par["lsl_weeks_per_year"] * 5
aus <- tibble(
  country = c("Australia (Current)", "Australia (Proposed)"),
  statutory_leave = par["australia_annual_leave"],
  public_holidays = par["australia_public_holidays"],
  lsl = c(lsl_days * par["lsl_share_vested"], lsl_days))

out <- bind_rows(filter(oecd, country != "Australia"), aus) %>%
  mutate(total_paid_days_off = statutory_leave + public_holidays + lsl,
         working_days = par["weekdays_per_year"] - total_paid_days_off) %>%
  arrange(working_days, country)
write_csv(out %>% mutate(across(where(is.double), ~ round(.x, 2))), "output/graph2_working_days.csv")

med <- median(out$working_days[!grepl("^Australia", out$country)])
cur <- out$working_days[out$country == "Australia (Current)"]
pro <- out$working_days[out$country == "Australia (Proposed)"]
cat(sprintf("Australia: %.1f working days now, %.1f under the proposal (%.1f%% fewer); OECD median %.0f\n",
            cur, pro, 100 * (cur - pro) / cur, med))
cat(sprintf("Paid days off: %.1f now, %.1f proposed (+%.1f%%)\n",
            out$total_paid_days_off[out$country == "Australia (Current)"],
            out$total_paid_days_off[out$country == "Australia (Proposed)"],
            100 * (out$total_paid_days_off[out$country == "Australia (Proposed)"] /
                   out$total_paid_days_off[out$country == "Australia (Current)"] - 1)))
