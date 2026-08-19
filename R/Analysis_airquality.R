#!/usr/bin/env Rscript

# ENV221 Ozone Weather Lab
# Rebuilds the cleaned data, model summaries and project figures.

project_root <- normalizePath(getwd(), mustWork = TRUE)

data_dir <- file.path(project_root, "data")
figure_dir <- file.path(project_root, "figs")
results_dir <- file.path(project_root, "results")
dir.create(data_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(figure_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(results_dir, showWarnings = FALSE, recursive = TRUE)

# 1. Load and audit -----------------------------------------------------
raw_path <- file.path(data_dir, "airquality.csv")
if (!file.exists(raw_path)) {
  write.csv(datasets::airquality, raw_path, row.names = FALSE)
}

air <- read.csv(raw_path, check.names = FALSE)
stopifnot(nrow(air) == 153)

missingness <- data.frame(
  variable = names(air),
  missing_n = colSums(is.na(air)),
  missing_percent = round(100 * colMeans(is.na(air)), 1),
  row.names = NULL
)
write.csv(missingness, file.path(results_dir, "missingness.csv"), row.names = FALSE)

# 2. Month-aware preprocessing ----------------------------------------
impute_month_median <- function(values, month) {
  ave(values, month, FUN = function(x) {
    replace(x, is.na(x), median(x, na.rm = TRUE))
  })
}

air_final <- air
for (variable in c("Ozone", "Solar.R")) {
  air_final[[variable]] <- impute_month_median(air_final[[variable]], air_final$Month)
}

numeric_variables <- c("Ozone", "Solar.R", "Wind", "Temp")
for (variable in numeric_variables) {
  quartiles <- quantile(
    air_final[[variable]],
    probs = c(0.25, 0.75),
    na.rm = TRUE,
    names = FALSE
  )
  spread <- quartiles[2] - quartiles[1]
  lower <- quartiles[1] - 1.5 * spread
  upper <- quartiles[2] + 1.5 * spread
  air_final[[paste0(variable, "_outlier")]] <-
    air_final[[variable]] < lower | air_final[[variable]] > upper
}

air_final$log_Ozone <- log1p(air_final$Ozone)
air_final$Month <- factor(
  air_final$Month,
  levels = 5:9,
  labels = c("May", "Jun", "Jul", "Aug", "Sep")
)

write.csv(air_final, file.path(data_dir, "air_final.csv"), row.names = FALSE)

outlier_columns <- paste0(numeric_variables, "_outlier")
outlier_counts <- data.frame(
  variable = numeric_variables,
  flagged_n = vapply(air_final[outlier_columns], sum, integer(1)),
  flagged_percent = round(
    100 * vapply(air_final[outlier_columns], mean, numeric(1)),
    1
  )
)
write.csv(outlier_counts, file.path(results_dir, "outlier_counts.csv"), row.names = FALSE)

# 3. Statistical models ------------------------------------------------
month_anova <- aov(log_Ozone ~ Month, data = air_final)
weather_model <- lm(log_Ozone ~ Temp + Wind + Month, data = air_final)
interaction_model <- lm(log_Ozone ~ Temp * Wind + Month, data = air_final)
solar_model <- lm(
  log_Ozone ~ poly(Solar.R, 2, raw = TRUE) + Temp + Wind + Month,
  data = air_final
)

coefficient_table <- function(model, model_name) {
  estimates <- coef(summary(model))
  data.frame(
    model = model_name,
    term = rownames(estimates),
    estimate = estimates[, "Estimate"],
    std_error = estimates[, "Std. Error"],
    statistic = estimates[, 3],
    p_value = estimates[, 4],
    row.names = NULL,
    check.names = FALSE
  )
}

model_coefficients <- rbind(
  coefficient_table(weather_model, "weather_model"),
  coefficient_table(interaction_model, "temperature_wind_interaction"),
  coefficient_table(solar_model, "solar_quadratic_model")
)
write.csv(
  model_coefficients,
  file.path(results_dir, "model_coefficients.csv"),
  row.names = FALSE
)

anova_table <- summary(month_anova)[[1]]
interaction_test <- anova(weather_model, interaction_model)
solar_coefficients <- coef(summary(solar_model))

key_findings <- data.frame(
  metric = c(
    "temperature_change_percent_per_fahrenheit",
    "wind_change_percent_per_mph",
    "weather_model_adjusted_r_squared",
    "month_anova_p_value",
    "temperature_wind_interaction_p_value",
    "solar_quadratic_term_p_value"
  ),
  value = c(
    100 * (exp(coef(weather_model)["Temp"]) - 1),
    100 * (exp(coef(weather_model)["Wind"]) - 1),
    summary(weather_model)$adj.r.squared,
    anova_table["Month", "Pr(>F)"],
    interaction_test[2, "Pr(>F)"],
    solar_coefficients["poly(Solar.R, 2, raw = TRUE)2", "Pr(>|t|)"]
  )
)
write.csv(key_findings, file.path(results_dir, "key_findings.csv"), row.names = FALSE)

# 4. Figures -----------------------------------------------------------
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  warning("ggplot2 is not installed; data and model outputs were rebuilt, but figures were left unchanged.")
  quit(status = 0)
}

ggplot2::theme_set(ggplot2::theme_minimal(base_size = 13))

monthly_plot <- ggplot2::ggplot(air_final, ggplot2::aes(Month, Ozone)) +
  ggplot2::geom_boxplot(fill = "#9ED8DB", colour = "#164E63", outlier.shape = NA) +
  ggplot2::geom_jitter(width = 0.15, alpha = 0.45, size = 1.5, colour = "#164E63") +
  ggplot2::stat_summary(
    fun = mean,
    geom = "point",
    shape = 18,
    size = 3,
    colour = "#F97316"
  ) +
  ggplot2::labs(
    title = "The seasonal heartbeat of ozone",
    subtitle = "Daily observations with monthly means highlighted",
    x = NULL,
    y = "Ozone concentration (ppb)"
  )

temperature_plot <- ggplot2::ggplot(
  air_final,
  ggplot2::aes(Temp, log_Ozone, colour = Wind)
) +
  ggplot2::geom_point(alpha = 0.78, size = 2.2) +
  ggplot2::geom_smooth(method = "lm", se = TRUE, colour = "#F97316") +
  ggplot2::scale_colour_gradient(low = "#FDE68A", high = "#0369A1", name = "Wind\n(mph)") +
  ggplot2::labs(
    title = "Hot days, slow air, higher ozone",
    x = "Temperature (°F)",
    y = "log1p(Ozone)"
  )

solar_plot <- ggplot2::ggplot(
  air_final,
  ggplot2::aes(Solar.R, log_Ozone)
) +
  ggplot2::geom_point(colour = "#14B8A6", alpha = 0.75, size = 2.2) +
  ggplot2::geom_smooth(
    method = "loess",
    se = TRUE,
    colour = "#164E63",
    fill = "#99F6E4",
    linewidth = 1.1
  ) +
  ggplot2::labs(
    title = "Sunlight does not tell a straight-line story",
    x = "Solar radiation (Langley)",
    y = "log1p(Ozone)"
  )

ggplot2::ggsave(
  file.path(figure_dir, "Q1_monthly_ozone_boxplot.png"),
  monthly_plot,
  width = 8,
  height = 5,
  dpi = 180
)
ggplot2::ggsave(
  file.path(figure_dir, "Q2_temp_logOzone_wind.png"),
  temperature_plot,
  width = 8,
  height = 5,
  dpi = 180
)
ggplot2::ggsave(
  file.path(figure_dir, "Q3_solar_logOzone_teal.png"),
  solar_plot,
  width = 8,
  height = 5,
  dpi = 180
)

message("ENV221 analysis complete: data, results and figures are up to date.")
