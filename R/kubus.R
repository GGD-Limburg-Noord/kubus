compute_counts <- function(data, var, var_geolevel, var_crossing = NULL, weight_var, period, minimum_per_cel = THRESHOLD_CATEGORY) {
  
  vars <- setdiff(c(var, var_geolevel, var_crossing), NA)
  vars_grouping <- setdiff(c(var_geolevel, var_crossing), NA)
  var_label_input <- get_variable_labels(data[[var]])
  
  data %>%
    select(all_of(vars), all_of(weight_var)) %>%
    drop_na(all_of(vars))  %>%
    group_by(across(all_of(vars))) %>%
    summarise(n = n(),
              n_weighted = sum(.data[[weight_var]]),
              .groups = "drop") %>%
    complete(!!! syms(vars), fill = list(n = 0, n_weighted = 0)) %>%
    mutate(n_weighted = if_else(n < minimum_per_cel, -99996, n_weighted)) %>%                                                                         #toegevoegd door KdK 12-11-26
    group_by(across(all_of(vars_grouping))) %>%
    mutate(n_total = sum(n)) %>%
    ungroup() %>%
    rename_to_generic_cols(var, var_geolevel, var_crossing) %>%
    format_output_cols(var, var_label_input) %>%
    mutate(period = period) # SvdS added
  
}

# tibble = compute_counts(DATA_SUBSET, var = INDICATORS_SPSS[1], var_geolevel = "WijkNoord", weight_var = WEIGHT_VAR)
# compute_counts(data_subset, var = spss_indicatoren[1], var_geolevel = "GMVO_wijk", weight_var = WEIGHT_VAR)
# compute_counts(data, var = spss_indicatoren[1], var_geolevel = "GMVO_wijk", var_crossing = c("BMGSO4S1"), weight_var = "weegfactor")
# compute_counts(data, var = spss_indicatoren[1], var_geolevel = "GMVO_wijk", var_crossing = c("BMGSO4S1", "BMLFO4S2"), weight_var = "weegfactor")


compute_counts_by_crossing <- function(data, var, period, period_var = PERIOD_VAR, 
                                       crossing_sets = DEFAULT_CROSSING_SETS, weight_var = WEIGHT_VAR) {
  
  geolevel_vars_used <- unique(crossing_sets$var_geolevel)
  crossing_vars_used <- setdiff(unique(crossing_sets$var_crossing), NA)
  vars <- c(var, geolevel_vars_used, crossing_vars_used, weight_var, period_var) # SvdS added: period_var
  
  data_subset <- data %>%
    filter(.data[[period_var]] == period) %>% # SvdS added: filter op jaar 
    filter(!is.na(.data[[weight_var]])) %>% # SvdS added: filter op deelnemers met weegfactor
    filter(.data[[weight_var]] != 0) %>% # SvdS added: filter op deelnemers met weegfactor die anders is dan 0
    select(all_of(vars))
  
  pmap(crossing_sets, function(var_geolevel, var_crossing) {
    compute_counts(
      data = data_subset, 
      var = var,
      var_geolevel = var_geolevel,
      var_crossing = if (is.na(var_crossing)) NULL else var_crossing, 
      weight_var = weight_var,
      period = period # SvdS added: period = period
    )
  }) %>%
    bind_rows()
  
}


convert_counts_to_cube <- function(data, crossing_labels, indicatoren) {

  aantallen_gewogen <- data %>%
    mutate(variablecode = build_swing_name(indicatoren, var, var_value),
           periodcode = period) %>%
    {if ("crossing1" %in% names(data)) recode_crossing_labels(., crossing_labels) else .} %>%
    mutate(cubemembers = if("crossing1" %in% names(data)) crossing1 else NA_character_) %>%          
    select(variablecode, periodcode, geolevelcode, geoitemcode, cubemembers, n_weighted, n_total) 

  aantallen_ongewogen <- aantallen_gewogen %>%
    distinct(geolevelcode, geoitemcode, cubemembers, .keep_all = TRUE) %>%
    mutate(variablecode = str_replace(variablecode, "_[0-9]$", "_ong")) %>%
    select(everything(), value = n_total, -n_weighted) 

  aantallen_gewogen %>%
    select(everything(), value = n_weighted, -n_total) %>%
    bind_rows(aantallen_ongewogen)
  
}

# compute_counts_by_crossing(data, var = spss_indicatoren[1]) %>%
#   convert_counts_to_cube(CROSSING_LABELS, indicatoren, period = 2025)

# data = results[[1]]
# crossing_labels = CROSSING_LABELS
# indicatoren = INDICATOR_OVERVIEW
# period = PERIOD


