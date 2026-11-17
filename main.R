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

# Data inladen: Kies welk bestand je in wil laden
#DATA <- haven::read_spss("../../../../4. Analyse/Databestanden/Eindbestanden/Eindbestand Kindmonitor 2025 Provincie Limburg.sav") %>%
DATA <- haven::read_spss("../../../../4. Analyse/Data/Werkbestanden/2024 STAP6_Totaal Limburg en NL DEF (N=454342).sav") %>%
  mutate(Nederland = ifelse(Nederland == 1, 1, NA),
         provincie = ifelse(MIREB201 == 23 | MIREB201 == 24, 12, NA),
         LimburgNoord = ifelse(MIREB201 == 23, 1, NA),
         Gemeentecode = ifelse(MIREB201 == 23, Gemeentecode2, NA))

# Data trendbestand inladen
#2022
DATA <- haven::read_spss("../../../../4. Analyse/Data/Trendbestanden/Deelbestanden/UPDATE2026_Trendbestand 2022 met indicatoren 2024.sav") %>%
  mutate(Nederland = ifelse(Nederland == 1, 1, NA),
         provincie = ifelse(MIREB201 == 23 | MIREB201 == 24, 12, NA),
         LimburgNoord = ifelse(MIREB201 == 23, 1, NA),
         Gemeentecode = ifelse(MIREB201 == 23, Gemeentecode, NA))

#2020
DATA <- haven::read_spss("../../../../4. Analyse/Data/Trendbestanden/Deelbestanden/UPDATE2026_Trendbestand 2020 met indicatoren 2024.sav") %>%
  mutate(Nederland = ifelse(Nederland == 1, 1, NA),
         provincie = ifelse(MIREB201 == 23 | MIREB201 == 24, 12, NA),
         LimburgNoord = ifelse(MIREB201 == 23, 1, NA),
         Gemeentecode = ifelse(MIREB201 == 23, Gemeentecode, NA))

#2016
DATA <- haven::read_spss("../../../../4. Analyse/Data/Trendbestanden/Deelbestanden/UPDATE2026_Trendbestand 2016 met indicatoren 2024.sav") %>%
  mutate(Nederland = ifelse(Nederland == 1, 1, NA),
         provincie = ifelse(MIREB201 == 23 | MIREB201 == 24, 12, NA),
         LimburgNoord = ifelse(MIREB201 == 23, 1, NA),
         Gemeentecode = ifelse(MIREB201 == 23, Gemeentecode, NA))

#2012
DATA <- haven::read_spss("../../../../4. Analyse/Data/Trendbestanden/Deelbestanden/UPDATE2026_Trendbestand 2012 met indicatoren 2024.sav") %>%
  mutate(Nederland = ifelse(Nederland == 1, 1, NA),
         provincie = ifelse(MIREB201 == 23 | MIREB201 == 24, 12, NA),
         LimburgNoord = ifelse(MIREB201 == 23, 1, NA),
         Gemeentecode = ifelse(MIREB201 == 23, Gemeentecode, NA))

# Indicatorenoverzicht inladen
INDICATOR_OVERVIEW <- read_xlsx("analyseschema gmvo_pensioen.xlsx") %>%
  filter(inladen_in_Swing == "Ja") %>%
  # filter_out(Thema == "Achtergrondkenmerken") %>%                              
  select(indicatornaam_swing, 
         indicatornaam_spss,
         name_swing,
         description_swing,
         roundoff_swing)

# Informatie over categorische indicatoren inladen
INDICATORS_CAT <- read_xlsx("analyseschema gmvo_pensioen.xlsx", sheet = "Swingnamen categoriale vars") 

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
                metadata = swing_metadata), paste0("Output/kubusdata nederland, limburg, limburg-noord, gemeenten, wijken 2024", format(Sys.time(), " %d-%m-%y"),".xlsx"))

# Check of er namen langer zijn dan 100 tekens
swing_metadata %>%  
  filter(nchar(Name) > 100) %>% 
  pull(Name) %>%
  unique()
