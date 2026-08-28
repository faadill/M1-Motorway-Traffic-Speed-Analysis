## =============================================================
## M1 Motorway Traffic Speed Analysis
## Author: Mohammed Fadil
## Description: Descriptive & inferential analysis of speed patterns
##              along the M1 motorway (Northbound vs Southbound),
##              stratified by junction, day type and time of day.
## Data source: Traffic England (https://www.trafficengland.com/traffic-report)
## =============================================================

library(dplyr)
library(ggplot2)

## -------------------------------------------------------------
## 1. Load & inspect data
## -------------------------------------------------------------
m1_data <- read.csv("data/m1_motorway_data.csv", stringsAsFactors = FALSE)

head(m1_data)
str(m1_data)
dim(m1_data)

## -------------------------------------------------------------
## 2. Preprocessing
## -------------------------------------------------------------
m1_data$Date <- as.Date(m1_data$Date)

m1_data$Day_Type <- factor(m1_data$Day_Type, levels = c("Weekday", "Weekend"))

m1_data$Time_Category <- factor(m1_data$Time_Category,
                                 levels = c("Morning", "Afternoon", "Evening"))

m1_data$Junction <- factor(m1_data$Junction,
                            levels = c("J6A", "J11A", "J16", "J21A", "J25",
                                       "J30", "J35A", "J41", "J48"))

# Flag any observation with roadworks/incident notes
m1_data$Has_Incident <- ifelse(is.na(m1_data$Notes) | m1_data$Notes == "None",
                                "Normal", "Incident/Roadworks")
m1_data$Has_Incident <- factor(m1_data$Has_Incident,
                                levels = c("Normal", "Incident/Roadworks"))

summary(m1_data)

## -------------------------------------------------------------
## 3. Descriptive statistics
## -------------------------------------------------------------

# Overall summary
overall_summary <- summarise(m1_data,
  Mean_NB  = round(mean(NB_Speed_mph, na.rm = TRUE), 1),
  Mean_SB  = round(mean(SB_Speed_mph, na.rm = TRUE), 1),
  Mean_Avg = round(mean(Avg_speed, na.rm = TRUE), 1),
  SD_Avg   = round(sd(Avg_speed, na.rm = TRUE), 1),
  Min_Avg  = min(Avg_speed, na.rm = TRUE),
  Max_Avg  = max(Avg_speed, na.rm = TRUE)
)
print(overall_summary)

# By junction
junction_summary <- summarise(
  group_by(m1_data, Junction, Region),
  Mean_Speed = round(mean(Avg_speed, na.rm = TRUE), 1),
  Min_Speed  = min(Avg_speed, na.rm = TRUE),
  Max_Speed  = max(Avg_speed, na.rm = TRUE)
)
print(junction_summary)

# By day type
print(summarise(group_by(m1_data, Day_Type),
                 Mean_Avg_Speed = round(mean(Avg_speed, na.rm = TRUE), 1)))

# By time of day
print(summarise(group_by(m1_data, Time_Category),
                 Mean_Avg_Speed = round(mean(Avg_speed, na.rm = TRUE), 1)))

# By incident status
print(summarise(group_by(m1_data, Has_Incident),
                 Count = n(),
                 Mean_Avg_Speed = round(mean(Avg_speed, na.rm = TRUE), 1)))

## -------------------------------------------------------------
## 4. Visualisations
## -------------------------------------------------------------

# Fig 1: Average speed per junction
ggplot(junction_summary, aes(x = Junction, y = Mean_Speed, fill = Mean_Speed)) +
  geom_bar(stat = "identity", width = 0.7) +
  geom_text(aes(label = Mean_Speed), size = 4, vjust = -0.3) +
  scale_fill_gradient(low = "red", high = "green") +
  labs(title = "Average Speed at Each M1 Junction",
       x = "Junction", y = "Average Speed (mph)", fill = "Speed (mph)") +
  theme_minimal(base_size = 13)

# Fig 2: Speed distribution per junction
ggplot(m1_data, aes(x = Junction, y = Avg_speed)) +
  geom_boxplot() +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 3,
               fill = "white", colour = "black") +
  labs(title = "Speed Distribution at Each Junction",
       x = "Junction", y = "Average Speed (mph)") +
  theme_minimal(base_size = 13)

# Fig 3: Heatmap of speed by junction & time of day
heatmap_data <- summarise(group_by(m1_data, Junction, Time_Category),
                           Mean_Speed = round(mean(Avg_speed, na.rm = TRUE), 1))

