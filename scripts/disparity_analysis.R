# Racial disparity in searches, Connecticut State Patrol stops (Oct 2013 to Oct 2015)
# Run from the repository root: Rscript scripts/disparity_analysis.R
suppressPackageStartupMessages({library(dplyr); library(ggplot2)})
dir.create("outputs", showWarnings = FALSE)

raw <- readRDS("data/yg821jf8611_ct_statewide_2020_04_01.rds")
groups <- c("white" = "White", "black" = "Black", "hispanic" = "Hispanic")

d <- raw %>%
  filter(subject_race %in% names(groups), !is.na(search_conducted), !is.na(subject_sex),
         !is.na(subject_age), subject_age >= 16, !is.na(county_name)) %>%
  mutate(race = factor(groups[as.character(subject_race)], levels = unname(groups)),
         year = factor(format(date, "%Y")),
         reason = ifelse(is.na(reason_for_stop), "missing", as.character(reason_for_stop)),
         contraband = contraband_found %in% TRUE)
cat("Raw stops:", nrow(raw), " Analysed:", nrow(d), "\n")

# 1. Search rate and hit rate (share of searches that found contraband)
rates <- d %>% group_by(race) %>%
  summarise(stops = n(), searches = sum(search_conducted),
            hits = sum(contraband & search_conducted), .groups = "drop") %>%
  mutate(search_rate = searches / stops, hit_rate = hits / searches)
print(as.data.frame(rates)); write.csv(rates, "outputs/rates_by_race.csv", row.names = FALSE)

# 2. Logistic regression: odds of being searched relative to White drivers
# Rows are grouped into counts first: same estimates, far less memory than 1.1M rows.
odds <- function(vars, label) {
  g <- d %>% group_by(across(all_of(vars))) %>%
    summarise(yes = sum(search_conducted), no = n() - sum(search_conducted), .groups = "drop")
  m <- glm(reformulate(vars, response = "cbind(yes, no)"), family = binomial, data = g)
  s <- summary(m)$coefficients
  k <- grep("^race", rownames(s))
  data.frame(model = label, race = sub("^race", "", rownames(s)[k]),
             odds_ratio = exp(s[k, 1]), low_95 = exp(s[k, 1] - 1.96 * s[k, 2]),
             high_95 = exp(s[k, 1] + 1.96 * s[k, 2]), row.names = NULL)
}
results <- bind_rows(
  odds("race", "race only"),
  odds(c("race", "subject_age", "subject_sex"), "+ age and sex"),
  odds(c("race", "subject_age", "subject_sex", "county_name", "year", "reason"),
       "+ county, year and stop reason"))
print(results); write.csv(results, "outputs/search_odds_ratios.csv", row.names = FALSE)

# 3. County breakdown
county <- d %>% group_by(county_name, race) %>%
  summarise(stops = n(), search_rate = mean(search_conducted), .groups = "drop")
write.csv(county, "outputs/search_rate_by_county.csv", row.names = FALSE)

# 4. Charts
pct <- function(x) paste0(round(100 * x, 1), "%")
bar <- function(col, title, file) {
  p <- ggplot(rates, aes(race, .data[[col]])) + geom_col(fill = "#2f6fa3") +
    geom_text(aes(label = pct(.data[[col]])), vjust = -0.4) +
    scale_y_continuous(labels = pct, expand = expansion(mult = c(0, 0.12))) +
    labs(title = title, x = NULL, y = NULL) + theme_minimal(base_size = 13)
  ggsave(file, p, width = 6, height = 4, dpi = 150)
}
bar("search_rate", "Share of stops that led to a search", "outputs/search_rate.png")
bar("hit_rate", "Share of searches that found contraband", "outputs/hit_rate.png")

p <- ggplot(county, aes(search_rate, county_name, colour = race)) + geom_point(size = 3) +
  scale_x_continuous(labels = pct) +
  labs(title = "Search rate by county", x = NULL, y = NULL, colour = NULL) + theme_minimal(base_size = 13)
ggsave("outputs/search_rate_by_county.png", p, width = 7, height = 4.5, dpi = 150)