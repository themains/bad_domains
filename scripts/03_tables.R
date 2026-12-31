# 03_tables.R
# Write the manuscript's tables to tabs/.

exposure <- arrow::read_parquet(exposure_file)
domains <- arrow::read_parquet(domains_file) |> flag_domains()
pages <- arrow::read_parquet(upstream_file("restricted", "pages.parquet")) |>
  dplyr::filter(!is.na(private_domain))

# 1. Exposure, overall and by group (tab:summ_exposure and by-group tables) ---

exposure |>
  tidyr::pivot_longer(dplyr::all_of(names(outcome_labels)), names_to = "outcome") |>
  summarize_distribution(value, c(.05, .1, .25, .5, .75, .9, .95, .99), .by = outcome) |>
  dplyr::mutate(outcome = unname(outcome_labels[outcome]), N = NULL) |>
  dplyr::rename(` ` = outcome) |>
  write_table("exposure")

write_group_table(exposure, "malicious_sites", "malicious_sites_by_group")
write_group_table(exposure, "malicious_minutes", "malicious_minutes_by_group")
write_group_table(exposure, "suspicious_sites", "suspicious_sites_by_group")

# 2. Group differences (tab:reg-number-unique-mal, tab:reg-mal-visitor) ---

exposure <- dplyr::mutate(exposure, visited_malicious = as.integer(malicious_sites > 0))
fit_all("malicious_sites", fit_mean, exposure) |>
  write_models("group_differences", exposure)
fit_all("visited_malicious", fit_mean, exposure) |>
  write_models("group_differences_any_visit", exposure)

# 3. Sample against the CPS (tab:yg-cps) ---

cps <- readr::read_csv(project_file("data", "cps_2022.csv.gz"), show_col_types = FALSE) |>
  code_cps()
columns <- c("gender", "race", "age_group", "education", "region")
sample_percentages <- exposure |>
  dplyr::mutate(weight = 1) |>
  group_percentages(columns)

comparison <- purrr::map(exposure[columns], levels) |>
  tibble::enframe("group", "level") |>
  tidyr::unnest(level) |>
  dplyr::left_join(sample_percentages, by = c("group", "level")) |>
  dplyr::left_join(group_percentages(cps, columns), by = c("group", "level"), suffix = c("_yougov", "_cps"))
stopifnot(!anyNA(comparison))

comparison |>
  dplyr::transmute(level = label_level(level), percent_yougov, percent_cps) |>
  write_table(
    "sample_comparison",
    header = c("", "YouGov", "CPS"),
    rows = count_rows(dplyr::coalesce(group_labels[comparison$group], "Region"))
  )
cli::cli_inform(paste(
  "Mean age: YouGov {round(mean(2022 - exposure$birthyr), 1)},",
  "CPS {round(weighted.mean(cps$age, cps$weight), 1)}"
))

# 4. Dwelling time by number of flags (tab:maliciousness-duration) ---

flagged_pages <- pages |>
  dplyr::mutate(seconds = pmin(seconds, stats::quantile(seconds, 0.99))) |>
  dplyr::inner_join(dplyr::filter(domains, malicious > 0), by = "private_domain") |>
  dplyr::mutate(flags = pmin(malicious, 12))
flagged_pages |>
  summarize_distribution(seconds, c(.05, .1, .25, .5, .75, .9, .95), .by = flags) |>
  dplyr::arrange(flags) |>
  dplyr::mutate(flags = dplyr::if_else(flags == 12, paste0("12--", max(domains$malicious)), as.character(flags))) |>
  dplyr::rename(Flags = flags) |>
  write_table("dwelling_time_by_flags")

# 5. Categories of malicious domains (tab:top15_malicious_categories) ---

browsing_categories <- pages |>
  dplyr::filter(!is.na(category)) |>
  dplyr::distinct(private_domain, category) |>
  dplyr::arrange(category) |>
  dplyr::summarize(yougov = paste(category, collapse = " | "), .by = private_domain)
malicious_domains <- domains |>
  dplyr::filter(is_malicious) |>
  dplyr::left_join(browsing_categories, by = "private_domain")
sources <- c(
  forcepoint = "Forcepoint", alphamountain = "alphaMountain", sophos = "Sophos",
  bitdefender = "Bitdefender", yougov = "YouGov"
)

top_categories <- malicious_domains |>
  tidyr::pivot_longer(
    dplyr::all_of(names(sources)),
    names_to = "source", values_to = "category", values_drop_na = TRUE
  ) |>
  dplyr::count(source, category, sort = TRUE) |>
  dplyr::mutate(percent = as.integer(round(100 * n / sum(n))), rank = dplyr::row_number(), .by = source) |>
  dplyr::filter(rank <= 15) |>
  dplyr::mutate(category = shorten_category(category)) |>
  tidyr::pivot_wider(id_cols = rank, names_from = source, values_from = c(category, percent), names_vary = "slowest")
top_categories |>
  dplyr::select(rank, dplyr::all_of(as.vector(rbind(
    paste0("category_", names(sources)), paste0("percent_", names(sources))
  )))) |>
  write_table(
    "malicious_categories",
    header = c("", rep(c("Category", "%"), length(sources))),
    columns = c(" " = 1, purrr::set_names(rep(2, length(sources)), sources))
  )
