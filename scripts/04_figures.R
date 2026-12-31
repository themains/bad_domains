# 04_figures.R
# Draw the manuscript's figures into figs/.

exposure <- arrow::read_parquet(exposure_file)
domains <- arrow::read_parquet(domains_file) |> flag_domains()
pages <- arrow::read_parquet(upstream_file("restricted", "pages.parquet")) |>
  dplyr::filter(!is.na(private_domain)) |>
  dplyr::mutate(all_seconds_p99 = stats::quantile(seconds, 0.99)) |>
  dplyr::left_join(domains, by = "private_domain", relationship = "many-to-one") |>
  dplyr::mutate(verdict = dplyr::case_when(
    is_malicious ~ "Malicious",
    is_clean ~ "Non-malicious"
  )) |>
  dplyr::filter(!is.na(verdict) | malicious > 0)
judged_pages <- dplyr::filter(pages, !is.na(verdict))

# 1. Exposure by birth year (fig:exposure-by-birth-year) ---

set.seed(2022)
curve <- bootstrap_birth_year_curve(exposure, "malicious_sites")
plot <- plot_birth_year_curve(curve) +
  ggplot2::labs(x = "Birth year", y = "Unique malicious sites visited")
save_figure(plot, "exposure_by_birth_year", png = TRUE)

# 2. Dwelling time (fig:dwelling-time, fig:dwelling-time-by-flags) ---

length_shares <- judged_pages |>
  dplyr::count(verdict, seconds) |>
  dplyr::arrange(seconds) |>
  dplyr::mutate(share = n / sum(n), cumulative = cumsum(share), .by = verdict)
time_axis <- list(
  ggplot2::scale_x_continuous(breaks = seq(0, 90, 15)),
  ggplot2::scale_y_continuous(labels = scales::percent),
  theme_paper()
)
histogram <- ggplot2::ggplot(length_shares, ggplot2::aes(seconds, share, fill = verdict)) +
  ggplot2::geom_col(width = 1) +
  ggplot2::facet_wrap(ggplot2::vars(verdict), ncol = 1) +
  ggplot2::scale_fill_manual(values = flag_colors, guide = "none") +
  ggplot2::coord_cartesian(xlim = c(0, 90)) +
  ggplot2::labs(x = "Dwelling time (seconds)", y = "Share of visits") +
  time_axis
cumulative <- ggplot2::ggplot(length_shares, ggplot2::aes(seconds, cumulative, color = verdict)) +
  ggplot2::geom_step(linewidth = 0.7) +
  ggplot2::scale_color_manual(values = flag_colors) +
  ggplot2::coord_cartesian(xlim = c(0, 90), ylim = c(0, 1)) +
  ggplot2::labs(x = "Dwelling time (seconds)", y = "Cumulative share of visits", color = NULL) +
  time_axis
save_figure(patchwork::wrap_plots(histogram, cumulative), "dwelling_time", height = 4)

capped_pages <- dplyr::mutate(pages, seconds = pmin(seconds, all_seconds_p99))
typical <- capped_pages |>
  dplyr::filter(verdict == "Non-malicious") |>
  dplyr::summarize(median = stats::median(seconds), mean = mean(seconds))
flagged_pages <- capped_pages |>
  dplyr::filter(malicious > 0) |>
  dplyr::mutate(flags = pmin(malicious, 12)) |>
  dplyr::mutate(n = dplyr::n(), .by = flags) |>
  dplyr::arrange(flags) |>
  dplyr::mutate(label = forcats::fct_rev(forcats::fct_inorder(sprintf(
    "%s  (%s visits)",
    dplyr::if_else(flags == 12, paste0("12\u2013", max(domains$malicious)), as.character(flags)),
    scales::comma(n)
  ))))
