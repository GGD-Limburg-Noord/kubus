# Inladen excelbestanden

#GEOLEVELS <- read_xlsx("input/geolevels.xlsx")
ALGEMEEN <- read_xlsx("input/input.xlsx", sheet = 'Algemeen')
CROSSINGS <- read_xlsx("input/input.xlsx", sheet = 'Kruisingen')
GEOLEVEL_KEYS <- read_xlsx("input/input.xlsx", sheet = 'Gebiedsniveaus') %>%
  mutate(geolevelvar = variabele, .keep = "unused")

# Definiëren van variabelen
WEIGHT_VAR <- ALGEMEEN$weegfactor
UNIT <- ALGEMEEN$`unit swing`
SOURCE <- ALGEMEEN$`source swing`
PERIOD_VAR <- ALGEMEEN$jaarvariabele
THRESHOLD_QUESTION <- ALGEMEEN$`minimale N per vraag`
THRESHOLD_CATEGORY <- ALGEMEEN$`minimale N per antwoordcategorie`

# GEOLEVEL_KEYS <- data.frame(
#   geolevelcode = c("vrln", 
#                    "gemeente"
#                    ),
#   geolevelvar =  c("GGDregio_leerling2023", 
#                    "Gemeentecode2023"
#                    )
# )
VARS_GEOLEVEL <- unique(GEOLEVEL_KEYS$geolevelvar)

VARS_CROSSING <- c(NA, unique(CROSSINGS$variabele))
CROSSING_LABELS <- CROSSINGS %>% select(label, code)

DEFAULT_CROSSING_SETS <- expand.grid(
  var_geolevel = VARS_GEOLEVEL, 
  var_crossing = VARS_CROSSING, 
  stringsAsFactors = FALSE) 

# Verwijderen van tijdelijke bestanden
rm(ALGEMEEN, CROSSINGS)