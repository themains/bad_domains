# 07_readme.R
# Fill in the numbers in README.md from README.Rmd.

exposure <- arrow::read_parquet(exposure_file)
percentiles <- c(.5, .75, .95, .99)
knitr::opts_knit$set(root.dir = project_root)
knitr::knit(project_file("README.Rmd"), project_file("README.md"), quiet = TRUE, envir = environment())
