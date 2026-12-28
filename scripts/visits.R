# The web export contains page records for all devices. The two device
# exports summarize sessions in that same traffic.
read_pages <- function(path) {
  if (grepl("[.]parquet$", path)) {
    return(data.table::as.data.table(arrow::read_parquet(
      path, col_select = c("caseid", "private_domain")
    )))
  }
  data.table::fread(path, select = c("caseid", "private_domain"), na.strings = NULL)
}

count_pages <- function(pages, pairs, people) {
  key <- c("caseid", "private_domain")
  stopifnot(!anyNA(pages$caseid), !anyNA(people$caseid),
            !anyDuplicated(people$caseid), !anyDuplicated(pairs, by = key))
  named <- pages[!is.na(private_domain) & nzchar(private_domain)]
  counts <- named[, .(pages = .N), by = key]

  # Reusing the archived counts of flagged domains requires exactly the
  # same domains for each person. Equal row counts alone cannot show this.
  if (nrow(counts[!pairs, on = key]) || nrow(pairs[!counts, on = key])) {
    stop("Person-domain pairs differ from the exposure data")
  }
  totals <- counts[, .(visits = sum(pages), domains = .N), by = caseid]
  if (!setequal(people$caseid, totals$caseid)) stop("Different respondents")
  all_pages <- pages[, .(all_pages = .N), by = caseid]
  totals <- totals[match(people$caseid, totals$caseid)]
  totals$all_pages <- all_pages$all_pages[match(people$caseid, all_pages$caseid)]
  stopifnot(all(totals$caseid == people$caseid),
            all(people$n_uniques_mal >= 0 & people$n_uniques_mal <= totals$domains))
  totals
}

analysis_data <- function(path) {
  people <- read.csv("data/ind_data.csv")
  pairs <- data.table::fread("data/yg_ind_domain.csv.gz",
                            select = c("caseid", "private_domain"), na.strings = NULL)
  counts <- count_pages(read_pages(path), pairs, people)
  stopifnot(nrow(counts) == 1134,
            all(counts$all_pages - counts$visits == people$n_uniques - people$visits), sum(counts$domains) == 186400,
            sum(counts$visits) == 4398822, sum(counts$all_pages) == 4459369,
            all(people$n_uniques_mal == people$malicious_bool),
            all((people$n_uniques_mal > 0) == (people$malicious_visits > 0)),
            sum(people$n_uniques_mal > 0) == 582)

  # The two archived columns describe different mixtures of pages and
  # sessions. They enter the comparison below only.
  for (v in c("n_uniques", "visits", "all_pages", "named_pages")) {
    n <- switch(v, all_pages = counts$all_pages, named_pages = counts$visits,
                people[[v]])
    cat(sprintf("%s: %d records, %.5f distinct flagged domains per 100\n",
                v, sum(n), mean(100 * people$n_uniques_mal / n)))
  }
  with(people, data.frame(
    n_uniques_mal, mal_visitor = as.integer(n_uniques_mal > 0),
    women = as.integer(gender_lab == "Female"),
    race = relevel(factor(race_lab), "White"),
    educ = relevel(factor(educ_lab), "HS or Below"),
    age = relevel(factor(agegroup_lab), "<25"),
    visits = counts$visits, all_pages = counts$all_pages
  ))
}

set_visits <- function(d, visits) {
  stopifnot(length(visits) == nrow(d), all(is.finite(visits) & visits > 0),
            diff(range(visits)) > 0)
  d$rate <- 100 * d$n_uniques_mal / visits
  d$scaled <- (visits - min(visits)) / diff(range(visits))
  d$squared <- d$scaled^2
  d
}
