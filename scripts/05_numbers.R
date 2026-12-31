# 05_numbers.R
# Compute the numbers that the text cites and no table reports.
# Output: tabs/numbers.tex, one LaTeX macro per number

exposure <- arrow::read_parquet(exposure_file)
domains <- arrow::read_parquet(domains_file) |> flag_domains()
pages <- arrow::read_parquet(upstream_file("restricted", "pages.parquet")) |>
  dplyr::filter(!is.na(private_domain)) |>
  dplyr::left_join(domains, by = "private_domain", relationship = "many-to-one") |>
  dplyr::mutate(
    hour = as.integer(substr(started_at_local, 12, 13)),
    is_private_hour = hour >= 19 | hour < 3
  )
malicious <- dplyr::filter(pages, is_malicious)
clean <- dplyr::filter(pages, is_clean)
percent <- \(x, digits = 0) paste0(scales::number(100 * mean(x), 10^-digits), "\\%")

# 1. Repeat visits ---

visits <- malicious |>
  dplyr::summarize(
    n_pages = dplyr::n(),
    n_days = dplyr::n_distinct(substr(started_at_local, 1, 10)),
    .by = c(caseid, private_domain)
  ) |>
  dplyr::summarize(is_repeat = any(n_pages > 1), is_return = any(n_days > 1), .by = caseid)

# 2. Concentration ---

concentration <- \(pages) {
  dplyr::count(pages, caseid, private_domain) |>
    dplyr::summarize(gini = gini(n), n_sites = dplyr::n(), .by = caseid)
}
malicious_gini <- concentration(malicious)
clean_gini <- concentration(clean)
several_sites <- dplyr::filter(malicious_gini, n_sites > 1)

# 3. Time of day ---

heaviest <- dplyr::count(malicious, caseid, sort = TRUE) |> dplyr::slice(1)
night_shares <- dplyr::inner_join(
  dplyr::summarize(malicious, malicious = mean(is_private_hour), .by = caseid),
  dplyr::summarize(clean, clean = mean(is_private_hour), .by = caseid),
  by = "caseid"
)
night_gap <- stats::t.test(night_shares$malicious, night_shares$clean, paired = TRUE)

# 4. Birth year ---

cohorts <- c(oldest = 1935, middle = 1977, youngest = 2003)
rows <- seq_len(nrow(exposure))
average <- \(outcome, rows) {
  smooth_by_birth_year(exposure$birthyr[rows], outcome[rows], cohorts, robust = FALSE) |>
    purrr::set_names(names(cohorts))
}
any_visit <- average(as.numeric(exposure$malicious_sites > 0), rows)
sites <- average(exposure$malicious_sites, rows)
set.seed(2022)
gaps <- replicate(1000, {
  resampled <- average(exposure$malicious_sites, sample(rows, replace = TRUE))
  resampled[["youngest"]] - resampled[["oldest"]]
})

# 5. Write ---

fixed <- \(x, digits = 1) sub("^-", "$-$", formatC(unname(x), format = "f", digits = digits))
eleven_flags <- dplyr::filter(pages, malicious == 11)
write_macros(c(
  MaliciousOneSecond = percent(malicious$seconds <= 1),
  MaliciousFiveSeconds = percent(malicious$seconds <= 5),
  MaliciousSecondsNinetieth = fixed(stats::quantile(malicious$seconds, 0.9), 0),
  CleanOneSecond = percent(clean$seconds <= 1),
  CleanFiveSeconds = percent(clean$seconds <= 5),
  CleanSecondsNinetieth = fixed(stats::quantile(clean$seconds, 0.9), 0),
  RepeatVisitors = sum(visits$is_repeat),
  RepeatVisitorShare = percent(visits$is_repeat),
  OnePageVisitors = sum(!visits$is_repeat),
  OnePageVisitorShare = percent(!visits$is_repeat),
  ReturnVisitors = sum(visits$is_return),
  ReturnVisitorShare = percent(visits$is_return),
  LowGini = sum(malicious_gini$gini < 0.1),
  LowGiniShare = percent(malicious_gini$gini < 0.1),
  ModestGiniShare = percent(malicious_gini$gini < 0.2),
  OneSiteVisitors = sum(malicious_gini$n_sites == 1),
  SeveralSiteVisitors = nrow(several_sites),
  SeveralSiteLowGini = sum(several_sites$gini < 0.1),
  SeveralSiteLowGiniShare = percent(several_sites$gini < 0.1),
  CleanLowGiniShare = percent(clean_gini$gini < 0.1, 1),
  CleanModestGiniShare = percent(clean_gini$gini < 0.2, 1),
  CleanHighGiniShare = percent(clean_gini$gini > 0.8),
  MaliciousNight = percent(malicious$is_private_hour),
  CleanNight = percent(clean$is_private_hour),
  HeaviestShare = percent(malicious$caseid == heaviest$caseid),
  HeaviestNight = percent(malicious$is_private_hour[malicious$caseid == heaviest$caseid]),
  PersonMaliciousNight = percent(night_shares$malicious, 1),
  PersonCleanNight = percent(night_shares$clean, 1),
  PersonNightGap = fixed(100 * night_gap$estimate),
  PersonNightGapLower = fixed(100 * night_gap$conf.int[1]),
  PersonNightGapUpper = fixed(100 * night_gap$conf.int[2]),
  ElevenFlagVisits = nrow(eleven_flags),
  ElevenFlagHeaviest = max(table(eleven_flags$caseid)),
  AnyVisitOldest = percent(any_visit[["oldest"]]),
  AnyVisitMiddle = percent(any_visit[["middle"]]),
  AnyVisitYoungest = percent(any_visit[["youngest"]]),
  ExposureOldest = fixed(sites[["oldest"]]),
  ExposureYoungest = fixed(sites[["youngest"]]),
  ExposureGap = fixed(sites[["youngest"]] - sites[["oldest"]]),
  ExposureGapLower = fixed(stats::quantile(gaps, 0.025)),
  ExposureGapUpper = fixed(stats::quantile(gaps, 0.975))
))
