<div align="center">

![Ozone Weather Lab banner](figs/ozone-weather-lab.svg)

[![Repository checks](https://github.com/Ci-yo/ENV221_Ozone_Weather/actions/workflows/repository-check.yml/badge.svg)](https://github.com/Ci-yo/ENV221_Ozone_Weather/actions/workflows/repository-check.yml)
![R](https://img.shields.io/badge/analysis-R-276DC3?logo=r&logoColor=white)
![Observations](https://img.shields.io/badge/daily_observations-153-00A6A6)
![Study window](https://img.shields.io/badge/May–September-1973-F59E0B)

**A compact investigation of when New York City's summer weather becomes ozone-friendly.**

</div>

## Step-by-step guide

### 1. Prepare your computer and get the files

Use [R](https://cran.r-project.org/) (R 4.4 or later recommended).
RStudio is optional. Check `Rscript --version` in your terminal. Install [Git](https://git-scm.com/downloads) to use the commands below.
Run them in a **terminal** (PowerShell on Windows; Terminal on macOS/Linux):

```bash
git clone https://github.com/Ci-yo/ENV221_Ozone_Weather.git
cd ENV221_Ozone_Weather
```

Alternatively, use **Code → Download ZIP**, extract it, and open a terminal in
the extracted folder. All commands below start in the folder containing
`README.md`. A second run replaces the generated outputs named below.

### 2. Install the plotting dependency

In the **R console**, run once:

```r
install.packages("ggplot2", repos = "https://cloud.r-project.org")
```

The source [`data/airquality.csv`](data/airquality.csv) is included. It contains
153 daily records with `Ozone`, `Solar.R`, `Wind`, `Temp`, `Month` and `Day`.
No API key or external dataset download is required.

### 3. Run the analysis from the repository root

In your **terminal**:

```bash
Rscript R/Analysis_airquality.R
```

Alternatively, open `ENV221 Project.Rproj` in RStudio and run
`source("R/Analysis_airquality.R")` in the R console.
The script audits missingness, imputes within-month medians, fits the models,
and regenerates the three PNG figures.

### 4. Read the outputs and check completion

| Output | What to inspect |
|---|---|
| [`data/air_final.csv`](data/air_final.csv) | Imputed values, outlier flags and transformed ozone. |
| [`results/missingness.csv`](results/missingness.csv) | Missing counts before imputation. |
| [`results/model_coefficients.csv`](results/model_coefficients.csv) | Weather, interaction and solar model coefficients. |
| [`results/key_findings.csv`](results/key_findings.csv) | Adjusted R² and the reported comparisons. |
| [`figs/`](figs/) | `Q1_monthly_ozone_boxplot.png`, `Q2_temp_logOzone_wind.png`, `Q3_solar_logOzone_teal.png`. |

```bash
Rscript scripts/validate_repository.R
```

A complete plotting run reports `ENV221 analysis complete`. The coefficients
describe associations after imputation; they do not estimate causal effects.

### 5. Troubleshooting

| Symptom | Action |
|---|---|
| `Rscript` is not recognised | Add the R installation's `bin` folder to PATH, then open a new terminal. |
| An input file cannot be found | Return to the repository root; keep the checked-in folder structure. |
| Tables update but figures do not | Install `ggplot2` in the same R library used by `Rscript`, then rerun. The script otherwise skips plotting with a warning. |
| Individual jittered points move between runs | Their horizontal jitter is visual; compare model tables for numerical reproducibility. |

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
