# The tables below are committed, so these run without the browsing data.
read_macro <- function(name) {
  lines <- readLines(table_file("numbers"))
  stringr::str_match(lines, paste0("\\\\", name, "\\}\\{(.*)\\}$"))[, 2] |> purrr::discard(is.na)
}

test_that("visitor counts add up", {
  count <- \(name) as.integer(read_macro(name))
  expect_equal(count("RepeatVisitors") + count("OnePageVisitors"), 582)
  expect_equal(count("OneSiteVisitors") + count("SeveralSiteVisitors"), 582)
  expect_equal(count("OneSiteVisitors") + count("SeveralSiteLowGini"), count("LowGini"))
})

test_that("the manuscript uses every number and only existing tables and figures", {
  manuscript <- readLines(project_file("ms", "main.tex"))
  text <- paste(manuscript[!startsWith(trimws(manuscript), "%")], collapse = "\n")
  macros <- stringr::str_match(readLines(table_file("numbers")), "newcommand\\{\\\\([A-Za-z]+)\\}")[, 2] |>
    purrr::discard(is.na)
  used <- purrr::map_lgl(macros, \(name) stringr::str_detect(text, paste0("\\\\", name, "\\{\\}")))
  expect_equal(macros[!used], character())
  tables <- stringr::str_match_all(text, "\\\\input\\{\\.\\./tabs/([^}]+)\\}")[[1]][, 2]
  figures <- stringr::str_match_all(text, "\\{\\.\\./figs/([^}]+)\\}")[[1]][, 2]
  expect_gt(length(tables), 0)
  expect_gt(length(figures), 0)
  expect_true(all(file.exists(table_file(tables))))
  expect_true(all(file.exists(project_file("figs", figures))))
})
