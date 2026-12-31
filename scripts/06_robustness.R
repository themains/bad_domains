# 06_robustness.R
# Repeat the main comparisons with other measures and estimators.
# Outputs: docs/robustness.md, tabs/robustness_*.tex, figs/robustness_*

domains <- arrow::read_parquet(domains_file) |> flag_domains()
exposure <- arrow::read_parquet(exposure_file) |>
  dplyr::mutate(
    visited_malicious = as.integer(malicious_sites > 0),
    winsorized_sites = pmin(malicious_sites, stats::quantile(malicious_sites, 0.99))
  )

# 1. Group differences, adjusted for the other groups and total visits ---

all_terms <- c(group_terms, adjustment)
mean_checks <- tibble::tribble(
  ~outcome, ~check,
  "malicious_sites", "**Malicious sites (main estimate)**",
  "winsorized_sites", "Malicious sites, winsorized at the 99th percentile",
  "visited_malicious", "Any malicious site (0 or 1)",
  "flagged_sites", "Sites flagged by at least one vendor",
  "suspicious_sites", "Suspicious sites",
  "malicious_visits", "Visits to malicious sites",
  "malicious_minutes", "Minutes on malicious sites",
  "malicious_per_100_sites", "Malicious sites per 100 sites visited"
)
shown_terms <- c(
  genderFemale = "Women", raceBlack = "African American",
  educationPostgrad = "Postgraduate", `age_group65+` = "65 and over"
)

estimates <- mean_checks$outcome |>
  purrr::set_names() |>
  purrr::map(\(outcome) {
    fit <- fit_mean(outcome, all_terms, exposure)
    tibble::tibble(
      term = names(shown_terms),
      estimate = stats::coef(fit)[term],
      lower = stats::confint(fit)[term, 1],
      upper = stats::confint(fit)[term, 2]
    )
  }) |>
  purrr::list_rbind(names_to = "outcome")
# How often each group's difference keeps the sign of the main estimate.
agreement <- estimates |>
  dplyr::mutate(
    is_same_sign = sign(estimate) == sign(estimate[outcome == "malicious_sites"]),
    is_clear = lower * upper > 0,
    .by = term
  ) |>
  dplyr::filter(outcome != "malicious_sites") |>
  dplyr::summarize(same = sum(is_same_sign), clear = sum(is_same_sign & is_clear), n = dplyr::n(), .by = term) |>
  dplyr::mutate(group = shown_terms[term])
stopifnot(agreement$same >= agreement$n - 1)

group_checks <- estimates |>
  dplyr::mutate(cell = sprintf("%.2f [%.2f, %.2f]", estimate, lower, upper), term = shown_terms[term]) |>
  tidyr::pivot_wider(id_cols = outcome, names_from = term, values_from = cell) |>
  dplyr::left_join(mean_checks, by = "outcome") |>
  dplyr::mutate(Mean = purrr::map_dbl(outcome, \(x) mean(exposure[[x]]))) |>
  dplyr::select(Outcome = check, Mean, dplyr::all_of(unname(shown_terms)))

# 2. Median regressions ---

median_models <- fit_all("malicious_sites", fit_median, exposure)
write_models(median_models, "robustness_median", exposure)
rate_models <- fit_all("malicious_per_100_visits", fit_median, exposure)
write_models(rate_models, "robustness_median_per_100_visits", exposure, digits = 5)

median_checks <- list(`Malicious sites` = median_models, `Malicious sites per 100 visits` = rate_models) |>
  purrr::map(\(models) dplyr::filter(models[["(10)"]]$tidy, term %in% names(shown_terms))) |>
  purrr::list_rbind(names_to = "Median of") |>
  dplyr::mutate(term = shown_terms[term], cell = sprintf("%.3f (%.3f)", estimate, std.error)) |>
  tidyr::pivot_wider(id_cols = `Median of`, names_from = term, values_from = cell)

# 3. Birth year ---

