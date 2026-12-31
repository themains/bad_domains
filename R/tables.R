options(
  modelsummary_factory_latex_tabular = "kableExtra",
  modelsummary_format_numeric_latex = "plain"
)

label_level <- function(x) dplyr::coalesce(unname(level_labels[as.character(x)]), as.character(x))
table_file <- function(name) project_file("tabs", paste0(name, ".tex"))

write_table <- function(data, name, digits = 1, header = names(data), rows = NULL, columns = NULL) {
  data <- dplyr::mutate(data, dplyr::across(
    dplyr::where(is.double),
    \(x) scales::number(x, accuracy = 10^-digits, big.mark = ",")
  ))
  is_text <- purrr::map_lgl(data, \(x) !is.numeric(x) && all(stringr::str_detect(x, "[A-Za-z]"), na.rm = TRUE))
  table <- kableExtra::kbl(
    data,
    format = "latex", booktabs = TRUE, linesep = "", format.args = list(big.mark = ","),
    align = dplyr::if_else(is_text | seq_along(data) == 1, "l", "r"), col.names = header
  )
  if (!is.null(rows)) table <- kableExtra::pack_rows(table, index = rows)
  if (!is.null(columns)) table <- kableExtra::add_header_above(table, columns)
  writeLines(table, table_file(name))
}

#' Distribution of one outcome in every demographic group
write_group_table <- function(exposure, outcome, name) {
  distribution <- exposure |>
    tidyr::pivot_longer(
      dplyr::all_of(group_terms),
      names_to = "group", values_to = "level",
      values_transform = as.character
    ) |>
    summarize_distribution(.data[[outcome]], c(.05, .1, .25, .5, .75, .9, .95), .by = c(group, level)) |>
    arrange_groups(exposure)
  write_table(
    dplyr::select(distribution, !group),
    name,
    header = c("", names(distribution)[-(1:2)]),
    rows = count_rows(distribution$group)
  )
  invisible(distribution)
}

#' Put groups and their levels in the order of the upstream factors
arrange_groups <- function(data, exposure) {
  levels <- purrr::map(exposure[group_terms], levels) |> tibble::enframe("group", "level")
  tidyr::unnest(levels, level) |>
    dplyr::inner_join(data, by = c("group", "level")) |>
    dplyr::mutate(group = unname(group_labels[group]), level = label_level(level))
}

# pack_rows() takes the number of rows under each heading.
count_rows <- function(group) c(table(forcats::fct_inorder(group)))

model_terms <- function(data) {
  groups <- purrr::imap(data[group_terms], \(column, group) {
    levels <- levels(column)[-1]
    purrr::set_names(paste0(group_labels[[group]], ": ", label_level(levels)), paste0(group, levels))
  })
  c(
    purrr::list_c(unname(groups)),
    visits_scaled = "Total visits (scaled)",
    visits_squared = "Total visits$^2$ (scaled)",
    `(Intercept)` = "Constant"
  )
}

write_models <- function(models, name, data, digits = 3) {
  table <- modelsummary::modelsummary(
    models,
    output = "latex_tabular", fmt = digits, escape = FALSE,
    coef_map = model_terms(data),
    gof_map = list(
      list(raw = "r.squared", clean = "R$^2$", fmt = 3),
      list(raw = "nobs", clean = "Observations", fmt = \(n) format(n, big.mark = ","))
    ),
    stars = c("$^{c}$" = 0.10, "$^{b}$" = 0.05, "$^{a}$" = 0.01),
    align = paste0("l", strrep("r", length(models)))
  )
  writeLines(table, table_file(name))
}

write_macros <- function(values) {
  stopifnot(!anyDuplicated(names(values)), all(stringr::str_detect(names(values), "^[A-Za-z]+$")))
  lines <- paste0("\\newcommand{\\", names(values), "}{", values, "}")
  writeLines(c("% Written by scripts/05_numbers.R; do not edit.", lines), table_file("numbers"))
}