ggplot(heatmap_data, aes(x = Time_Category, y = Junction, fill = Mean_Speed)) +
  geom_tile(colour = "white", linewidth = 0.5) +
  geom_text(aes(label = Mean_Speed), size = 4.5, fontface = "bold") +
  scale_fill_gradient2(low = "red", mid = "yellow", high = "green", midpoint = 62) +
  labs(title = "Heatmap: Average Speed by Junction and Time",
       x = "Time of Day", y = "Junction") +
  theme_minimal(base_size = 13)

# Fig 4: Speed impact of incidents/roadworks
incident_summary <- summarise(group_by(m1_data, Junction, Has_Incident),
                               Mean_Speed = round(mean(Avg_speed, na.rm = TRUE), 1))

ggplot(incident_summary, aes(x = Junction, y = Mean_Speed, fill = Has_Incident)) +
  geom_bar(stat = "identity", position = "dodge", width = 0.7) +
  geom_text(aes(label = Mean_Speed), vjust = -0.3) +
  scale_fill_manual(values = c("Normal" = "lightgreen", "Incident/Roadworks" = "red")) +
  labs(title = "Speed Impact During Incidents",
       x = "Junction", y = "Average Speed (mph)") +
  theme_minimal(base_size = 13)

# Fig 5: Speed by time of day & day type
time_day_summary <- summarise(group_by(m1_data, Day_Type, Time_Category),
                               Mean_Speed = round(mean(Avg_speed, na.rm = TRUE), 1),
                               .groups = "drop")

ggplot(time_day_summary, aes(x = Time_Category, y = Mean_Speed, fill = Day_Type)) +
  geom_bar(stat = "identity", position = "dodge", width = 0.6) +
  geom_text(aes(label = Mean_Speed), position = position_dodge(width = 0.6),
             vjust = -0.5, size = 4) +
  scale_fill_manual(values = c("Weekday" = "red", "Weekend" = "blue")) +
  labs(title = "Average Speed by Time of Day and Day Type",
       x = "Time of Day", y = "Average Speed (mph)", fill = "Day Type") +
  theme_minimal(base_size = 13)

# Fig 6: Northbound vs Southbound speed scatter
ggplot(m1_data, aes(x = NB_Speed_mph, y = SB_Speed_mph, colour = Time_Category)) +
  geom_point(size = 3, alpha = 0.7) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey") +
  scale_colour_manual(values = c("Morning" = "gold", "Afternoon" = "green",
                                  "Evening" = "purple")) +
  labs(title = "Northbound vs Southbound Speeds",
       x = "Northbound Speed (mph)", y = "Southbound Speed (mph)") +
  theme_minimal(base_size = 13)

# Fig 7: Faceted comparison across all junctions
junction_time_summary <- summarise(
  group_by(m1_data, Junction, Day_Type, Time_Category),
  Mean_Speed = mean(Avg_speed, na.rm = TRUE)
)

ggplot(junction_time_summary, aes(x = Time_Category, y = Mean_Speed, fill = Day_Type)) +
  geom_bar(stat = "identity", position = "dodge", width = 0.7) +
  facet_wrap(~Junction, ncol = 3) +
  labs(title = "Speed by Time of Day and Day Type — Per Junction",
       x = "Time of Day", y = "Average Speed (mph)", fill = "Day Type") +
  theme_minimal(base_size = 11)

## -------------------------------------------------------------
## 5. Inferential statistics
## -------------------------------------------------------------
## Bonferroni-adjusted significance threshold for 5 tests: 0.05 / 5 = 0.01

# Weekday vs Weekend speeds
weekday_speeds <- m1_data$Avg_speed[m1_data$Day_Type == "Weekday"]
weekend_speeds <- m1_data$Avg_speed[m1_data$Day_Type == "Weekend"]
print(t.test(weekday_speeds, weekend_speeds))

# Speed across time-of-day categories
print(summary(aov(Avg_speed ~ Time_Category, data = m1_data)))

# Speed across junctions
print(summary(aov(Avg_speed ~ Junction, data = m1_data)))

# Correlation: Northbound vs Southbound
print(cor.test(m1_data$NB_Speed_mph, m1_data$SB_Speed_mph))

# Normal vs Incident/Roadworks speeds
normal_speeds   <- m1_data$Avg_speed[m1_data$Has_Incident == "Normal"]
incident_speeds <- m1_data$Avg_speed[m1_data$Has_Incident == "Incident/Roadworks"]
print(t.test(normal_speeds, incident_speeds))
