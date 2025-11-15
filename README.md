# ENV221 Air Quality Project

Analysis of the `airquality` dataset from base R (New York air quality, May–September 1973) for the ENV221 coursework.

## Dataset

- Source: `airquality` dataset in the base **datasets** package (Chambers et al., 1983).
- Daily measurements from New York City (May–September 1973):
  - **Ozone** (ppb): mean ozone concentration (1300–1500, Roosevelt Island)
  - **Solar.R** (Langley): solar radiation (0800–1200, Central Park)
  - **Wind** (mph): wind speed (0700 & 1000, LaGuardia Airport)
  - **Temp** (°F): daily maximum temperature (LaGuardia Airport)
  - **Month**, **Day**

## Research questions

1. **Seasonality** – Does ground-level ozone differ between months (May–September)?
2. **Meteorology** – How are ozone levels associated with temperature, wind speed, and solar radiation?

## Methods (brief)

- Handled missing values in **Ozone** and **Solar.R** via **month-wise median imputation** to reduce bias from non-random missingness.
- Checked for IQR-based outliers; none were removed.
- Applied a log-transformation to stabilise variance:

  ```r
  log_Ozone <- log1p(Ozone)
