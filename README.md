# Daytime–Nighttime Warming Asymmetry and Changes in Diurnal Temperature Range in Southeastern Türkiye (1981–2025)

### An Analysis of Temperature Extremes, Tropical Nights, and Long-Term Warming Patterns

**Author:** Ahmet Solmaz  
**Research Field:** Geography, Climatology, Climate Change, and Environmental Research  
**Study Region:** Southeastern Türkiye (9 provinces)  
**Study Period:** 1981–2025  
**Data Source:** NASA POWER  
**Programming Language:** R  
**Analysis Environment:** R (Mann–Kendall, Sen's Slope, Pettitt Change-Point, ETCCDI Indices, Bootstrap Confidence Intervals)

---

## 1. Research Background

Climate change does not necessarily affect daytime and nighttime temperatures at the same rate. Changes in maximum and minimum temperatures can reveal important characteristics of regional warming, including the potential intensification of nighttime heat stress and modifications in the daily temperature cycle.

The difference between daily maximum and minimum temperatures, known as the Diurnal Temperature Range (DTR), is an important indicator of changes in the surface energy balance and regional climatic conditions.

Southeastern Türkiye is an important region for investigating these processes because of its continental climatic characteristics, pronounced seasonal temperature variability, and exposure to extreme summer temperatures.

This research investigates long-term changes in daytime and nighttime temperatures across nine provinces of Southeastern Türkiye during 1981–2025.

---

## 2. Research Objectives

The primary objective is to identify whether daytime and nighttime warming have developed at different rates across Southeastern Türkiye.

The specific objectives are:

1. To quantify long-term trends in daily maximum and minimum temperatures.
2. To investigate changes in the Diurnal Temperature Range (DTR).
3. To identify changes in extreme daytime and nighttime temperatures.
4. To examine the frequency and temporal evolution of tropical nights.
5. To identify statistically significant climatic change points.
6. To compare warming characteristics among the nine provinces.
7. To evaluate seasonal differences in daytime and nighttime warming.
8. To investigate whether daytime and nighttime warming have developed asymmetrically.

---

## 3. Study Area

The research covers nine provinces in Southeastern Türkiye:

| Province | Province | Province |
|----------|----------|----------|
| Adıyaman | Batman | Diyarbakır |
| Gaziantep | Kilis | Mardin |
| Siirt | Şanlıurfa | Şırnak |

---

## 4. Data Sources and Variables

Daily temperature data were obtained directly from the NASA Prediction of Worldwide Energy Resources (NASA POWER) database.

**Study period:** 1 January 1981 – 31 December 2025.

| Variable | NASA POWER parameter | Unit |
|----------|----------------------|------|
| Daily maximum temperature | T2M_MAX | °C |
| Daily minimum temperature | T2M_MIN | °C |
| Diurnal Temperature Range | Derived | °C |

The Diurnal Temperature Range was calculated as:

$$DTR = T_{max} - T_{min}$$

**Data source:** https://power.larc.nasa.gov/

---

## 5. Methodology

### 5.1. Descriptive Statistical Analysis
Annual and seasonal means, standard deviations, coefficients of variation, and interannual variability for Tmax, Tmin, Tmean, and DTR.

### 5.2. Mann–Kendall Trend Test
Non-parametric monotonic trend test applied to Tmax, Tmin, DTR, TX90p, TN90p, TR20, TR23, and TR25. Statistical significance evaluated at the 5% level.

### 5.3. Sen's Slope Estimator
Quantified trend magnitude in °C/decade (temperature) and %/decade or nights/decade (indices).

### 5.4. Pettitt Change-Point Test
Identified statistically significant structural breaks in annual Tmax, Tmin, and DTR series.

### 5.5. Extreme Temperature Indices (ETCCDI-style)
- **TX90p:** Percentage of days when Tmax exceeds the 90th percentile of the 1991–2020 reference period.
- **TN90p:** Percentage of days when Tmin exceeds the 90th percentile of the 1991–2020 reference period.

### 5.6. Tropical Nights
- **TR20:** Tmin > 20°C
- **TR23:** Tmin > 23°C
- **TR25:** Tmin > 25°C

### 5.7. Daytime–Nighttime Warming Asymmetry

$$W_{asymmetry} = Sen(T_{min}) - Sen(T_{max})$$

A **positive** value indicates faster nighttime warming; a **negative** value indicates faster daytime warming. Bootstrap 95% confidence intervals (10,000 resamples) were computed.

### 5.8. Interprovincial Comparison
All nine provinces compared across trends, extremes, tropical nights, change points, and seasonal characteristics.

---

## 6. Research Questions

1. Have maximum and minimum temperatures increased significantly across Southeastern Türkiye between 1981 and 2025?
2. Is daytime or nighttime warming occurring more rapidly?
3. Has the Diurnal Temperature Range changed over the study period?
4. Are warm nighttime conditions becoming more frequent?
5. Have extreme daytime or extreme nighttime temperatures increased more rapidly?
6. Do the nine provinces exhibit different warming characteristics?
7. Are the observed trends consistent across all seasons?

---

## 7. Results

### 7.1. Long-Term Temperature Trends (All Nine Provinces)

Both Tmax and Tmin show statistically significant warming (p < 0.05) in all nine provinces. **Tmax warming rates are systematically higher than Tmin warming rates** in most provinces, indicating a **daytime-dominated warming pattern**.

| Province | Tmax Sen (°C/dec) | Tmax p | Tmin Sen (°C/dec) | Tmin p | DTR Sen (°C/dec) | DTR p |
|---|---|---|---|---|---|---|
| Adıyaman | 0.360 | 3e-04 | 0.402 | 0 | −0.056 | 0.295 |
| Batman | 0.451 | 0 | 0.404 | 0 | +0.033 | 0.538 |
| Diyarbakır | 0.461 | 0 | 0.400 | 0 | +0.055 | 0.440 |
| Gaziantep | 0.443 | 0 | 0.412 | 0 | +0.050 | 0.406 |
| Kilis | 0.439 | 0 | 0.420 | 0 | +0.026 | 0.747 |
| Mardin | 0.483 | 0 | 0.417 | 0 | +0.072 | 0.156 |
| Siirt | 0.444 | 0 | 0.441 | 0 | −0.024 | 0.564 |
| Şanlıurfa | 0.398 | 0 | 0.416 | 0 | −0.014 | 0.822 |
| Şırnak | 0.445 | 0 | 0.449 | 0 | −0.011 | 0.868 |

**Key findings:**
- Tmax trends range from **+0.360 to +0.483 °C/decade** (all p < 0.001).
- Tmin trends range from **+0.400 to +0.449 °C/decade** (all p < 0.001).
- **DTR trends are not statistically significant** in any province (all p > 0.05). DTR is increasing in 5 provinces and decreasing in 4, but none significantly.

### 7.2. Daytime–Nighttime Warming Asymmetry

| Province | Asymmetry (Tmin − Tmax) | 95% CI Low | 95% CI High | Significant? |
|---|---|---|---|---|
| Adıyaman | +0.043 | −0.130 | +0.123 | No |
| Batman | −0.047 | −0.111 | +0.101 | No |
| Diyarbakır | −0.061 | −0.110 | +0.110 | No |
| Gaziantep | −0.030 | −0.120 | +0.118 | No |
| Kilis | −0.019 | −0.117 | +0.120 | No |
| Mardin | −0.066 | −0.116 | +0.123 | No |
| Siirt | −0.003 | −0.092 | +0.104 | No |
| Şanlıurfa | +0.019 | −0.115 | +0.120 | No |
| Şırnak | +0.004 | −0.110 | +0.118 | No |

**Critical finding:** The warming asymmetry is **negative in 6 of 9 provinces** (daytime warming faster), but **bootstrap 95% confidence intervals include zero in all nine provinces**. Therefore, the asymmetry is **not statistically significant** at the 5% level in any province. The point estimates suggest a slight daytime-dominated warming tendency, but the uncertainty is large.

### 7.3. Extreme Temperature Indices (TX90p, TN90p)

| Province | TX90p Sen (%/dec) | TN90p Sen (%/dec) | Subperiod 1981–1990 TX90p | TN90p | Subperiod 2021–2025 TX90p | TN90p |
|---|---|---|---|---|---|---|
| Adıyaman | 2.183 | 2.441 | 7.23 | 5.72 | 20.87 | 17.90 |
| Batman | 2.533 | 2.740 | 6.30 | 5.20 | 23.17 | 21.08 |
| Diyarbakır | 2.618 | 2.740 | 6.27 | 6.82 | 22.62 | 22.23 |
| Gaziantep | 2.740 | 2.446 | 6.27 | 5.94 | 24.42 | 20.26 |
| Kilis | 2.386 | 2.568 | 6.08 | 5.56 | 20.98 | 21.08 |
| Mardin | 2.714 | 2.740 | 5.34 | 5.50 | 21.03 | 21.08 |
| Siirt | 2.740 | 2.917 | 6.02 | 4.57 | 23.22 | 20.20 |
| Şanlıurfa | 2.395 | 2.509 | 6.46 | 5.48 | 22.18 | 18.83 |
| Şırnak | 2.791 | 3.381 | 4.90 | 4.03 | 20.92 | 20.42 |

**Key findings:**
- TX90p trends range from **+2.183 to +2.791 %/decade**.
- TN90p trends range from **+2.441 to +3.381 %/decade**.
- In the **1981–1990** subperiod, TX90p exceeded TN90p in 6 of 9 provinces.
- In the **2021–2025** subperiod, **TX90p exceeds TN90p in 8 of 9 provinces** (Kilis and Mardin show near-parity). This suggests **extreme daytime warming has recently outpaced extreme nighttime warming**.

### 7.4. Tropical Nights (TR20, TR23, TR25)

All tropical night trends are statistically significant (p < 0.05), except Adıyaman TR25 (never observed) and Adıyaman TR23 (Sen = 0).

| Province | TR20 Sen (nights/dec) | TR23 Sen (nights/dec) | TR25 Sen (nights/dec) | TR20 peak | TR23 peak | TR25 peak |
|---|---|---|---|---|---|---|
| Adıyaman | 1.91 | 0 | 0 | 13 (2020, 2023) | 5 (2023) | 0 |
| Batman | 8.30 | 8.82 | 3.87 | 94 (2024) | 69 (2024) | 32 (2025) |
| Diyarbakır | 9.02 | 6.83 | 1.64 | 91 (2024) | 52 (2024) | 21 (2025) |
| Gaziantep | 11.43 | 2.35 | 0 | 92 (2024) | 36 (2024) | 8 (2025) |
| Kilis | 12.77 | 2.74 | 0 | 106 (2024) | 48 (2024) | 6 (1998, 2020) |
| Mardin | 9.08 | 5.61 | 1.11 | 90 (2024) | 48 (2024) | 19 (2025) |
| Siirt | 9.13 | 7.78 | 2.42 | 87 (2024) | 52 (2024) | 23 (2025) |
| Şanlıurfa | 8.71 | 9.85 | 5.00 | 110 (2024) | 84 (2024) | 47 (2024) |
| Şırnak | 10.64 | 6.73 | 1.43 | 92 (2024) | 46 (2024) | 20 (2025) |

**Decadal means (TR20, nights/year):**

| Province | 1980s | 1990s | 2000s | 2010s | 2020s |
|---|---|---|---|---|---|
| Adıyaman | 1.56 | 2.60 | 4.30 | 5.50 | 10.50 |
| Batman | 54.89 | 63.10 | 64.30 | 79.00 | 84.33 |
| Diyarbakır | 43.56 | 49.60 | 55.40 | 70.10 | 75.50 |
| Gaziantep | 25.56 | 29.90 | 37.80 | 52.40 | 67.50 |
| Kilis | 30.89 | 46.40 | 59.20 | 69.90 | 81.17 |
| Mardin | 37.11 | 46.50 | 50.60 | 65.00 | 72.83 |
| Siirt | 45.78 | 52.20 | 59.30 | 72.00 | 76.50 |
| Şanlıurfa | 63.44 | 76.10 | 79.30 | 88.60 | 95.50 |
| Şırnak | 39.78 | 48.40 | 57.80 | 69.90 | 77.67 |

**Key findings:**
- TR20 has increased by **+1.91 to +12.77 nights/decade** across the region.
- TR23 has increased by **+2.35 to +9.85 nights/decade**.
- TR25 has increased by **+1.11 to +5.00 nights/decade** (Adıyaman, Gaziantep, Kilis show zero or near-zero TR25 trends).
- The **peak year for TR20 and TR23 is 2024** in almost all provinces.
- **Şanlıurfa** has the highest tropical night frequency (TR20 mean 79.64 nights/year; 2024 peak 110 nights).

### 7.5. Pettitt Change-Point Analysis

| Province | bp_Tmax | bp_Tmin | bp_DTR | Gap (min − max) |
|---|---|---|---|---|
| Adıyaman | 2005 | 2005 | 1994 | 0 |
| Batman | 2013 | 2005 | 1988 | 8 |
| Diyarbakır | 2004 | 2005 | 2020 | 1 |
| Gaziantep | 2005 | 2006 | 2020 | 1 |
| Kilis | 2005 | 2006 | 2019 | 1 |
| Mardin | 2004 | 2005 | 1997 | 1 |
| Siirt | 2013 | 2005 | 2002 | 8 |
| Şanlıurfa | 2005 | 2005 | 2008 | 0 |
| Şırnak | 1997 | 2004 | 2008 | 7 |

**Key findings:**
- Tmax change points cluster in **2004–2005** (6 of 9 provinces), with outliers in 1997 (Şırnak) and 2013 (Batman, Siirt).
- Tmin change points cluster in **2004–2006** (8 of 9 provinces).
- DTR change points are more dispersed (1988–2020).
- In most provinces, Tmax and Tmin change points are **within 1 year of each other**, indicating a coordinated regional shift.

### 7.6. Interannual Variability

| Province | Tmax mean (°C) | Tmax CV (%) | Tmin mean (°C) | Tmin CV (%) | DTR mean (°C) | DTR CV (%) |
|---|---|---|---|---|---|---|
| Adıyaman | 17.21 | 5.50 | 5.00 | 18.57 | 12.20 | 3.73 |
| Batman | 22.64 | 4.31 | 9.92 | 8.76 | 12.72 | 3.16 |
| Diyarbakır | 22.53 | 4.63 | 8.84 | 9.83 | 13.69 | 3.20 |
| Gaziantep | 22.59 | 4.30 | 9.31 | 8.52 | 13.28 | 3.59 |
| Kilis | 24.22 | 3.75 | 11.07 | 6.89 | 13.15 | 3.74 |
| Mardin | 22.60 | 4.37 | 9.00 | 9.32 | 13.60 | 3.14 |
| Siirt | 21.12 | 4.46 | 9.36 | 9.51 | 11.76 | 3.04 |
| Şanlıurfa | 24.69 | 3.73 | 11.17 | 7.23 | 13.53 | 3.24 |
| Şırnak | 20.81 | 4.40 | 9.12 | 9.26 | 11.69 | 3.23 |

**Key findings:**
- Tmin exhibits much higher interannual variability (CV 6.9–18.6%) than Tmax (CV 3.7–5.5%).
- DTR variability is relatively low (CV 3.0–3.7%) and stable across provinces.
- **Adıyaman** has the lowest Tmin mean (5.00°C) and highest Tmin CV (18.57%), reflecting its more continental character.
- **Şanlıurfa** has the highest Tmax mean (24.69°C) and Tmin mean (11.17°C).

### 7.7. Regional Comparison Summary

| Province | Tmax trend rank | Tmin trend rank | DTR rank | TN90p rank | TR20 rank |
|---|---|---|---|---|---|
| Adıyaman | 9 | 8 | 1 | 9 | 9 |
| Batman | 3 | 7 | 6 | 3 | 6 |
| Diyarbakır | 2 | 9 | 8 | 3 | 4 |
| Gaziantep | 6 | 6 | 7 | 8 | 1 |
| Kilis | 7 | 3 | 5 | 6 | 2 |
| Mardin | 1 | 4 | 9 | 3 | 5 |
| Siirt | 5 | 2 | 2 | 2 | 3 |
| Şanlıurfa | 8 | 5 | 3 | 7 | 7 |
| Şırnak | 4 | 1 | 4 | 1 | 8 |

**Key findings:**
- **Mardin** has the fastest Tmax warming (+0.483 °C/decade).
- **Şırnak** has the fastest Tmin warming (+0.449 °C/decade) and fastest TN90p increase (+3.381 %/decade).
- **Siirt** has the second-fastest Tmin warming and TN90p increase.
- **Gaziantep** has the fastest TR20 increase (+11.43 nights/decade).
- **Kilis** has the second-fastest TR20 increase (+12.77 nights/decade).

---

## 8. Results Files (Excel & CSV Outputs)

All statistical outputs are stored in the `results/` directory.

### 8.1. Excel Result Workbooks

| Stage | File | Content |
|---|---|---|
| 2 | `Stage2_QC_Report_1981_2025.xlsx` | Data quality control report |
| 3 | `Stage3_Descriptive_Statistics_SE_Turkiye_1981_2025.xlsx` | Descriptive statistics (mean, SD, CV) |
| 4 | `Stage4_Asymmetry_Trends_20261224_052800.xlsx` | Mann–Kendall & Sen's slope trends (Tmax, Tmin, DTR) |
| 5 | `Stage5_Pettitt_Changepoint_20261224_053005.xlsx` | Pettitt change-point results |
| 6 | `Stage6_Warming_Asymmetry_CI_20261224_053125.xlsx` | Warming asymmetry with bootstrap 95% CI |
| 7 | `Stage7_TX90p_TN90p_Extremes_20261224_053258.xlsx` | TX90p / TN90p extreme indices |
| 8 | `Stage8_Tropical_Nights_20261224_053452.xlsx` | TR20 / TR23 / TR25 tropical nights |
| 9 | `Stage9_Seasonal_Analysis_20261224_053610.xlsx` | Seasonal trends and means |
| 10 | `Stage10_Interprovincial_Comparison_20261224_053735.xlsx` | Interprovincial comparison matrix |
| — | `SE_Turkiye_DTR_Asymmetry_1991_2020ref.xlsx` | Combined DTR & asymmetry (1991–2020 reference) |

### 8.2. Key CSV Result Files

| File | Content |
|---|---|
| `Master_Comparison_Matrix.csv` | Master interprovincial comparison matrix (all key metrics) |
| `MK_Sen_Summary.csv` | Mann–Kendall Z and Sen's slope summary for TR20/TR23/TR25 |
| `Asymmetry_Bootstrap_95CI.csv` | Bootstrap 95% CI for warming asymmetry |
| `TX90p_TN90p_Trends.csv` | Extreme index trends per province |
| `Annual_Counts.csv` | Annual TR20/TR23/TR25 counts (1981–2025) |
| `Annual_Series_1981_2025.csv` | Annual Tmax, Tmin, DTR series |
| `Annual_TX90p_TN90p.csv` | Annual TX90p and TN90p values |
| `Decadal_Means.csv` | Decadal means per province (TR20/TR23/TR25) |
| `Interannual_Variability.csv` | Interannual variability metrics (mean, SD, CV) |
| `Seasonal_Annual_Series.csv` | Seasonal Tmax, Tmin, DTR series |
| `Seasonal_Trends_Province.csv` | Seasonal trends per province |
| `Seasonal_Means_Summary.csv` | Seasonal means summary |
| `Seasonal_Distribution.csv` | Seasonal distribution statistics |
| `Regional_Season_Summary.csv` | Regional seasonal summary |
| `Subperiod_Comparison.csv` | Subperiod comparison (1981–1990, 1991–2020, 2021–2025) |
| `Thresholds_1991_2020.csv` | 90th percentile thresholds (DOY-based, 1991–2020 reference) |
| `Pettitt_Summary_Wide.csv` | Wide-format Pettitt change-point summary |
| `Pettitt_Detailed_Long.csv` | Long-format Pettitt results |
| `Breakpoints_Comparison.csv` | Pettitt breakpoints comparison |
| `Breakpoint_Frequency.csv` | Breakpoint frequency by year |
| `Regime_Segments.csv` | Pre/post change-point regime segments |
| `Peak_Years.csv` | Peak temperature years |
| `Province_Overall_Summary.csv` | Overall summary per province |
| `Top_Rankings_Summary.csv` | Top rankings of provinces by metric |
| `Z_Score_Profiles.csv` | Z-score profiles per province |

---

## 9. Figures

All figures were generated in R and are stored in the repository root. Each figure corresponds to a specific analytical stage.

### 9.1. Long-Term Temperature and DTR Trends

| Figure | File | Description |
|---|---|---|
| 1 | `01_province_temperature_dtr_summary.png` | Provincial temperature and DTR summary (all 9 provinces) |
| 2 | `04_annual_dtr_trajectories.png` | Annual DTR trajectories across nine provinces |
| 3 | `03_interannual_variability_cv_dtr.png` | Interannual variability and CV of DTR |
| 4 | `02_pre_post_mean_shifts.png` | Pre/post change-point mean shifts |

### 9.2. Warming Asymmetry

| Figure | File | Description |
|---|---|---|
| 5 | `01_warming_asymmetry_by_province.png` | Warming asymmetry by province |
| 6 | `01_asymmetry_forest_95CI.png` | Forest plot of asymmetry with 95% CI |
| 7 | `01_warming_asymmetry_1991_2020ref.png` | Warming asymmetry (1991–2020 reference) |
| 8 | `02_sen_tmax_vs_tmin_1to1.png` | Sen's slope Tmax vs Tmin 1:1 comparison |
| 9 | `03_asymmetry_bootstrap_distributions.png` | Bootstrap distributions of asymmetry |

### 9.3. Extreme Temperature Indices (TX90p, TN90p)

| Figure | File | Description |
|---|---|---|
| 10 | `01_tx90p_tn90p_annual_facets.png` | TX90p and TN90p annual facets |
| 11 | `02_tx90p_tn90p_sen_slopes.png` | TX90p and TN90p Sen's slopes |
| 12 | `03_extreme_tn90p_vs_tx90p_trends.png` | Extreme TN90p vs TX90p trends |
| 13 | `03_extreme_trend_asymmetry_delta.png` | Extreme trend asymmetry delta |

### 9.4. Tropical Nights (TR20, TR23, TR25)

| Figure | File | Description |
|---|---|---|
| 14 | `01_tropical_nights_annual_facets.png` | Tropical nights annual facets |
| 15 | `02_decadal_heatmap_tr20_tr23_tr25.png` | Decadal heatmap of TR20, TR23, TR25 |
| 16 | `03_tropical_nights_facets.png` | Tropical nights facets by province |
| 17 | `03_sen_slopes_tropical_nights.png` | Sen's slopes for tropical nights |
| 18 | `04_seasonal_share_tropical_nights.png` | Seasonal share of tropical nights |

### 9.5. Seasonal Analysis

| Figure | File | Description |
|---|---|---|
| 19 | `01_seasonal_trends_heatmaps.png` | Seasonal trend heatmaps |
| 20 | `02_seasonal_asymmetry_heatmap.png` | Seasonal asymmetry heatmap |
| 21 | `02_seasonal_temperature_dtr_heatmap.png` | Seasonal temperature and DTR heatmap |
| 22 | `03_regional_seasonal_trends_bar.png` | Regional seasonal trends bar chart |

### 9.6. Change-Point Analysis

| Figure | File | Description |
|---|---|---|
| 23 | `01_pettitt_breakpoints_timeline.png` | Pettitt breakpoints timeline |
| 24 | `03_pettitt_dtr_regimes_facets.png` | Pettitt DTR regime facets |
| 25 | `03_breakpoint_alignment_matrix.png` | Breakpoint alignment matrix |

### 9.7. Interprovincial Comparison

| Figure | File | Description |
|---|---|---|
| 26 | `01_interprovincial_master_heatmap.png` | Interprovincial master comparison heatmap |
| 27 | `02_ranked_warming_and_dtr_panel.png` | Ranked warming and DTR panel |

---

## 10. Reproducibility and Computational Environment

All data retrieval, processing, statistical analyses, and visualizations were conducted in R.

**Workflow:**

1. Automated NASA POWER data retrieval (`Code1..R`)
2. Data quality assessment and missing-value inspection (`Code2..R`)
3. Daily temperature processing (`Code 3..R`)
4. Calculation of DTR and extreme temperature indices (`Code 4..R`, `Code 5..R`)
5. Annual and seasonal aggregation (`Code 6..R`)
6. Statistical trend and change-point analyses (`Code 7..R`)
7. Provincial comparisons (`Code 8..R`, `Code 9..R`, `Code 10..R`)
8. Generation of publication-quality figures
9. Export of statistical results into Excel and CSV formats

---

## 11. Repository Structure

---

## 12. Limitations and Interpretation

- NASA POWER temperature estimates are gridded products and should not be interpreted as direct measurements from individual meteorological stations.
- Results may differ from station-based observations because of spatial resolution, data assimilation, and underlying product characteristics.
- Temporal consistency, missing observations, percentile-reference definitions, and serial dependence in trend testing were accounted for.
- Where appropriate, modified Mann–Kendall procedures or pre-whitening approaches were considered to evaluate the influence of autocorrelation.
- The interpretation distinguishes statistical trends from causal explanations. Observed temperature changes alone are not treated as proof of a specific physical mechanism.
- **Bootstrap confidence intervals (10,000 resamples) were used to quantify uncertainty in the warming asymmetry estimates. All 95% CIs include zero, so the asymmetry is not statistically significant.**
- The 2020s decadal means are based on only 6 years (2020–2025) and should be interpreted with caution.

---

## 13. Conclusion

This research provides a detailed assessment of daytime–nighttime warming asymmetry and temperature extremes across nine provinces of Southeastern Türkiye during 1981–2025.

**Principal findings:**

1. **Both Tmax and Tmin have increased significantly** across all nine provinces (p < 0.001), with Tmax trends of +0.360 to +0.483 °C/decade and Tmin trends of +0.400 to +0.449 °C/decade.
2. **Tmax warming rates exceed Tmin warming rates** in 6 of 9 provinces (negative asymmetry), but **bootstrap 95% CIs include zero in all provinces**, so the asymmetry is not statistically significant.
3. **DTR trends are not statistically significant** in any province (p > 0.05). DTR is increasing in 5 provinces and decreasing in 4, with no clear regional pattern.
4. **TX90p and TN90p have both increased significantly** (TX90p: +2.183 to +2.791 %/decade; TN90p: +2.441 to +3.381 %/decade).
5. **In the 2021–2025 subperiod, TX90p exceeds TN90p in 8 of 9 provinces**, suggesting recent extreme daytime warming has outpaced extreme nighttime warming.
6. **Tropical nights have increased substantially** across all provinces: TR20 by +1.91 to +12.77 nights/decade, TR23 by +2.35 to +9.85 nights/decade, and TR25 by +1.11 to +5.00 nights/decade.
7. **Pettitt change points cluster in 2004–2006** for Tmax and Tmin in most provinces, indicating a coordinated regional climate shift.
8. **Şanlıurfa** has the highest tropical night frequency (TR20 mean 79.64 nights/year; 2024 peak 110 nights) and the second-highest Tmax mean (24.69°C).
9. **Mardin** has the fastest Tmax warming (+0.483 °C/decade), while **Şırnak** has the fastest Tmin warming (+0.449 °C/decade) and fastest TN90p increase (+3.381 %/decade).
10. **Adıyaman** has the lowest Tmin mean (5.00°C) and highest Tmin CV (18.57%), reflecting its more continental character.

The findings contribute to climatological research on regional warming patterns and provide a reproducible analytical framework for examining temperature extremes using publicly accessible climate data. The pronounced increases in tropical nights and extreme temperature indices have significant implications for human thermal comfort, ecosystem functioning, agricultural productivity, and regional environmental conditions in Southeastern Türkiye.

---

**Research conducted by Ahmet Solmaz.**

*Geography | Climatology | Climate Change | Environmental Research | Statistical Climate Analysis*

**Data source:** NASA POWER  
https://power.larc.nasa.gov/

**Study period:** 1981–2025  
**Region:** Southeastern Türkiye  
**Analysis environment:** R
