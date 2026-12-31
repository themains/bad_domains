test_that("CPS records are coded, and those without a monthly weight are dropped", {
  records <- tibble::tibble(
    AGE = c(24, 25, 17, 40), SEX = c(1, 2, 1, 2), HISPAN = c(0, 100, 0, 0), RACE = c(200, 100, 100, 100),
    EDUC = c(73, 92, 73, 111), REGION = c(11, 42, 11, 31), WTFINL = c(10, 30, 10, 0)
  )
  coded <- code_cps(records)
  expect_equal(as.character(coded$age_group), c("<25", "25-34"))
  expect_equal(coded$race, c("Black", "Hispanic"))
  expect_equal(coded$education, c("HS or Below", "Some college or 2-year degree"))
  expect_equal(coded$region, c("Northeast", "West"))
  shares <- group_percentages(coded, "gender")
  expect_equal(shares$percent[shares$level == "Female"], 75)
})
