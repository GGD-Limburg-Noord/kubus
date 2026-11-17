# Voorbeeld
compute_counts(data, "LLLBO2S19", c("GMVO_wijk"), "weegfactor")

# Voorbeeld
compute_counts_by_crossing(data, "LLSKO215")

# Voorbeeld
compute_counts_by_crossing(data, "LLRAO2S14") %>%
  convert_counts_to_cube(geolevels, crossing_labels, indicatoren, period = 2025)

