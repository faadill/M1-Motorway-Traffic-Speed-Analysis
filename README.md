# 🚗 M1 Motorway Traffic Speed Analysis

A statistical analysis of speed patterns on the M1 motorway (London → Leeds), built to help logistics and transportation companies plan more efficient, predictable delivery schedules.

This project was originally developed as part of my MSc Data Science coursework at Northumbria University, and has been restructured here as a self-contained, reproducible analysis with real live-collected traffic data.

---

## 📌 Project Overview

The M1 is one of the busiest motorways connecting London to the North of England. Understanding how speed varies by **junction**, **day type** (weekday/weekend) and **time of day** helps businesses:

- Choose lower-risk delivery windows
- Identify junctions prone to congestion or roadworks
- Avoid assuming symmetric travel times on return journeys

## 🎯 Objectives

- Design an efficient **sampling strategy** to capture representative speed data with minimal collection effort
- Clean and structure live traffic data for analysis
- Use **descriptive statistics** to summarise speed patterns
- Apply **inferential statistics** (t-tests, ANOVA, correlation) to test whether observed differences are statistically significant
- Translate the results into **actionable recommendations** for a logistics business

## 🧪 Methodology

**Data source:** Live speed data collected from [Traffic England](https://www.trafficengland.com/traffic-report) across 18–20 April 2026.

**Sampling design:**
- The M1 has 54 junctions (J1–J48). Rather than recording all of them, junctions were sampled at fixed intervals to give 9 evenly-spaced observation points, with the very first few (city-adjacent) junctions excluded to avoid dense urban traffic effects.
- A random number generator selected the starting junction offset, ensuring the sample wasn't cherry-picked.
- Each junction was further stratified by **day type** (weekday/weekend) and **time of day** (morning/afternoon/evening), giving 54 total observations across 9 junctions × 2 day types × 3 time periods.
- Night-time data was intentionally excluded, as deliveries are assumed to run during the day and night-time readings can be distorted by scheduled maintenance.

**Analysis tools:** R (`dplyr`, `ggplot2`), using descriptive statistics followed by inferential testing with a **Bonferroni-corrected significance threshold** (0.05 ÷ 5 tests = 0.01) to control for running multiple comparisons on the same dataset.

## 📁 Repository Structure

```
├── data/
│   └── m1_motorway_data.csv       # 54-observation sampled dataset
├── scripts/
│   └── m1_traffic_analysis.R      # Full analysis: preprocessing, stats, plots
├── images/
│   └── fig1 ... fig7              # Exported charts from the analysis
└── README.md
```

## 📊 Key Findings

| Test | Comparison | p-value | Significant? |
|---|---|---|---|
| Welch t-test | Weekday vs Weekend | 0.008 | ✅ Yes |
| One-way ANOVA | Time of day (3 groups) | 0.587 | ❌ No |
| One-way ANOVA | Junction (9 groups) | <0.001 | ✅ Yes |
| Pearson correlation | Northbound vs Southbound speed | 0.112 | ❌ No |
| Welch t-test | Normal vs Incident/Roadworks | 0.059 | ❌ No |

**Highlights:**
- Average motorway speed across all observations: **63.7 mph** (Northbound 63.3 mph, Southbound 64.0 mph)
- **Weekend traffic moves significantly faster** than weekday traffic — a statistically robust result even after correcting for multiple testing
- Speed **varies significantly by junction** — J11A (Bedfordshire) recorded the lowest average (52.2 mph, with a low of 19 mph during roadworks), while J16 (Northamptonshire) recorded the highest (67.7 mph)
- **No significant correlation** between Northbound and Southbound speeds — meaning return-journey times shouldn't be estimated from the outbound leg
- Time-of-day and incident effects were not statistically significant in this sample, likely due to the limited number of observations — a useful caveat for interpreting small real-world datasets

## 📈 Visualisations

| | |
|---|---|
| ![Average speed per junction](images/fig1_avg_speed_by_junction.png) | ![Speed distribution boxplot](images/fig2_speed_distribution_boxplot.png) |
| ![Heatmap](images/fig3_heatmap_junction_time.png) | ![Incident impact](images/fig4_speed_normal_vs_incident.png) |
| ![Time and day type](images/fig5_speed_by_time_and_daytype.png) | ![NB vs SB scatter](images/fig6_scatter_NB_vs_SB.png) |

![Faceted view per junction](images/fig7_faceted_junction_time_daytype.png)

## 💡 Business Recommendations

1. **Plan deliveries on weekends where possible** — speeds are consistently higher and travel times more predictable
2. **Treat J11A as a risk junction** — frequently affected by roadworks; consider alternative routing
3. **Don't assume symmetric NB/SB travel times** for round trips
4. Factor in **non-speed variables** (vehicle type, road conditions, driver behaviour) alongside this analysis for full route planning

## 🔍 Limitations & What I'd Improve

Being upfront about the constraints of this analysis, and how I'd address them with more time or resources:

- **Small sample size (n=54).** With only 6 observations per junction, several tests (time-of-day, incident impact) likely lacked the statistical power to detect real effects — the ANOVA and t-test results for these should be read as "inconclusive" rather than "no effect exists." A larger sample, or continuous data logging over several weeks, would give more reliable estimates.
- **Narrow time window.** All data was collected across a single 3-day period (18–20 April 2026). This can't capture seasonal effects, school holidays, or one-off events — a longitudinal sample across several weeks/months would generalise much better.
- **Systematic sampling may miss local variation.** Sampling every 6th junction is efficient, but it assumes speed patterns are reasonably smooth between sampled junctions — congestion hotspots between sample points wouldn't be captured. A stratified random sample within each region, rather than fixed intervals, would reduce this risk.
- **Multiple separate tests instead of one model.** I ran independent t-tests and ANOVAs for each factor (day type, time, junction) with a Bonferroni correction. A single **mixed-effects regression model** (with junction as a random effect and day type/time as fixed effects) would let me estimate all these effects simultaneously, control for confounding between them, and avoid the conservativeness of Bonferroni correction.
- **No effect sizes reported.** The report leans heavily on p-values. Reporting effect sizes (e.g. Cohen's d for the weekday/weekend difference) alongside p-values would give a clearer sense of practical significance, not just statistical significance.
- **Missing confounders.** Weather, vehicle volume, and public holidays weren't captured but plausibly affect speed. Adding these as covariates would strengthen the causal story around the "no significant incident effect" finding, which is currently likely just underpowered rather than truly null.
- **Manual data collection risk.** Since speeds were read live from a public traffic site rather than pulled via API, there's some risk of transcription error at the margins — an automated scraper or an official Highways England data feed would remove this risk entirely for a future version.

## 🛠️ How to Reproduce

```r
install.packages(c("dplyr", "ggplot2"))
setwd("path/to/repo")
source("scripts/m1_traffic_analysis.R")
```

## 🧠 Skills Demonstrated

`R programming` · `data wrangling (dplyr)` · `data visualisation (ggplot2)` · `sampling design` · `descriptive statistics` · `hypothesis testing (t-test, ANOVA, correlation)` · `multiple-comparisons correction` · `translating statistics into business recommendations`

---

*Author: Mohammed Fadil — MSc Data Science, Northumbria University Newcastle*
