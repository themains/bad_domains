# Run from the repository root with the June 2022 RealityMine web file.
suppressPackageStartupMessages(library(data.table))
source("scripts/visits.R")
source("scripts/utils.R")

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) {
  stop("Usage: Rscript scripts/08_demo_differences.R path/to/realityMine_web.csv (or .parquet)")
}
people <- analysis_data(args[1])
stopifnot(!anyNA(people))
d <- set_visits(people, people$visits)
groups <- c("women", "race", "educ", "age", "women + race + educ + age")
rhs <- as.vector(rbind(groups, paste(groups, "+ scaled + squared")))

fit_median <- function(formula, data) {
  fit <- quantreg::rq(formula, data = data, tau = 0.5)
  # Identical draws of respondents across specifications.
  set.seed(0)
  result <- summary(fit, se = "boot", bsmethod = "xy", R = 10000, covariance = TRUE)
  stopifnot(length(residuals(fit)) == nrow(data), nrow(result$B) == 10000,
            all(is.finite(result$B)))
  ci <- t(apply(result$B, 2, quantile, probs = c(.025, .975)))
  list(coef = result$coefficients, ci = ci)
}

fit_mean <- function(formula, data) {
  fit <- fixest::feols(formula, data = data, vcov = "hetero")
  stopifnot(nobs(fit) == nrow(data))
  list(coef = fixest::coeftable(fit), r2 = unname(fixest::r2(fit, "r2")))
}

estimate <- function(outcome, method, file) {
  models <- lapply(rhs, function(terms) method(reformulate(terms, outcome), d))
  write_table(models, nrow(d), file)
  full <- models[[10]]
  cat("\n", file, "\n")
  print(round(cbind(full$coef, full$ci), 5))
  invisible(models)
}

counts <- estimate("n_uniques_mal", fit_mean, "ols")
any_visit <- estimate("mal_visitor", fit_mean, "prob_mal_extensive_margin_lpm")
medians <- estimate("n_uniques_mal", fit_median, "median_reg")
rates <- estimate("rate", fit_median, "perc_malsites_median_reg")

# Check sensitivity to pages without a recorded domain, holding the
# two-vendor exposure classification fixed.
all_pages <- set_visits(people, people$all_pages)
for (outcome in c("n_uniques_mal", "rate")) {
  fit <- fit_median(reformulate(rhs[10], outcome), all_pages)
  cat("\nIncluding blank domains:", outcome, "\n")
  print(round(cbind(fit$coef, fit$ci), 5))
}
