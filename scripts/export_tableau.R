# Counts for the Tableau dashboard. Run from the repository root.
suppressPackageStartupMessages(library(dplyr))
groups <- c("white" = "White", "black" = "Black", "hispanic" = "Hispanic")

readRDS("data/yg821jf8611_ct_statewide_2020_04_01.rds") %>%
  filter(subject_race %in% names(groups), !is.na(search_conducted), !is.na(subject_sex),
         !is.na(subject_age), subject_age >= 16, !is.na(county_name)) %>%
  mutate(race = unname(groups[as.character(subject_race)]),
         county = sub(" County$", "", county_name), state = "Connecticut",
         year = format(date, "%Y"), sex = as.character(subject_sex),
         hour = as.integer(as.numeric(time) %/% 3600),
         stop_reason = ifelse(is.na(reason_for_stop), "missing", as.character(reason_for_stop))) %>%
  group_by(state, county, year, race, sex, stop_reason, hour) %>%
  summarise(stops = n(), searches = sum(search_conducted),
            hits = sum(search_conducted & contraband_found %in% TRUE), .groups = "drop") %>%
  write.csv("outputs/tableau_stops.csv", row.names = FALSE)
