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
library(fastDummies)

# Functies laden
list.files("R/", full.names = TRUE) %>%
  discard(~ str_detect(.x, "examples\\.R$")) %>%
  discard(~ str_detect(.x, "constants.R$")) %>% # Alleen juiste contstants inladen
  walk(source)

# Data inladen: Kies welk bestand je in wil laden
DATA <- haven::read_spss(file.choose()) 

# Indicatorenoverzicht inladen
INDICATOR_OVERVIEW <- read_xlsx("input/indicators.xlsx") %>%
  filter(filter == 0) %>%                                
  select(indicatornaam_swing = `Indicatornaam swing`, 
         indicatornaam_spss = `Indicatornaam SPSS`,
         name_swing = `Name Swing`,
         description_swing = `Description Swing`,
         roundoff_swing = `Roundoff`,
         time = jaar)

# Informatie over categorische indicatoren inladen
make_cat_var(data = DATA, indicatoren = INDICATOR_OVERVIEW) -> DATA

# Alternatief: laad een losse excelsheet met informatie over categorische variabelen in
# Gebruik je dit, voeg dan ook bij de functie swing_metadata hieronder dit argument toe: add_name_and_description = FALSE
#INDICATORS_CAT <- read_xlsx("analyseschema gmvo_pensioen.xlsx", sheet = "Swingnamen categoriale vars") 

# Filteren op indicatoren die in Swing moeten worden ingeladen
INDICATORS_SPSS <- pull(INDICATOR_OVERVIEW, indicatornaam_spss)
OVERVIEW <- data.frame(INDICATOR_SPSS = INDICATOR_OVERVIEW$indicatornaam_spss, 
                       PERIOD = INDICATOR_OVERVIEW$time)

# Check of alle indicatoren voorkomen in de data
if(length(INDICATORS_SPSS[!INDICATORS_SPSS %in% names(DATA)]) == 0) {
  
  print("Alle indicatoren komen voor in de data.")
  
} else { 
  
  print("Niet alle indicatoren uit het indicatoroverzicht voor in de data. Deze indicatoren missen in de data: ")
  noquote(INDICATORS_SPSS[!INDICATORS_SPSS %in% names(DATA)])
  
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
# Check of er output map is, maak deze anders aan
if(!"output" %in% dir()) {
  dir.create("output")
}

# Sla data op
write.xlsx(list(data = swing_data,
                metadata = swing_metadata), paste0("Output/kubusdata nederland, limburg, limburg-noord, gemeenten, wijken 2024", format(Sys.time(), " %d-%m-%y"),".xlsx"))

# Check of er namen langer zijn dan 100 tekens
swing_metadata %>%  
  filter(nchar(Name) > 100) %>% 
  pull(Name) %>%
  unique()
