labels <- c(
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

write_table <- function(models, n, file) {
  digits <- if (file == "perc_malsites_median_reg") 5L else 3L
  columns <- lapply(models, function(model) {
    b <- model$coef
    stopifnot(all(rownames(b) %in% names(labels)), all(is.finite(b)))
    values <- setNames(rep("", length(labels)), names(labels))
    # Small p-values use the paper's a, b, c convention.
    mark <- ifelse(b[, 4] < .01, "$^{a}$",
                   ifelse(b[, 4] < .05, "$^{b}$", ifelse(b[, 4] < .10, "$^{c}$", "")))
    estimate <- ifelse(round(b[, 1], digits) == 0, 0, b[, 1])
    values[rownames(b)] <- sprintf(
      "%.*f%s (%.*f)", digits, estimate, mark, digits, b[, 2]
    )
    values
  })
  table <- do.call(cbind, columns)
  rownames(table) <- labels
  colnames(table) <- sprintf("(%d)", seq_along(models))
  if (!is.null(models[[1]]$r2)) {
    table <- rbind(table, "R$^2$" = sprintf("%.3f", vapply(models, function(m) m$r2, 0)))
  }
  table <- rbind(table, Observations = format(n, big.mark = ","))
  tex <- knitr::kable(table, format = "latex", booktabs = TRUE,
                      escape = FALSE, align = "c", row.names = TRUE)
  path <- file.path("tabs", paste0("demo_differences_", file, ".tex"))
  writeLines(tex, path)
}
