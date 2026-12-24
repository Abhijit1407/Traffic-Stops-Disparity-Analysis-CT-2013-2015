# Traffic Stops Analysis: Connecticut State Patrol (2013 to 2015)

Are drivers of some races searched more often after a traffic stop? This project analyzes Connecticut traffic stop records with R and Tableau to measure differences in searches and search results.

## Project Overview

- **Objective:** measure whether the chance of being searched, and of a search finding contraband, differs by driver race.
- **Scope:** data cleaning, search and contraband rates, logistic regression, county breakdown and visualizations.
- **Tools:** R (dplyr, ggplot2), Tableau Public, Docker.

## Dataset

- **Source:** [Stanford Open Policing Project](https://openpolicing.stanford.edu/data/), Connecticut statewide file
- **File:** `data/yg821jf8611_ct_statewide_2020_04_01.rds`
- **Period:** October 2013 to October 2015
- **Records:** 1,175,339 stops, of which 1,143,387 are analyzed
- **Key fields:** date, county, driver age, sex and race, reason for stop, search conducted, contraband found

## Data Cleaning

- Kept White, Black and Hispanic drivers, the three largest groups.
- Removed stops missing search status, age, sex or county, and drivers recorded as under 16.
- Treated a missing reason for stop as its own category.

## Findings

| Driver | Stops | Share searched | Searches finding contraband |
| --- | --- | --- | --- |
| White | 840,540 | 2.8% | 28.3% |
| Black | 161,662 | 7.3% | 19.9% |
| Hispanic | 141,185 | 6.9% | 19.0% |

Black and Hispanic drivers were searched more than twice as often as White drivers, yet those searches found contraband less often.

![Search rate](outputs/search_rate.png)
![Hit rate](outputs/hit_rate.png)

## Statistical Modeling

Logistic regression, odds of being searched compared with White drivers:

| Controls | Black | Hispanic |
| --- | --- | --- |
| None | 2.76 | 2.62 |
| Age and sex | 2.53 | 2.26 |
| Age, sex, county, year and stop reason | 2.22 | 1.94 |

The gap narrows with controls but stays at about double. Black drivers were searched more often than White drivers in all eight counties (2.0 to 3.2 times).

![Search rate by county](outputs/search_rate_by_county.png)

## Interactive Dashboard

**[View the dashboard on Tableau Public](https://public.tableau.com/app/profile/abhijit.more7436/viz/ConnecticutTrafficStopSearchDisparities/Final)**: search and contraband rates by race, county and hour, with filters for year, county and sex. The five worksheets in `visuals/tableau_visualizations.twb` are the original coursework.

## Limitations

A disparity is not proof of bias. The data does not record driver behavior or what an officer saw, and it has no measure of who was on the road. Searches required by procedure, such as after an arrest, are not separated from discretionary ones.

## Run It

With Docker running, from the repository root:

```bash
docker run --rm -v "$PWD:/work" -w /work ubuntu:24.04 bash -c \
  "apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq r-base-core r-cran-dplyr r-cran-ggplot2 >/dev/null && Rscript scripts/disparity_analysis.R"
```

## Project Structure

```
Traffic-Stops-Disparity-Analysis-CT-2013-2015/
│
├── README.md                                    # Project documentation
├── .gitignore
│
├── data/
│   └── yg821jf8611_ct_statewide_2020_04_01.rds  # Raw traffic stop records
│
├── scripts/
│   ├── export_tableau.R                         # Counts for the dashboard
│   └── disparity_analysis.R                     # Rates, logistic regression, county breakdown, charts
│
├── outputs/
│   ├── tableau_stops.csv                        # Dashboard data
│   ├── rates_by_race.csv                        # Search and contraband rates
│   ├── search_odds_ratios.csv                   # Logistic regression results
│   ├── search_rate_by_county.csv                # County-level search rates
│   ├── search_rate.png
│   ├── hit_rate.png
│   └── search_rate_by_county.png
│
├── visuals/                                     # Original coursework
│   ├── scatter_age_vs_outcome.png
│   ├── jitter_search_by_race.png
│   ├── correlation_heatmap.png
│   ├── regression_summary.png
│   └── tableau_visualizations.twb               # Five Tableau worksheets
│
└── report/
    └── Traffic_Stops_Analysis_Report.pdf        # Original coursework report
```

## Project History

This began as coursework. In December 2026 I replaced the analysis: the earlier script's chi-squared test used hand-entered counts that did not match this data, and it contained no logistic regression. The report and the charts in `visuals/` are kept as original coursework, and their conclusions should not be read as current results.