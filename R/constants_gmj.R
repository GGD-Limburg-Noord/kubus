WEIGHT_VAR <- "weegfactor_gemeentelijk"
UNIT <- "personen"
SOURCE <- "gmj"
PERIOD_VAR <- "Onderzoeksjaar"
THRESHOLD_QUESTION <- 70 # minimale N per vraag
THRESHOLD_CATEGORY <- 70 # minimale N per antwoordcategorie

#GEOLEVELS <- read_xlsx("input/geolevels.xlsx")

GEOLEVEL_KEYS <- data.frame(
  geolevelcode = c("vrln", 
                   "gemeente"
                   ),
  geolevelvar =  c("GGDregio_leerling2023", 
                   "Gemeentecode2023"
                   )
)

VARS_CROSSING <- c(
  NA,
  "GENDER",
  "KLAS",
  "MBOKA3S31"
  )

VARS_GEOLEVEL <- unique(GEOLEVEL_KEYS$geolevelvar)

DEFAULT_CROSSING_SETS <- expand.grid(
  var_geolevel = VARS_GEOLEVEL, 
  var_crossing = VARS_CROSSING, 
  stringsAsFactors = FALSE) 

CROSSING_LABELS <- read_xlsx("input/crossing_labels.xlsx")