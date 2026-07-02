# =============================================================================
# CDC VSRR Provisional Maternal Death Counts and Rates
# Source: https://data.cdc.gov/d/e2d5-ggg7
# =============================================================================

library(dplyr)

# --- 1. Download raw data ---
process <- dcf::dcf_process_record()
raw_state <- dcf::dcf_download_cdc("e2d5-ggg7", "raw", process$raw_state)

# --- 2. Check for changes ---
if (!identical(process$raw_state, raw_state)) {

  # --- 3. Read raw data ---
  raw <- vroom::vroom(
    "raw/e2d5-ggg7.csv.xz",
    show_col_types = FALSE
  )

  # --- 4. Transform to standard wide format ---
  age_recode <- c(
    "Total" = "Overall",
    "Under 25 years" = "<25",
    "25-39 years" = "25-39",
    "40 years and over" = "40+"
  )

  race_ethnicity_recode <- c(
    "Total" = "Overall",
    "Hispanic" = "Hispanic",
    "White, Non-Hispanic" = "White",
    "Black, Non-Hispanic" = "Black",
    "Asian, Non-Hispanic" = "Asian",
    "American Indian or Alaska Native, Non-Hispanic" = "AIAN",
    "Native Hawaiian or Other Pacific Islander, Non-Hispanic" = "NHPI"
  )

  data_standard <- raw %>%
    mutate(
      geography = "00",
      time = as.Date(`Month Ending Date`, "%m/%d/%Y"),
      age = if_else(Group == "Age", age_recode[Subgroup], "Overall"),
      race_ethnicity = if_else(
        Group == "Race and Hispanic origin",
        race_ethnicity_recode[Subgroup],
        "Overall"
      ),
      vssr_suppressed_flag = if_else(
        grepl("suppressed", Footnote, fixed = TRUE), 1L, 0L
      ),
      vssr_rate_unreliable_flag = if_else(
        grepl("unreliable", Footnote, fixed = TRUE), 1L, 0L
      ),
      vssr_maternal_deaths = as.numeric(gsub(",", "", `Maternal Deaths`)),
      vssr_maternal_deaths = if_else(
        vssr_suppressed_flag == 1L, 5, vssr_maternal_deaths
      ),
      vssr_live_births = as.numeric(gsub(",", "", `Live Births`)),
      vssr_maternal_mortality_rate = as.numeric(`Maternal Mortality Rate`)
    ) %>%
    select(
      geography, time, age, race_ethnicity,
      vssr_maternal_deaths, vssr_live_births, vssr_maternal_mortality_rate,
      vssr_suppressed_flag, vssr_rate_unreliable_flag
    ) %>%
    arrange(time, age, race_ethnicity)

  # --- 5. Write standardized output ---
  vroom::vroom_write(data_standard, "standard/data.csv.gz", ",")

  # --- 6. Update process record ---
  process$raw_state <- raw_state
  dcf::dcf_process_record(updated = process)
}
