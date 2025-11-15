# Set project root and folders ------------------------------------------
project_root <- getwd()

data_path <- file.path(project_root, "data")
fig_path  <- file.path(project_root, "figs")
dir.create(fig_path,  showWarnings = FALSE)
dir.create(data_path, showWarnings = FALSE)

# data selection
# load built-in airquality data
data("airquality")
write.csv(airquality,
          file = file.path(data_path, "airquality.csv"),
          row.names = FALSE)

air <- airquality
str(air)
summary(air)

# check for missing values
na_count <- colSums(is.na(air))
na_pct <- round(colMeans(is.na(air))*100, 1)
na_table <- data.frame(variable = names(na_count), na_count, na_pct)
na_table

# remove rows with missing values (complete-case, for comparison)
air_clean <- na.omit(air)
str(air_clean)
nrow(air); nrow(air_clean)

# missing rate by month
with(air, tapply(is.na(Ozone),  Month, mean)) * 100   
with(air, tapply(is.na(Solar.R), Month, mean)) * 100 

# month-median imputation for Ozone and Solar.R
air_imp <- air
for (v in c("Ozone", "Solar.R")) {
  air_imp[[v]] <- with(
    air_imp,
    ave(air_imp[[v]], Month,
        FUN = function(x) replace(x, is.na(x), median(x, na.rm = TRUE)))
  )
}
colSums(is.na(air_imp))

# compare means and SDs before/after imputation
num_vars <- c("Solar.R", "Ozone", "Wind", "Temp")
rbind(
  original = sapply(air[num_vars], mean, na.rm=TRUE),
  imputed  = sapply(air_imp[num_vars], mean)
)
rbind(
  original = sapply(air[num_vars], sd, na.rm=TRUE),
  imputed  = sapply(air_imp[num_vars], sd)
)

# IQR-based outlier check
iqr_bounds <- lapply(air_imp[num_vars], function(x) {
  Q1 <- quantile(x, 0.25, na.rm = TRUE)
  Q3 <- quantile(x, 0.75, na.rm = TRUE)
  IQR <- Q3 - Q1
  c(lower = Q1 - 1.5*IQR, upper = Q3 + 1.5*IQR)
})
for (v in num_vars) {
  bounds <- iqr_bounds[[v]]
  air_imp[[paste0(v,"_outlier")]] <- (air_imp[[v]] < bounds["lower"]) | (air_imp[[v]] > bounds["upper"])
}
sapply(air_imp[, paste0(num_vars,"_outlier")], table)
out_names <- paste0(num_vars, "_outlier")
out_cnt   <- sapply(air_imp[out_names], function(z) sum(z, na.rm=TRUE))
out_tab   <- data.frame(
  variable = num_vars,
  n_outliers = as.integer(out_cnt),
  pct = round(100 * out_cnt / nrow(air_imp), 1)
)
out_tab

# transformation and factor coding
air_final <- air_imp
air_final$log_Ozone <- log(air_final$Ozone + 1)
air_final$Month <- factor(air_final$Month, levels = 5:9, labels = c("May","Jun","Jul","Aug","Sep"))
str(air_final)
summary(air_final)
# Descriptive statistics for numeric variables
num_vars <- c("Ozone","log_Ozone","Solar.R","Wind","Temp") 

# statistics function
library(e1071)
stat_one <- function(x){
  c(
    n = length(x),
    mean = mean(x),
    median = median(x),
    sd = sd(x),
    var = var(x),
    IQR = IQR(x),
    Q1 = quantile(x, 0.25),
    Q3 = quantile(x, 0.75),
    min = min(x),
    max = max(x),
    range = diff(range(x)),
    skew = e1071::skewness(x),
    kurt = e1071::kurtosis(x)
  )
}

# table
all_stats <- t(sapply(air_final[, num_vars], stat_one))
all_stats <- round(all_stats, 3)
all_stats

# summary by month
month_mean <- aggregate(air_final[, num_vars], list(Month = air_final$Month), mean)
month_sd <- aggregate(air_final[, num_vars], list(Month = air_final$Month), sd)
month_median <- aggregate(air_final[, num_vars], list(Month = air_final$Month), median)
month_iqr <- aggregate(air_final[, num_vars], list(Month = air_final$Month), IQR)

# Histograms & QQ plot
par(mfrow = c(2,2))
hist(air_final$Ozone, main="Histogram of Ozone", xlab="Ozone")
hist(air_final$log_Ozone, main="Histogram of log(Ozone+1)", xlab="log(Ozone+1)")
hist(air_final$Solar.R, main="Histogram of Solar.R", xlab="Solar.R")
hist(air_final$Wind, main="Histogram of Wind", xlab="Wind")
hist(air_final$Temp, main="Histogram of Temp", xlab="Temp")
par(mfrow=c(1,1))
qqnorm(air_final$log_Ozone); qqline(air_final$log_Ozone)    

