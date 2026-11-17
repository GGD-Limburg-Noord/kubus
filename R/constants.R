WEIGHT_VAR <- "weegfactor"
UNIT <- "personen"
SOURCE <- "km"
PERIOD <- 2025

VARS_GEOLEVEL <- c(
  "provincie", 
  "LimburgNoord", 
  "Gemeentecode", 
  "GMVO_wijk"
  )

VARS_CROSSING <- c(
  NA,
  "BMGSO4S1",
  "BMLFO4S2",
  "BMLFO4S1",
  "MLOOO4S9"
  )

DEFAULT_CROSSING_SETS <- expand.grid(
  var_geolevel = VARS_GEOLEVEL, 
  var_crossing = VARS_CROSSING, 
  stringsAsFactors = FALSE) %>%
  filter_out(var_geolevel == "GMVO_wijk" & var_crossing %in% c("BMGSO4S1",
                                                               "BMLFO4S2",
                                                               "BMLFO4S1",
                                                               "MLOOO4S9"))

GEOLEVELS <- read_xlsx("data/geolevels.xlsx")

GEOLEVEL_KEYS <- data.frame(
  geolevelcode = c("provincie", "vrln", "gemeente", "wijkdef"),
  geolevelvar = VARS_GEOLEVEL)

CROSSING_LABELS <- read_xlsx("data/crossing_labels.xlsx")

