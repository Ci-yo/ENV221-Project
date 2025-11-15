# ENV221 Air Quality Project

Analysis of the `airquality` dataset from base R (New York air quality, May–September 1973) for the ENV221 coursework.

## Dataset

-   Source: `airquality` dataset in the base **datasets** package (Chambers et al., 1983).
-   Daily measurements from New York City (May–September 1973):
    -   **Ozone** (ppb): mean ozone concentration (1300–1500, Roosevelt Island)
    -   **Solar.R** (Langley): solar radiation (0800–1200, Central Park)
    -   **Wind** (mph): wind speed (0700 & 1000, LaGuardia Airport)
    -   **Temp** (°F): daily maximum temperature (LaGuardia Airport)
    -   **Month**, **Day**

## Research questions

1.  **Seasonality** – Does ground-level ozone differ between months (May–September)?
2.  **Meteorology** – How are ozone levels associated with temperature, wind speed, and solar radiation?

## Methods (brief)

-   Handled missing values in **Ozone** and **Solar.R** via **month-wise median imputation** to reduce bias from non-random missingness.

-   Checked for IQR-based outliers; none were removed.

-   Applied a log-transformation to stabilise variance:

    ``` r
    log_Ozone <- log1p(Ozone)
    ```

## Key figures

**Figure 1. Monthly ozone distribution**

![Monthly ozone distribution](figs/Q1_monthly_ozone_boxplot.png)

Boxplots of daily ozone (ppb) from May to September, with points for individual days and red diamonds for monthly means, showing a clear mid-summer peak.

------------------------------------------------------------------------

**Figure 2. Temperature–ozone relationship (by wind speed)**

![Temperature–ozone relationship](figs/Q2_temp_logOzone_wind.png)

Scatterplot of temperature vs. log1p(ozone), coloured by wind speed, with a fitted regression line. Hot, low-wind days are associated with higher ozone.

------------------------------------------------------------------------

**Figure 3. Solar radiation–ozone relationship**

![Solar radiation–ozone relationship](figs/Q3_solar_logOzone_teal.png)

Scatterplot of solar radiation vs. log1p(ozone) with a loess smoother, indicating a hump-shaped association with ozone peaking at intermediate radiation.

------------------------------------------------------------------------

## Poster

![ENV221 poster](figs/ENV221-2255737-Xiyao%20Chen.png) [Download poster](figs/ENV221-2255737-Xiyao%20Chen.pptx)
