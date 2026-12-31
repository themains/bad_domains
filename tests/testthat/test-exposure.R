domains <- tibble::tibble(
  private_domain = c("bad.test", "worse.test", "odd.test", "good.test"),
  malicious = c(2, 9, 1, 0), suspicious = c(0, 1, 1, 0)
)
visits <- tibble::tribble(
  ~caseid, ~private_domain, ~visits, ~seconds,
  1, "bad.test", 3, 60,
  1, "worse.test", 1, 120,
  1, "good.test", 6, 600,
  2, "good.test", 5, 50,
  2, "unknown.test", 5, 50
)

test_that("exposure counts sites, visits and minutes once per person", {
  exposure <- measure_exposure(visits, domains)
  expect_equal(exposure$malicious_sites, c(2, 0))
  expect_equal(exposure$malicious_visits, c(4, 0))
  expect_equal(exposure$malicious_minutes, c(3, 0))
  expect_equal(exposure$suspicious_sites, c(1, 0))
  expect_equal(exposure$total_visits, c(10, 10))
  expect_equal(exposure$malicious_per_100_visits, c(20, 0))
})

test_that("a repeated domain report is an error", {
  expect_error(measure_exposure(visits, rbind(domains, domains)))
})

test_that("the Gini coefficient is 0 for even visits and (n - 1) / n for one busy site", {
  expect_equal(gini(c(4, 4, 4)), 0)
  expect_equal(gini(c(0, 0, 0, 8)), 3 / 4)
})

test_that("the robust curve ignores one extreme person and the average does not", {
  birthyr <- rep(1950:1999, each = 4)
  outcome <- rep(c(0, 1, 1, 2), 50)
  outcome[100] <- 500
  at <- 1975
  expect_equal(smooth_by_birth_year(birthyr, outcome, at), 1, tolerance = 0.1)
  expect_gt(smooth_by_birth_year(birthyr, outcome, at, robust = FALSE), 4)
})
