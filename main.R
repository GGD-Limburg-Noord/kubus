# Environment leegmaken
rm(list = ls())
 
# Libraries laden
library(glue)
library(haven)
library(labelled)
library(readxl)
library(openxlsx)
library(simplermarkdown)
library(tidyverse)
library(dplyr)
library(sjlabelled)
  
# Functies laden
list.files("R/", full.names = TRUE) %>%
  discard(~ str_detect(.x, "examples\\.R$")) %>%
  walk(source)

# Data inladen
DATA <- haven::read_spss("../../../../4. Analyse/Databestanden/Eindbestanden/Eindbestand Kindmonitor 2025 Provincie Limburg.sav") %>%
  mutate(LimburgNoord = ifelse(GGDregio == "Limburg-Noord", 1, NA),
         provincie = 12,
         Gemeentecode = ifelse(GGDregio == "Limburg-Noord", Gemeentecode, NA))

# Indicatorenoverzicht inladen
INDICATOR_OVERVIEW <- read_xlsx("../../../Themaboom Kindmonitor 2025.xlsx") %>%
  filter(`Inladen in Swing` == "Ja") %>%
  filter_out(Thema == "Achtergrondkenmerken") %>%                              
  select(indicatornaam_swing = `Indicatornaam swing`, 
         indicatornaam_spss = `Indicatornaam SPSS`,
         name_swing = `Name Swing`,
         description_swing = `Description Swing`,
         roundoff_swing = `Roundoff`)

# Informatie over categorische indicatoren inladen
INDICATORS_CAT <- read_xlsx("../../../Themaboom Kindmonitor 2025.xlsx", sheet = "Swingnamen categoriale vars") 

# Filteren op indicatoren die in Swing moeten worden ingeladen
INDICATORS_SPSS <- pull(INDICATOR_OVERVIEW, indicatornaam_spss)

# Check of alle indicatoren voorkomen in de data
if(length(INDICATORS_SPSS[!INDICATORS_SPSS %in% names(DATA)]) == 0) {
  
  print("Alle indicatoren komen voor in de data.")
  
  } else { print("Niet alle indicatoren uit de themaboom komen voor in de data")
    
}

# Alleen de relevante indicatoren voor de analyse uit de data selecteren
# Hierdoor wordt het script sneller
DATA_SUBSET <- DATA %>%
  select(all_of(setdiff(c(INDICATORS_SPSS, VARS_GEOLEVEL, VARS_CROSSING, WEIGHT_VAR), NA)))

# Cijfers per indicator berekenen
results <- map(INDICATORS_SPSS, function(x) compute_counts_by_crossing(DATA_SUBSET, x), .progress = TRUE)

# Cijfers omzetten naar kubusdata
swing_data <- map(results, function(x) convert_counts_to_cube(x, CROSSING_LABELS, INDICATOR_OVERVIEW, period = PERIOD)) %>%
  bind_rows()

# Metadata aanmaken
swing_metadata <- build_metadata(results, INDICATOR_OVERVIEW)

# Kubusdata en metadata opslaan
write.xlsx(list(data = swing_data,
                metadata = swing_metadata), paste0("Output/kubusdata limburg, limburg-noord, gemeenten en wijken", format(Sys.time(), " %d-%m-%y"),".xlsx"))

# Check of er namen langer zijn dan 100 tekens
swing_metadata %>%  
  filter(nchar(Name) > 100) %>% 
  pull(Name) %>%
  unique()
