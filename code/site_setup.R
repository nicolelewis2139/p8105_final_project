# shared chart settings, sourced by every page's setup chunk
knitr::opts_chunk$set(
  fig.width = 8, fig.asp = 0.6, out.width = "100%", dpi = 150,
  message = FALSE, warning = FALSE)

theme_set(
  theme_minimal(base_size = 13) +
    theme(
      legend.position = "bottom",
      plot.title = element_text(face = "bold", color = "#6E0B1A"),
      plot.title.position = "plot"))

award_colors = c(
  "Selected Restaurants" = "#D98299",
  "Bib Gourmand"         = "#C04760",
  "1 Star"               = "#9E1027",
  "2 Stars"              = "#6E0B1A",
  "3 Stars"              = "#3A0510")

site_red  = "#B3122B"   # single-color bars, points, lines
site_low  = "#FBEFF2"   # low end of continuous color scales
site_high = "#6E0B1A"   # high end of continuous color scales