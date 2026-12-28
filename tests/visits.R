# Run from the repository root. All examples are synthetic.
suppressPackageStartupMessages(library(data.table))
source("scripts/visits.R")

people <- data.frame(caseid = c(2L, 1L), n_uniques_mal = c(1L, 0L))
pages <- data.table(caseid = c(1L, 2L, 2L, 2L, 2L, 3L),
                    private_domain = c("a.test", "a.test", "b.test", "a.test", "", NA))
pairs <- data.table(caseid = c(1L, 2L, 2L),
                    private_domain = c("a.test", "a.test", "b.test"))
counts <- count_pages(pages, pairs, people)
stopifnot(identical(counts$caseid, people$caseid),
          identical(counts$visits, c(3L, 1L)),
          identical(counts$domains, c(2L, 1L)),
          identical(counts$all_pages, c(4L, 1L)))
d <- set_visits(people, counts$visits)
stopifnot(identical(d$rate, c(100 / 3, 0)), identical(d$scaled, c(1, 0)),
          identical(d$squared, c(1, 0)))

fails <- function(expr) inherits(try(expr, silent = TRUE), "try-error")
swapped <- copy(pairs)
swapped[1, private_domain := "c.test"]
stopifnot(fails(count_pages(pages, swapped, people)),
          fails(count_pages(pages, rbind(pairs, pairs[1]), people)),
          fails(count_pages(pages, pairs, rbind(people, people[1, ]))),
          fails(count_pages(pages, pairs, people[1, ])),
          fails(set_visits(people, c(0, 1))),
          fails(set_visits(people, c(1, 1))))

csv <- tempfile(fileext = ".csv")
fwrite(pages, csv)
stopifnot(identical(count_pages(read_pages(csv), pairs, people), counts))
unlink(csv)
if (requireNamespace("arrow", quietly = TRUE)) {
  parquet <- tempfile(fileext = ".parquet")
  arrow::write_parquet(pages, parquet)
  stopifnot(identical(count_pages(read_pages(parquet), pairs, people), counts))
  unlink(parquet)
}
args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
  panel <- analysis_data(args[1])
  sample <- set_visits(panel, panel$visits)
  stopifnot(abs(mean(sample$rate) - 0.13278108) < 1e-8,
            all(quantile(sample$n_uniques_mal, c(.5, .75, .95, .99)) == c(1, 2, 8, 16)))
  model <- lm(n_uniques_mal ~ women + race + educ + age + scaled + squared, sample)
  stopifnot(all(round(coef(model)[c("women", "raceBlack", "age65+")], 4) ==
                  c(-0.6425, 1.5915, -1.5185)))
}
cat("Visit checks passed\n")
