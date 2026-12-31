# Codes: https://cps.ipums.org/cps-action/variables
code_cps <- function(records) {
  records |>
    dplyr::rename_with(tolower) |>
    # March supplement records repeat the sample and carry no basic monthly weight.
    dplyr::filter(age >= 18, wtfinl > 0) |>
    dplyr::transmute(
      weight = wtfinl,
      age,
      gender = dplyr::if_else(sex == 1, "Male", "Female"),
      race = dplyr::case_when(
        dplyr::between(hispan, 1, 899) ~ "Hispanic",
        race == 100 ~ "White",
        race == 200 ~ "Black",
        race %in% c(650, 651, 652, 809) ~ "Asian",
        .default = "Other"
      ),
      education = dplyr::case_when(
        educ <= 73 ~ "HS or Below",
        educ < 111 ~ "Some college or 2-year degree",
        educ == 111 ~ "College",
        .default = "Postgrad"
      ),
      age_group = cut(age, c(17, 24, 34, 49, 64, Inf), c("<25", "25-34", "35-49", "50-64", "65+")),
      region = c("Northeast", "Midwest", "South", "West")[region %/% 10]
    )
}

#' Weighted percentage of people in each level of each column
group_percentages <- function(data, columns) {
  data |>
    dplyr::select(weight, dplyr::all_of(columns)) |>
    tidyr::pivot_longer(!weight, names_to = "group", values_to = "level", values_transform = as.character) |>
    dplyr::filter(!is.na(level)) |>
    dplyr::summarize(weight = sum(weight), .by = c(group, level)) |>
    dplyr::mutate(percent = 100 * weight / sum(weight), .by = group) |>
    dplyr::select(!weight)
}
