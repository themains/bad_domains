payload <- function(malicious, suspicious) {
  jsonlite::toJSON(list(data = list(attributes = list(
    last_analysis_stats = list(malicious = malicious, suspicious = suspicious),
    categories = list(Sophos = "phishing and fraud", `alphaMountain.ai` = "Malicious (alphaMountain.ai)")
  ))), auto_unbox = TRUE)
}

test_that("a response gives flags and categories, and a missing report gives nothing", {
  parsed <- parse_payload(payload(3, 1))
  expect_equal(parsed$malicious, 3)
  expect_equal(parsed$suspicious, 1)
  expect_equal(parsed$sophos, "phishing and fraud")
  expect_equal(parsed$alphamountain, "Malicious")
  expect_true(is.na(parsed$forcepoint))
  expect_null(parse_payload('{"error": {"code": "NotFoundError"}}'))
  expect_null(parse_payload("not json"))
})

test_that("two malicious flags make a domain malicious, and no report makes it nothing", {
  flags <- flag_domains(tibble::tibble(malicious = c(0, 1, 2, 0, NA), suspicious = c(0, 0, 0, 1, NA)))
  expect_equal(flags$is_malicious, c(FALSE, FALSE, TRUE, FALSE, FALSE))
  expect_equal(flags$is_suspicious, c(FALSE, FALSE, FALSE, TRUE, FALSE))
  expect_equal(flags$is_clean, c(TRUE, FALSE, FALSE, FALSE, FALSE))
})

test_that("category names are shortened", {
  expect_equal(shorten_category("phishing and fraud"), "Phishing/Fraud")
  expect_equal(shorten_category("search engines and portals"), "Search Engines")
})
