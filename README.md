<div align="center">

![Ozone Weather Lab banner](figs/ozone-weather-lab.svg)

[![Repository checks](https://github.com/Ci-yo/ENV221-Project/actions/workflows/repository-check.yml/badge.svg)](https://github.com/Ci-yo/ENV221-Project/actions/workflows/repository-check.yml)
![R](https://img.shields.io/badge/analysis-R-276DC3?logo=r&logoColor=white)
![Observations](https://img.shields.io/badge/daily_observations-153-00A6A6)
![Study window](https://img.shields.io/badge/May–September-1973-F59E0B)

**A compact investigation of when New York City's summer weather becomes ozone-friendly.**

</div>

## Poster showcase

[![ENV221 ozone research poster](showcase/ENV221-Poster-preview.png)](showcase/ENV221-Poster.pdf)

The one-page poster condenses the full project into a visual route through the research questions, statistical workflow, weather effects and environmental interpretation. **[Open the full-size poster (PDF)](showcase/ENV221-Poster.pdf).**

## The weather recipe

Ground-level ozone does not arrive with a single ingredient. Heat, weak ventilation and sunlight work together, while the seasonal clock quietly changes the background conditions. This project turns the classic `airquality` dataset into a small environmental data story: **when is the atmosphere most primed for high ozone?**

| 🌡️ Heat | 💨 Wind | ☀️ Season |
|---|---|---|
| **+4.9%** approximate ozone change per +1°F | **−3.5%** approximate change per +1 mph | **July and August** show the strongest ozone distributions |
| Adjusted for wind and month | Adjusted for temperature and month | Overall monthly effect: *p* = 3.84 × 10⁻¹¹ |

> These are observational associations from a log-linear model, not causal effects.

## The seasonal heartbeat

![Monthly ozone distributions](figs/Q1_monthly_ozone_boxplot.png)

The mid-summer rise is clear, but the individual points matter: ozone remains highly variable even within the same month. That variation leads to the next clue—the daily weather.

## Follow the air mass

| Hotter days | Brighter days |
|---|---|
| ![Temperature, wind and ozone](figs/Q2_temp_logOzone_wind.png) | ![Solar radiation and ozone](figs/Q3_solar_logOzone_teal.png) |
| Ozone rises with temperature, while stronger wind is generally associated with lower concentrations. | The solar-radiation pattern bends rather than following a simple straight line. |

The adjusted weather model explains about **55%** of variation in `log1p(Ozone)`. Adding a temperature × wind interaction improves the model (*p* = 0.014), suggesting that the heat–ozone relationship depends partly on ventilation conditions.

## Analysis trail

```mermaid
flowchart LR
    A["153 summer days"] --> B["Audit missingness"]
    B --> C["Month-median imputation"]
    C --> D["log1p ozone"]
    D --> E["Seasonal ANOVA"]
    D --> F["Weather regression"]
    D --> G["Solar nonlinearity"]
    E --> H["Environmental story"]
    F --> H
    G --> H
```

Missing ozone values are especially concentrated in June, so the imputed analysis is best read as an exploratory case study. IQR flags are retained as information—extreme observations are **not silently removed**.

## Run the project

```r
install.packages("ggplot2")
source("R/Analysis_airquality.R")
```

From a terminal:

```bash
Rscript R/Analysis_airquality.R
Rscript scripts/validate_repository.R
```

The analysis regenerates the cleaned dataset, model summaries and figures. If `ggplot2` is unavailable, the data and statistical results are still produced and the plotting step is skipped with a warning.

## Repository map

```text
├── R/              reproducible analysis pipeline
├── data/           source data, cleaned data and data dictionary
├── results/        model metrics and key findings
├── figs/           project visuals
├── showcase/       full research poster and GitHub preview
└── scripts/        lightweight repository validation
```

## Data provenance

The project uses the `airquality` dataset included with R's `datasets` package: daily New York air-quality measurements from May to September 1973. See `?airquality` in R for the original documentation.

---

<div align="center">

**ENV221 · environmental statistics told as a weather story**

</div>