# Q1: Does Ozone show significant seasonal differences in different months?
library(ggplot2)
plot1 <- ggplot(air_final, aes(x = Month, y = Ozone)) +
  geom_boxplot(fill = "lightblue", outlier.shape = NA) +
  geom_jitter(width = 0.15, alpha = 0.5, size = 1.6) +
  stat_summary(fun = mean, geom = "point", shape = 18, size = 2.5, color = "red") +
  labs(title = "Monthly distribution of Ozone", x = "Month", y = "Ozone concentration (ppb)") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title = element_text(hjust = 0.5, face = "bold"),
        axis.title = element_text(face = "bold"))
print(plot1)

# Q2: Temperature–ozone relationship & effect of wind speed
plot2 <- ggplot(air_final, aes(x = Temp, y = log_Ozone, color = Wind)) +
  geom_point(alpha = 0.75, size = 2) +
  geom_smooth(method = "lm", se = TRUE, color = "pink") +
  scale_color_gradient(name = "Wind\n(mph)") +
  labs(title = "Temperature–ozone relationship", x = "Temperature(°F)", y = "log1p(Ozone)") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_blank(),
        plot.title = element_text(hjust = 0.5, face = "bold"),
        axis.title = element_text(face = "bold"))
plot2

# facet by month (not poster)
plot2_facet <- plot2 + facet_wrap(~ Month, nrow = 1) +  
  labs(title = "log1p(Ozone) vs Temperature by Month (colored by Wind)")
plot2_facet

# Solar radiation–ozone relationship (non-linear)
library(ggplot2)
plot3_teal <- ggplot(air_final, aes(x = Solar.R, y = log_Ozone)) +
  geom_point(color = "#4FB3BF", alpha = 0.80, size = 2.4) +          
  geom_smooth(method = "loess",
              se = TRUE,
              color = "#0B5563",                                     
              fill  = "#0B5563", alpha = 0.12, size = 1.3) +         
  labs(title = "Solar radiation–ozone relationship",
       x = "Solar radiation (Langley)", y = "log1p(Ozone)") +
  theme_minimal(base_size = 16) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major = element_line(linewidth = 0.25),
        plot.title = element_text(size = 18, face = "bold", hjust = 0.5),
        axis.title = element_text(face = "bold"))
plot3_teal

str(air_final)

# One-way ANOVA: effect of Month on log-transformed ozone
aov_month <- aov(log_Ozone ~ Month, data = air_final)
summary(aov_month)
TukeyHSD(aov_month)

# Multiple linear regression: effect of temperature and wind (adjusted for Month)
m1 <- lm(log_Ozone ~ Temp + Wind +Month, data = air_final)
summary(m1)

# Convert log-scale coefficients to approximate percentage change
change_temp <- coef(m1)["Temp"]
change_wind <- coef(m1)["Wind"]
temp_pct <- (exp(change_temp) - 1) * 100
wind_pct <- (exp(change_wind) - 1) * 100
temp_pct
wind_pct

# Does wind modify the temperature effect? Add Temp × Wind interaction
m2 <- lm(log_Ozone ~ Temp * Wind + Month, data = air_final)
anova(m1, m2, test = "F")
summary(m2)
#Nonlinearity of Solar R: Linear vs. quadratic term comparison
month_line <- lm(log_Ozone ~ Solar.R + Month, data = air_final)
month_quad <- lm(log_Ozone ~ poly(Solar.R, 2, raw = TRUE) + Temp + Wind + Month, data = air_final)
anova(month_line, month_quad, test = "F")
summary(month_quad)

library(ggplot2)
library(Hmisc)
p1 <- ggplot(air_final, aes(Month, Ozone)) +
  geom_boxplot(fill = "skyblue", alpha = .5, outlier.shape = NA) +
  geom_jitter(width = .15, alpha = .5, size = 1.6) +
  stat_summary(fun = mean, geom = "point", shape = 18, size = 2.5, color = "red") + 
  stat_summary(fun.data = mean_cl_boot, color = "red") +                          
  labs(title = "Monthly Distribution of Ozone", x = "Month", y = "Ozone") +
  theme_minimal(base_size = 13)
p1

#Split by wind level
air_final$WindGroup <- cut(air_final$Wind, breaks = c(-Inf, 10, Inf), labels = c("Low (≤10 mph)", "High (>10 mph)"))
p2g <- ggplot(air_final, aes(Temp, log_Ozone, color = WindGroup)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(title = "log1p(Ozone) vs Temperature by Wind Group",
       x = "Temperature (°F)", y = "log1p(Ozone)", color = "Wind group") +
  theme_minimal(base_size = 13)
p2g

#Remove the log scale for better interpretability
newdat <- data.frame(Temp = 85, Wind = 8, Month = factor("Jul", levels=levels(air_final$Month)))
pred_log <- predict(m1, newdat, interval = "prediction")    
pred_raw <- exp(pred_log) - 1                               
pred_raw
