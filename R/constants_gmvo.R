WEIGHT_VAR <- "ewGGD"             # 2024, 2022, 2016
#WEIGHT_VAR <- "ewGGDkern"         # 2020
#WEIGHT_VAR <- "weegfactor3"       # 2012
UNIT <- "personen"
SOURCE <- "gmvo"
PERIOD_VAR <- "Onderzoeksjaar" # indicator die jaar aangeeft
THRESHOLD_QUESTION <- 5 # minimale N per vraag
THRESHOLD_CATEGORY <- 50 # minimale N per antwoordcategorie

GEOLEVELS <- read_xlsx("input/geolevels.xlsx")

## Geolevels 
# LET OP: zorg dat deze worden aangemaakt in main.R als ze niet in de data staan (in dit geval: alles behalve WijkNoord)
#2024
GEOLEVEL_KEYS <- data.frame(
  geolevelcode = c("nederland", "provincie", "vrln", "gemeente", "wijkdef"),
  geolevelvar = c("Nederland", "provincie", "LimburgNoord", "Gemeentecode", "WijkNoord"))

#trends
# GEOLEVEL_KEYS <- data.frame(
#   geolevelcode = c("nederland", "provincie", "vrln", "gemeente"),
#   geolevelvar = c("Nederland", "provincie", "LimburgNoord", "Gemeentecode"))

VARS_GEOLEVEL <- unique(GEOLEVEL_KEYS$geolevelvar)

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

CROSSING_LABELS <- read_xlsx("input/crossing_labels.xlsx")