curves <- tibble::tribble(
  ~panel, ~outcome, ~robust,
  "Any malicious site (share)", "visited_malicious", FALSE,
  "Malicious sites (average)", "malicious_sites", FALSE,
  "Malicious sites, winsorized\nat the 99th percentile (average)", "winsorized_sites", FALSE,
  "Malicious sites per 100 sites", "malicious_per_100_sites", TRUE,
  "Minutes on malicious sites", "malicious_minutes", TRUE,
  "Suspicious sites", "suspicious_sites", TRUE
)
set.seed(2022)
plot <- curves |>
  dplyr::mutate(
    panel = forcats::fct_inorder(panel),
    curve = purrr::map2(outcome, robust, \(outcome, robust) {
      bootstrap_birth_year_curve(exposure, outcome, robust)
    })
  ) |>
  tidyr::unnest(curve) |>
  plot_birth_year_curve() +
  ggplot2::facet_wrap(ggplot2::vars(panel), scales = "free_y") +
  ggplot2::theme(axis.text.x.top = ggplot2::element_text(size = 6)) +
  ggplot2::labs(x = "Birth year", y = NULL)
save_figure(plot, "robustness_birth_year", width = 9, height = 5.5, png = TRUE)

# 4. Whole distributions, by group ---

malicious_pages <- arrow::read_parquet(upstream_file("restricted", "pages.parquet")) |>
  dplyr::semi_join(dplyr::filter(domains, is_malicious), by = "private_domain") |>
  dplyr::inner_join(dplyr::select(exposure, caseid, dplyr::all_of(group_terms)), by = "caseid")
distribution_outcomes <- c(
  malicious_sites = "Malicious sites\nper person", malicious_minutes = "Minutes on malicious\nsites per person",
  suspicious_sites = "Suspicious sites\nper person", seconds = "Seconds per visit to\na malicious site"
)
distributions <- dplyr::bind_rows(exposure, malicious_pages) |>
  dplyr::select(dplyr::all_of(c(group_terms, names(distribution_outcomes)))) |>
  tidyr::pivot_longer(dplyr::all_of(names(distribution_outcomes)), names_to = "outcome", values_drop_na = TRUE) |>
  dplyr::mutate(outcome = factor(distribution_outcomes[outcome], distribution_outcomes))
plots <- purrr::imap(group_labels, \(label, group) {
  ggplot2::ggplot(distributions, ggplot2::aes(value, color = .data[[group]])) +
    ggplot2::stat_ecdf(linewidth = 0.6) +
    ggplot2::facet_wrap(ggplot2::vars(outcome), nrow = 1) +
    ggplot2::coord_cartesian(xlim = c(0, 30)) +
    ggplot2::scale_color_viridis_d(end = 0.85, labels = \(x) stringr::str_replace(label_level(x), "--", "\u2013")) +
    ggplot2::scale_y_continuous(labels = scales::percent) +
    ggplot2::labs(x = NULL, y = "Share at or below", color = label) +
    theme_paper()
})
save_figure(
  patchwork::wrap_plots(plots, ncol = 1), "robustness_distributions",
  width = 9, height = 12, png = TRUE
)

# 5. The label itself ---

vendor_agreement <- domains |>
  dplyr::filter(malicious > 0) |>
  dplyr::count(`Vendors flagging the domain` = cut(
    malicious, c(0, 1, 2, 5, 10, Inf), c("1", "2", "3 to 5", "6 to 10", "11 or more")
  ), name = "Domains")
safe_browsing <- readr::read_csv(project_file("data", "gsb_results_domains.csv"), show_col_types = FALSE) |>
  dplyr::filter(!is.na(threatType)) |>
  dplyr::distinct(private_domain = domain) |>
  dplyr::left_join(domains, by = "private_domain")
safe_browsing_agreement <- sum(safe_browsing$malicious >= 1, na.rm = TRUE)

set.seed(2022)
domain_sample <- domains |>
  dplyr::filter(is_malicious) |>
  dplyr::slice_sample(n = 20) |>
  dplyr::transmute(
    Domain = paste0("`", private_domain, "`"), Flags = malicious,
    dplyr::across(
      c(Forcepoint = forcepoint, alphaMountain = alphamountain, Sophos = sophos, Bitdefender = bitdefender),
      \(x) dplyr::coalesce(shorten_category(x), "")
    )
  )

knitr::opts_knit$set(root.dir = project_root)
knitr::knit(
  project_file("docs", "robustness.Rmd"), project_file("docs", "robustness.md"),
  quiet = TRUE, envir = environment()
)
