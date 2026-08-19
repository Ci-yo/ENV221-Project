#!/usr/bin/env Rscript

project_root <- normalizePath(getwd(), mustWork = TRUE)

required_files <- c(
  "README.md",
  "R/Analysis_airquality.R",
  "data/airquality.csv",
  "data/air_final.csv",
  "data/data_dictionary.csv",
  "results/key_findings.csv",
  "results/model_coefficients.csv",
  "figs/ozone-weather-lab.svg",
  "figs/Q1_monthly_ozone_boxplot.png",
  "figs/Q2_temp_logOzone_wind.png",
  "figs/Q3_solar_logOzone_teal.png",
  "showcase/ENV221-Poster.pdf",
  "showcase/ENV221-Poster-preview.png"
)

missing_files <- required_files[!file.exists(file.path(project_root, required_files))]
if (length(missing_files) > 0) {
  stop("Missing required files: ", paste(missing_files, collapse = ", "))
}

raw_data <- read.csv(file.path(project_root, "data", "airquality.csv"))
final_data <- read.csv(file.path(project_root, "data", "air_final.csv"))
stopifnot(nrow(raw_data) == 153, nrow(final_data) == 153)
stopifnot(!anyNA(final_data[c("Ozone", "Solar.R", "Wind", "Temp", "Month", "Day", "log_Ozone")]))

outlier_columns <- grep("_outlier$", names(final_data), value = TRUE)
stopifnot(length(outlier_columns) == 4)
stopifnot(!anyNA(final_data[outlier_columns]))

key_findings <- read.csv(file.path(project_root, "results", "key_findings.csv"))
stopifnot(nrow(key_findings) == 6, all(is.finite(key_findings$value)))

tracked_scope <- list.files(".", recursive = TRUE, all.files = TRUE)
private_patterns <- "2255737|Xiyao Chen|\\.(docx|pptx|pdf|m4a|RData|Rhistory)$"
private_matches <- grep(private_patterns, tracked_scope, ignore.case = TRUE, value = TRUE)
private_matches <- setdiff(private_matches, "showcase/ENV221-Poster.pdf")
private_matches <- private_matches[!grepl("^\\.git/", private_matches)]
private_matches <- private_matches[!grepl("(^|/)(\\.RData|\\.Rhistory)$|^\\.Rproj.user/", private_matches)]
if (length(private_matches) > 0) {
  stop("Local-only or identifying files found: ", paste(private_matches, collapse = ", "))
}

message("Repository checks passed: data, models, figures and privacy guard are valid.")
