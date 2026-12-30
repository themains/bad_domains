#' Each person's exposure to malicious and suspicious domains
#'
#' @param visits One row per person and domain, with `visits` and `seconds`.
#' @param domains One row per domain, with VirusTotal verdict counts.
measure_exposure <- function(visits, domains) {
  visits |>
    dplyr::left_join(domains, by = "private_domain", relationship = "many-to-one") |>
    flag_domains() |>
    dplyr::summarize(
      malicious_sites = sum(is_malicious),
      malicious_visits = sum(visits[is_malicious]),
      malicious_minutes = sum(seconds[is_malicious]) / 60,
      suspicious_sites = sum(is_suspicious),
      flagged_sites = sum(malicious >= 1, na.rm = TRUE),
      total_sites = dplyr::n(),
      total_visits = sum(visits),
      .by = caseid
    ) |>
    dplyr::mutate(
      malicious_per_100_visits = 100 * malicious_sites / total_visits,
      malicious_per_100_sites = 100 * malicious_sites / total_sites
    )
}

#' Distribution of a column, by group
summarize_distribution <- function(data, column, probs, .by = NULL) {
  data |>
    dplyr::reframe(
      N = dplyr::n(),
      Mean = mean({{ column }}),
      SD = stats::sd({{ column }}),
      Min = as.numeric(min({{ column }})),
      tibble::as_tibble_row(stats::quantile({{ column }}, probs), .name_repair = \(x) {
        paste0("p", stringr::str_remove(x, "%"))
      }),
      Max = as.numeric(max({{ column }})),
      .by = {{ .by }}
    )
}

# How unevenly a person's visits are spread over domains: 0 when every domain
# gets the same number, near 1 when one domain gets almost all.
gini <- function(x) {
  x <- sort(x)
  n <- length(x)
  sum((2 * seq_len(n) - n - 1) * x) / (n * sum(x))
}

#' Outcome by birth year
#'
#' `robust = TRUE` down-weights people far from the curve, so that it describes
#' the typical person. `robust = FALSE` gives the average, which depends heavily
#' on the most exposed people.
smooth_by_birth_year <- function(birthyr, outcome, years, robust = TRUE, span = 0.5) {
  fit <- stats::lowess(birthyr, outcome, f = span, iter = if (robust) 3 else 0, delta = 0)
  stats::approx(fit$x, fit$y, xout = years, ties = mean, rule = 2)$y
}

bootstrap_birth_year_curve <- function(data, outcome, robust = TRUE, replicates = 1000) {
  years <- seq(min(data$birthyr), max(data$birthyr))
  curve <- \(rows) smooth_by_birth_year(data$birthyr[rows], data[[outcome]][rows], years, robust)
  draws <- replicate(replicates, curve(sample.int(nrow(data), replace = TRUE)))
  tibble::tibble(
    birthyr = years,
    estimate = curve(seq_len(nrow(data))),
    lower = apply(draws, 1, stats::quantile, 0.025),
    upper = apply(draws, 1, stats::quantile, 0.975)
  )
}
