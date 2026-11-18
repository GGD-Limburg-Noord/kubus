WEIGHT_VAR <- "ewGGD"             # 2024, 2022, 2016
#WEIGHT_VAR <- "ewGGDkern"         # 2020
#WEIGHT_VAR <- "weegfactor3"       # 2012
UNIT <- "personen"
SOURCE <- "gmvo"
PERIOD <- 2024
MINIMUM_PER_CELL <- 5

# VARS_GEOLEVEL <- c(
#   "provincie",
#   "LimburgNoord",
#   "Gemeentecode",
#   "GMVO_wijk"
# )

## Geolevels 
# worden aangemaakt in main.R, behalve WijkNoord
# Geolevels 2024:
VARS_GEOLEVEL <- c(
  "Nederland",
  "provincie",
  "LimburgNoord",
  "Gemeentecode",
  "WijkNoord"
)

# Geolevels trends (geen wijk):
# VARS_GEOLEVEL <- c(
#   "Nederland",
#   "provincie",
#   "LimburgNoord",
#   "Gemeentecode"
# )

# VARS_CROSSING <- c(
#   NA,
#   "BMGSO4S1",
#   "BMLFO4S2",
#   "BMLFO4S1",
#   "MLOOO4S9"
#   )

# Kruisingen 2024
VARS_CROSSING <- c(
  NA,
  "AGGSA202",               #gender
  "MMOWA202",               #opleiding
  "Leeftijdstatline2",      #leeftijd2cat
  "Lftcat7"                 #leeftijd7cat
)

# Kruisingen trends
# VARS_CROSSING <- c(
#   NA
# )

DEFAULT_CROSSING_SETS <- expand.grid(
  var_geolevel = VARS_GEOLEVEL, 
  var_crossing = VARS_CROSSING, 
  stringsAsFactors = FALSE) 
# %>%
# filter_out(var_geolevel == "GMVO_wijk" & var_crossing %in% c("BMGSO4S1",
#                                                              "BMLFO4S2",
#                                                              "BMLFO4S1",
#                                                              "MLOOO4S9"))

GEOLEVELS <- read_xlsx("data/geolevels.xlsx")

#2024
GEOLEVEL_KEYS <- data.frame(
  geolevelcode = c("nederland", "provincie", "vrln", "gemeente", "wijkdef"),
  geolevelvar = VARS_GEOLEVEL)

#trends
# GEOLEVEL_KEYS <- data.frame(
#   geolevelcode = c("nederland", "provincie", "vrln", "gemeente"),
#   geolevelvar = VARS_GEOLEVEL)

CROSSING_LABELS <- read_xlsx("data/crossing_labels.xlsx")
