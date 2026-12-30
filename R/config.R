project_root <- rprojroot::find_root(rprojroot::has_file("DESCRIPTION"))
project_file <- function(...) file.path(project_root, ...)

# Tables built once, for every paper that uses the panel, by
# https://github.com/themains/yougovbrowsing
upstream_dir <- Sys.getenv(
  "YOUGOV_BROWSING_DATA",
  file.path(dirname(project_root), "yougovbrowsing", "data")
)
upstream_file <- function(...) file.path(upstream_dir, ...)

payloads_file <- project_file("data", "payloads_json.tar.gz")
domains_file <- project_file("data", "domains.parquet")
exposure_file <- project_file("data", "exposure.parquet")

group_labels <- c(
  gender = "Gender", race = "Race", education = "Education", age_group = "Age"
)
level_labels <- c(
  Black = "African American",
  `HS or Below` = "High school or below",
  Postgrad = "Postgraduate",
  `<25` = "Under 25",
  `25-34` = "25--34",
  `35-49` = "35--49",
  `50-64` = "50--64"
)
outcome_labels <- c(
  malicious_sites = "Unique malicious sites",
  malicious_visits = "Visits to malicious sites",
  malicious_minutes = "Minutes on malicious sites",
  suspicious_sites = "Unique suspicious sites"
)
