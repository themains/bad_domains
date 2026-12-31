# 02_measure_exposure.R
# Join visits to VirusTotal verdicts and count each person's exposure.
# Output: data/exposure.parquet, one row per person with any browsing

domains <- arrow::read_parquet(domains_file)
visits <- arrow::read_parquet(upstream_file("release", "visits.parquet"))
respondents <- arrow::read_parquet(upstream_file("release", "respondents.parquet"))

exposure <- measure_exposure(visits, domains) |>
  dplyr::inner_join(respondents, by = "caseid", relationship = "one-to-one", unmatched = c("error", "drop")) |>
  dplyr::mutate(
    visits_scaled = scales::rescale(total_visits),
    visits_squared = visits_scaled^2
  )
stopifnot(!anyNA(exposure[group_terms]))
arrow::write_parquet(exposure, exposure_file)

flags <- dplyr::distinct(visits, private_domain) |>
  dplyr::left_join(domains, by = "private_domain") |>
  flag_domains()
cli::cli_inform(c(
  "{nrow(exposure)} people visited {nrow(flags)} domains",
  "{sum(flags$is_malicious)} malicious, {sum(flags$is_suspicious)} suspicious",
  "{sum(is.na(flags$malicious))} without a report",
  "{sum(exposure$malicious_sites > 0)} people visited a malicious site"
))
