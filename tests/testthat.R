root <- rprojroot::find_root(rprojroot::has_file("DESCRIPTION"))
withr::with_dir(root, {
  source("R/config.R")
  for (module in list.files("R", full.names = TRUE)) source(module)
})
testthat::test_dir(file.path(root, "tests", "testthat"), env = globalenv(), stop_on_failure = TRUE)
