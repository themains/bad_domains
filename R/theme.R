flag_colors <- c(Malicious = "#08519C", `Non-malicious` = "grey55")

theme_paper <- function() {
  ggplot2::theme_minimal(base_size = 11, base_family = "sans") +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold"),
      legend.position = "top",
      plot.title.position = "plot"
    )
}

# `png = TRUE` only for figures shown on GitHub, which cannot display PDFs.
save_figure <- function(plot, name, width = 6.5, height = 4, png = FALSE) {
  path <- project_file("figs", name)
  ggplot2::ggsave(paste0(path, ".pdf"), plot, width = width, height = height, device = grDevices::cairo_pdf)
  if (png) ggplot2::ggsave(paste0(path, ".png"), plot, width = width, height = height, dpi = 180, bg = "white")
}

plot_birth_year_curve <- function(curve) {
  # Boundaries of the age groups, by the age reached in 2022.
  first_years <- 2022 - c(65, 50, 35, 25) + 0.5
  ggplot2::ggplot(curve, ggplot2::aes(birthyr, estimate)) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = lower, ymax = upper), fill = "grey85") +
    ggplot2::geom_line(color = "#08519C", linewidth = 0.8) +
    ggplot2::geom_vline(xintercept = first_years, linetype = "dotted", color = "grey50") +
    ggplot2::scale_x_continuous(
      breaks = seq(1930, 2000, 10),
      sec.axis = ggplot2::dup_axis(
        breaks = c(1943.5, 1965, 1980, 1992.5, 2001),
        labels = c("65+", "50\u201364", "35\u201349", "25\u201334", "<25"),
        name = NULL
      )
    ) +
    ggplot2::expand_limits(y = 0) +
    theme_paper()
}

plot_by_verdict <- function(data, column, label) {
  ggplot2::ggplot(data, ggplot2::aes({{ column }}, fill = verdict)) +
    ggplot2::geom_histogram(
      ggplot2::aes(y = ggplot2::after_stat(density * width)),
      binwidth = 0.05, boundary = 0
    ) +
    ggplot2::facet_wrap(ggplot2::vars(verdict), ncol = 1) +
    ggplot2::scale_fill_manual(values = flag_colors, guide = "none") +
    ggplot2::scale_y_continuous(labels = scales::percent) +
    ggplot2::labs(x = label, y = "Share of people") +
    theme_paper()
}