build_metadata <- function(data_list, indicatoren, indicatoren_cat = NULL, 
                           unit = UNIT, source = SOURCE, threshold = THRESHOLD_QUESTION, 
                           filter_binary = TRUE, add_name_and_description = FALSE) {
  
  meta_indicatorenoverzicht <- indicatoren %>%
    distinct(indicatornaam_spss, .keep_all = TRUE) %>% # SvdS toegevoegd zodat van indicatoren met meerdere jaren niet meerdere keren de metadata gemaakt wordt
    select(var = indicatornaam_spss, 
           swingnaam = indicatornaam_swing,
           name_swing,
           description_swing,
           RoundOff = roundoff_swing)
  
  meta_databestand <- data_list %>%
    bind_rows() %>%
    select(var, var_label, var_value, value_label) %>%
    distinct()
  
  meta_bron <- meta_indicatorenoverzicht %>%
    left_join(meta_databestand, by = "var")
  
  meta_indicatoren <- meta_bron %>%
    mutate(`Indicator code` = paste0(swingnaam, "_", var_value), 
           Unit = unit,
           Source = source,
           `Data type` = "Numeric",
           Visible = 0,
           Cube = 1) %>%
    select(swingnaam,
           `Indicator code`,
           Name = name_swing,
           Description = description_swing,
           Unit,
           Source,
           `Data type`,
           Visible,
           Cube,
           RoundOff)
  
  meta_ongewogen <- meta_indicatoren %>%
    select(-`Indicator code`, -Name) %>%
    distinct() %>%
    mutate(`Indicator code` = paste0(swingnaam, "_ong"), 
           Name = "Totaal aantal ongewogen")
  
  meta_gewogen <- meta_indicatoren %>%
    group_by(swingnaam) %>%
    mutate(Formula = str_c(`Indicator code`, collapse = "+")) %>%
    ungroup() %>%
    mutate(`Indicator code` = paste0(swingnaam, "_gew"), 
           Name = "Totaal aantal gewogen") %>%
    distinct()
  
  meta_percentages <- meta_indicatoren %>%
    group_by(swingnaam) %>%
    mutate(Formula = str_c(`Indicator code`, collapse = "+")) %>%
    ungroup() %>%
    mutate(Formula = glue("({`Indicator code`}/({Formula}))*100"),
           `Indicator code` = paste0(`Indicator code`, "_perc"),
           Name = Name,
           Unit = "p",
           `Data type` = "Percentage (mean)",
           `Aggregation indicator` = paste0(swingnaam, "_gew"),
           `Threshold value` = threshold, # SvdS aangepast
           `Threshold indicator` = paste0(swingnaam, "_ong"), 
           Visible = 1)
  
  if (filter_binary) {
    
    meta_percentages <- meta_percentages %>%
      group_by(swingnaam) %>%
      filter(!(n_distinct(`Indicator code`) == 2 & str_detect(`Indicator code`, "0_perc$"))) %>%
      ungroup()
    
  }
  
  metadata <- meta_indicatoren %>%
    bind_rows(meta_gewogen) %>%
    bind_rows(meta_ongewogen) %>%
    bind_rows(meta_percentages) %>%
    arrange(swingnaam) %>%
    select(`Indicator code`, Name, Description, Unit, Source, `Aggregation indicator`,
           Formula, `Data type`, Visible, `Threshold value`, `Threshold indicator`,
           Cube, RoundOff)
  
  if (add_name_and_description) {
    
    metadata <- INDICATORS_CAT %>% 
      select(`Indicator code` = indicatornaam_swing,
             Name = name_swing,
             Description = description_swing) %>%
      mutate(`Indicator code` = paste0(`Indicator code`, "_perc")) %>%
      right_join(metadata, 
                 by = "Indicator code", 
                 suffix = c("_x", "_y")) %>%
      mutate(Name = coalesce(Name_x, Name_y),
             Description = coalesce(Description_x, Description_y)) %>%
      select(`Indicator code`, Name, Description, everything(), -Name_x, -Name_y, -Description_x, -Description_y) %>%
      arrange(Visible)
    
  }
  
  
  # Check of er namen langer zijn dan 100 tekens
  if (metadata %>% filter(nchar(Name) > 100) %>% nrow() > 0) {
    
    metadata %>%  
      filter(nchar(Name) > 100) %>% 
      pull(Name) %>%
      unique() -> long_names
    
    warning(glue("De naam van deze indicatoren is te lang (> 100 tekens): 
                 \n{paste(long_names, collapse = '\n')}"))
    
  }
  
  return(metadata)
  
}

# build_metadata(results, INDICATOR_OVERVIEW)

# Name samenstellen op basis van Name + value_label
# Of vooraf de SPSS labels aanpassen of achteraf de metadata aanpassen

make_cat_var <- function(data, indicatoren) {
  
  if (length(grep("_", indicatoren$indicatornaam_spss)) == 0) {
    
    data_met_cat <- data
    
    warning("Er zijn geen indicatoren met _ in het indicatorenoverzicht. Er worden geen nieuwe variabelen aangemaakt.")
    
  } else {
    
    dummy_cols(data,
               select_columns = unique(str_extract(indicatoren$indicatornaam_spss[grep("_", indicatoren$indicatornaam_spss)], '.+(?=_[0-9]+$)')),
               ignore_na = T) -> data_met_cat
  
  # Voeg labels toe aan categorische indicatoren
  names(data_met_cat) %>%
    grep("_[0-9]$", ., value = TRUE) %>% # Selecteer variabelen met _
    sapply(function(x) {
      
      source_var <- str_extract(x, '.+(?=_[0-9]+$)')
      
      paste0(get_variable_labels(data_met_cat[source_var]), ": ",
             val_label(data_met_cat[source_var], sub(".*_", "", x)))
      
    }) -> labels
  
    data_met_cat %>% 
    set_variable_labels(!!!labels) -> data_met_cat
    
  }
  
  return(data_met_cat)
}