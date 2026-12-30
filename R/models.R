group_terms <- names(group_labels)
adjustment <- c("visits_scaled", "visits_squared")

#' Ten specifications: each group alone, then all together, each without and
#' with total visits and its square
right_hand_sides <- function() {
  c(as.list(group_terms), list(group_terms)) |>
    purrr::map(\(terms) list(terms, c(terms, adjustment))) |>
    purrr::list_flatten()
}

fit_mean <- function(outcome, terms, data) {
  fixest::feols(stats::reformulate(terms, outcome), data = data, vcov = "HC1")
}

#' Median regression with bootstrap standard errors, as modelsummary reads them
fit_median <- function(outcome, terms, data, replicates = 10000) {
  fit <- quantreg::rq(stats::reformulate(terms, outcome), data = data, tau = 0.5)
  # Every specification resamples the same people.
  set.seed(0)
  estimates <- summary(fit, se = "boot", bsmethod = "xy", R = replicates)$coefficients
  structure(
    list(
      tidy = data.frame(
        term = rownames(estimates),
        estimate = estimates[, 1],
        std.error = estimates[, 2],
        p.value = estimates[, 4]
      ),
      glance = data.frame(nobs = nrow(data))
    ),
    class = "modelsummary_list"
  )
}

fit_all <- function(outcome, fit, data) {
  # The median models take a minute each. Each sets its own seed, so running
  # them side by side gives the same numbers.
  models <- parallel::mclapply(right_hand_sides(), \(terms) fit(outcome, terms, data), mc.cores = 5)
  failed <- purrr::keep(models, inherits, "try-error")
  if (length(failed) > 0) cli::cli_abort("A model failed: {failed[[1]]}")
  purrr::set_names(models, sprintf("(%d)", seq_along(models)))
}
