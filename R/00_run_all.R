# Run the full analysis from the raw files. From the repository root:
#   Rscript R/00_run_all.R
for (s in c("R/01_tenure_graph1.R", "R/02_working_days_graph2.R", "R/03_lsl_value_table1.R")) {
  cat("\n==", s, "==\n")
  source(s, echo = FALSE)
}
