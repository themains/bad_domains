# 08_demo_differences.R
# Compare exposure to malicious domains across demographic groups.
#
# Visits are pages with a recorded domain (scripts/00_build_page_visits.py).
# Even-numbered columns adjust for visits, scaled to 0-1, and their square.
#
# Run from the repository root: Rscript scripts/08_demo_differences.R
# Outputs: tabs/demo_differences_{ols,prob_mal_extensive_margin_lpm,
#          median_reg,perc_malsites_median_reg}.tex

# 1. Load respondents ---

people <- read.csv("data/ind_data.csv")
stopifnot(
  nrow(people) == 1134,
  !anyDuplicated(people$caseid),
  all(people$visits > 0),
  all(people$n_uniques_mal <= people$malicious_visits),
  all(people$malicious_visits <= people$visits)
)

respondents <- with(people, data.frame(
  n_uniques_mal,
  mal_visitor = as.integer(n_uniques_mal > 0),
  # Distinct malicious domains per 100 visits
  rate = 100 * n_uniques_mal / visits,
  women = as.integer(gender_lab == "Female"),
  race = relevel(factor(race_lab), "White"),
  educ = relevel(factor(educ_lab), "HS or Below"),
  age = relevel(factor(agegroup_lab), "<25"),
  scaled = (visits - min(visits)) / diff(range(visits))
))
respondents$squared <- respondents$scaled^2
stopifnot(!anyNA(respondents))

# 2. Define models ---

groups <- c("women", "race", "educ", "age", "women + race + educ + age")
right_hand_sides <- as.vector(rbind(groups, paste(groups, "+ scaled + squared")))

fit_mean <- function(formula) {
  fixest::feols(formula, data = respondents, vcov = "HC1")
}

# modelsummary takes bootstrap results as a list of tidy estimates and fit
# statistics. Each specification uses the same draws of respondents.
fit_median <- function(formula) {
  fit <- quantreg::rq(formula, data = respondents, tau = 0.5)
  set.seed(0)
  boot <- summary(fit, se = "boot", bsmethod = "xy", R = 10000)$coefficients
  structure(
    list(
      tidy = data.frame(
        term = rownames(boot),
        estimate = boot[, 1],
        std.error = boot[, 2],
        p.value = boot[, 4]
      ),
      glance = data.frame(nobs = length(residuals(fit)))
    ),
    class = "modelsummary_list"
  )
}

fit_all <- function(outcome, fit) {
  models <- lapply(right_hand_sides, \(rhs) fit(reformulate(rhs, outcome)))
  setNames(models, sprintf("(%d)", seq_along(models)))
}

# 3. Write tables ---

term_labels <- c(
  women = "Woman",
  raceBlack = "Race: African American",
  raceAsian = "Race: Asian",
  raceHispanic = "Race: Hispanic",
  raceOther = "Race: Other",
  "educSome college" = "Educ: Some college",
  educCollege = "Educ: College",
  educPostgrad = "Educ: Postgraduate",
  "age25-34" = "Age: 25--34",
  "age35-49" = "Age: 35--49",
  "age50-64" = "Age: 50--64",
  "age65+" = "Age: 65+",
  scaled = "Total visits (scaled)",
  squared = "Total visits$^2$ (scaled)",
  "(Intercept)" = "Constant"
)
fit_statistics <- list(
  list(raw = "r.squared", clean = "R$^2$", fmt = 3),
  list(raw = "nobs", clean = "Observations", fmt = \(n) format(n, big.mark = ","))
)

write_models <- function(models, name, digits = 3) {
  cells <- modelsummary::modelsummary(
    models,
    output = "data.frame",
    fmt = digits,
    coef_map = term_labels,
    gof_map = fit_statistics,
    stars = c("$^{c}$" = 0.10, "$^{b}$" = 0.05, "$^{a}$" = 0.01)
  )
  # Name each term once, beside its estimate and above its standard error.
  cells$term[cells$statistic == "std.error"] <- ""
  n_coefficient_rows <- sum(cells$part == "estimates")

  cells[c("term", names(models))] |>
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      linesep = "",
      align = c("l", rep("r", length(models))),
      col.names = c("", names(models))
    ) |>
    kableExtra::row_spec(n_coefficient_rows, hline_after = TRUE) |>
    writeLines(file.path("tabs", paste0("demo_differences_", name, ".tex")))
}

fit_all("n_uniques_mal", fit_mean) |>
  write_models("ols")
fit_all("mal_visitor", fit_mean) |>
  write_models("prob_mal_extensive_margin_lpm")
fit_all("n_uniques_mal", fit_median) |>
  write_models("median_reg")
fit_all("rate", fit_median) |>
  write_models("perc_malsites_median_reg", digits = 5)
