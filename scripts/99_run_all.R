# 99_run_all.R
# Rebuild every table and figure. Pass stage numbers, such as 3 4, to run only those.

options(warn = 1)
source("R/config.R")
for (module in setdiff(list.files(project_file("R"), full.names = TRUE), project_file("R", "config.R"))) {
  source(module)
}

stages <- c(
  "01_parse_virustotal.R", "02_measure_exposure.R", "03_tables.R",
  "04_figures.R", "05_numbers.R", "06_robustness.R",
  "07_readme.R"
)
chosen <- as.integer(commandArgs(TRUE))
for (stage in if (length(chosen) > 0) stages[chosen] else stages) {
  cli::cli_h1(stage)
  sys.source(project_file("scripts", stage), envir = new.env(parent = globalenv()))
}
