rename_to_generic_cols <- function(data, var, var_geolevel, var_crossing = NULL) {
  
  geolevel <- GEOLEVEL_KEYS$geolevelcode[GEOLEVEL_KEYS$geolevelvar == var_geolevel] 

  data %>%
    mutate(geolevelcode = geolevel) %>%
    rename(!!!setNames(c(var, var_geolevel), c("var_value", "geoitemcode"))) %>%
    {if (!is.null(var_crossing)) rename(., !!!setNames(var_crossing, paste0("crossing", seq_along(var_crossing)))) else .}
    
  
}

format_output_cols <- function(data, var, var_label_input) {
  
  data %>%
    mutate(var = var,
           var_label = var_label_input,
           value_label = to_character(var_value),
           var_value = haven::zap_labels(var_value),
           across(starts_with("crossing"), ~ to_character(.)),
           geoitemcode = as.numeric(geoitemcode)) %>%
    select(var, var_label, var_value, value_label, geolevelcode, geoitemcode, everything())
    
}

recode_crossing_labels <- function(data, crossing_labels) {
  
  if ("crossing1" %in% names(data)) {
    data %>%
      mutate(crossing1 = coalesce(crossing_labels$code[match(crossing1, crossing_labels$label)], ""))
  } else {
    data
  }
    
}

build_swing_name <- function(indicatoren, var, var_value) {
  
  swing_naam <- indicatoren$indicatornaam_swing[indicatoren$indicatornaam_spss %in% var] %>%
    unique() # SVDS TOEGEVOEGD
  
  glue("{swing_naam}_{var_value}")
    
}

get_value_label <- function(data, var, value) {
  
  label <- get_value_labels(data[[var]]) %>%
    data.frame(names = names(.),
               values = (.)) %>%
    filter(values == value) %>%
    pull(names)
  
  if(length(label) == 0) {
    label <- NA_character_
  }
  
  return(label)
}