plot <- ggplot2::ggplot(flagged_pages, ggplot2::aes(seconds, label)) +
  ggplot2::geom_vline(xintercept = typical$median, linetype = "dotted", color = "grey40") +
  ggplot2::geom_vline(xintercept = typical$mean, linetype = "dashed", color = "grey40") +
  ggdist::stat_slab(
    fill = "grey80", height = 0.75, normalize = "groups",
    density = ggdist::density_bounded(bounds = c(0, NA), adjust = 2)
  ) +
  ggdist::stat_interval(.width = c(.5, .7, .8), linewidth = 2.5) +
  ggplot2::stat_summary(fun = stats::median, geom = "point", shape = 18, size = 2.6, color = "#CB181D") +
  ggplot2::stat_summary(fun = mean, geom = "point", size = 1.6) +
  ggplot2::scale_color_brewer(palette = "Blues", labels = \(x) scales::percent(as.numeric(x))) +
  ggplot2::coord_cartesian(xlim = c(0, 100)) +
  ggplot2::labs(x = "Dwelling time (seconds)", y = "Vendors flagging the site", color = "Middle") +
  theme_paper()
save_figure(plot, "dwelling_time_by_flags", height = 6.5)

# 3. Repeat visits and concentration (fig:one-page-share, fig:visit-concentration) ---

by_person <- judged_pages |>
  dplyr::count(caseid, verdict, private_domain, name = "visits") |>
  dplyr::summarize(
    one_page_share = mean(visits == 1),
    concentration = gini(visits),
    visits = sum(visits),
    .by = c(caseid, verdict)
  )
save_figure(
  plot_by_verdict(by_person, one_page_share, "Share of visited sites on which a person loaded one page"),
  "one_page_share"
)
by_person |>
  dplyr::filter(visits >= 5) |>
  plot_by_verdict(concentration, "Concentration of visits across sites (Gini coefficient)") |>
  save_figure("visit_concentration")

# 4. Time of day (fig:visits-by-hour) ---

plot <- judged_pages |>
  dplyr::mutate(hour = as.integer(substr(started_at_local, 12, 13))) |>
  dplyr::count(verdict, hour) |>
  # The day starts at 6 am so that the night is unbroken.
  dplyr::mutate(share = n / sum(n), hours_from_6 = (hour - 6) %% 24, .by = verdict) |>
  ggplot2::ggplot(ggplot2::aes(hours_from_6, share, color = verdict)) +
  ggplot2::geom_line(linewidth = 0.7) +
  ggplot2::geom_point(size = 1.5) +
  ggplot2::scale_color_manual(values = flag_colors) +
  ggplot2::scale_x_continuous(
    breaks = seq(0, 21, 3), labels = c("6 am", "9 am", "12 pm", "3 pm", "6 pm", "9 pm", "12 am", "3 am")
  ) +
  ggplot2::scale_y_continuous(labels = scales::percent, limits = c(0, NA)) +
  ggplot2::labs(x = "Hour the visit started", y = "Share of visits", color = NULL) +
  theme_paper()
save_figure(plot, "visits_by_hour")

# 5. Skewness of the exposure measures (fig:exposure-skewness) ---

plot <- exposure |>
  tidyr::pivot_longer(dplyr::all_of(names(outcome_labels)), names_to = "outcome") |>
  dplyr::reframe(
    percentile = seq(0, 95, 5),
    share_of_maximum = stats::quantile(value, percentile / 100) / max(value),
    .by = outcome
  ) |>
  dplyr::mutate(outcome = forcats::fct_inorder(outcome_labels[outcome])) |>
  ggplot2::ggplot(ggplot2::aes(percentile, share_of_maximum, color = outcome, linetype = outcome)) +
  ggplot2::geom_line(linewidth = 0.7) +
  ggplot2::scale_color_manual(values = c("#08519C", "grey55", "grey20", "#D94801")) +
  ggplot2::scale_y_continuous(labels = scales::percent) +
  ggplot2::labs(x = "Percentile of respondents", y = "Share of the highest value", color = NULL, linetype = NULL) +
  ggplot2::guides(color = ggplot2::guide_legend(nrow = 2)) +
  theme_paper()
save_figure(plot, "exposure_skewness")
