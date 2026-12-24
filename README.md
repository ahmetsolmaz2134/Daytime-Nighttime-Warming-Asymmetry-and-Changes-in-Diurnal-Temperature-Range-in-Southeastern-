# Daytime–Nighttime Warming Asymmetry and Changes in Diurnal Temperature Range in Southeastern Türkiye (1981–2025)

### An Analysis of Temperature Extremes, Tropical Nights, and Long-Term Warming Patterns

**Author:** Ahmet Solmaz  
**Research Field:** Geography, Climatology, Climate Change, and Environmental Research  
**Study Region:** Southeastern Türkiye  
**Study Period:** 1981–2025  
**Data Source:** NASA POWER  
**Programming Language:** R

---

## 1. Research Background

Climate change does not necessarily affect daytime and nighttime temperatures at the same rate. Changes in maximum and minimum temperatures can reveal important characteristics of regional warming, including the potential intensification of nighttime heat stress and modifications in the daily temperature cycle.

The difference between daily maximum and minimum temperatures, known as the Diurnal Temperature Range (DTR), is an important indicator of changes in the surface energy balance and regional climatic conditions.

A reduction in DTR may indicate that minimum temperatures are increasing more rapidly than maximum temperatures. Such a pattern can have implications for human thermal comfort, ecosystem functioning, agricultural productivity, and regional environmental conditions.

Southeastern Türkiye is an important region for investigating these processes because of its continental climatic characteristics, pronounced seasonal temperature variability, and exposure to extreme summer temperatures.

This research investigates long-term changes in daytime and nighttime temperatures across nine provinces of Southeastern Türkiye during 1981–2025.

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
8. To investigate whether nighttime warming has become more pronounced than daytime warming.

## 3. Study Area

The research covers nine provinces in Southeastern Türkiye:

- Adıyaman
- Batman
- Diyarbakır
- Gaziantep
- Kilis
- Mardin
- Siirt
- Şanlıurfa
- Şırnak

The regional comparison provides an opportunity to investigate spatial differences in temperature trends and nighttime warming characteristics.

## 4. Data Sources and Variables

Daily temperature data will be obtained directly from the NASA Prediction of Worldwide Energy Resources (NASA POWER) database.

**Study period:** 1 January 1981 – 31 December 2025.

| Variable | NASA POWER parameter | Unit |
|---|---|---|
| Daily maximum temperature | T2M_MAX | °C |
| Daily minimum temperature | T2M_MIN | °C |
| Diurnal Temperature Range | Derived | °C |

The Diurnal Temperature Range will be calculated as:

\[
DTR = T_{max} - T_{min}
\]

The study will use publicly accessible NASA POWER data. No privately collected meteorological station dataset is required.

**Data source:** https://power.larc.nasa.gov/

## 5. Methodology

The research combines non-parametric trend analysis, change-point detection, temperature-extreme indices, and comparative statistical methods.

### 5.1. Descriptive Statistical Analysis

The initial analysis will examine:

- Annual mean maximum temperature.
- Annual mean minimum temperature.
- Annual mean DTR.
- Seasonal temperature averages.
- Interannual temperature variability.
- Standard deviation and coefficient of variation.

These indicators will provide the statistical foundation for evaluating long-term temperature changes.

### 5.2. Mann–Kendall Trend Test

The Mann–Kendall test will be used to determine whether statistically significant monotonic trends exist in the temperature series.

The analysis will be applied to:

- Maximum temperature.
- Minimum temperature.
- Diurnal Temperature Range.
- Tropical night frequency.
- Extreme temperature indices.

Statistical significance will be evaluated using a 5% significance level.

### 5.3. Sen's Slope Estimator

Sen's slope will quantify the magnitude and direction of observed temperature trends.

The estimated slopes will be reported in:

- °C/year
- °C/decade

This will allow direct comparison of daytime and nighttime warming rates.

### 5.4. Pettitt Change-Point Test

The Pettitt test will identify potential statistically significant change points in the annual temperature series.

The analysis will investigate whether maximum temperature, minimum temperature, and DTR have experienced identifiable structural changes during the study period.

### 5.5. Extreme Temperature Indices

The study will investigate extreme temperature behaviour through percentile-based indices.

**TX90p:** Percentage of days when daily maximum temperature exceeds the 90th percentile of the reference-period distribution.

**TN90p:** Percentage of days when daily minimum temperature exceeds the 90th percentile of the reference-period distribution.

These indices will help determine whether unusually warm daytime and nighttime conditions have become more frequent.

Percentile thresholds will be calculated using a consistent reference period and an appropriate ETCCDI-style procedure.

### 5.6. Tropical Nights Analysis

Tropical nights will be investigated using three minimum-temperature thresholds:

- TR20: Daily minimum temperature above 20°C.
- TR23: Daily minimum temperature above 23°C.
- TR25: Daily minimum temperature above 25°C.

Annual and seasonal frequencies will be calculated for each province.

The analysis will assess whether warm nights have become more frequent and whether the magnitude of change differs across the study region.

### 5.7. Daytime–Nighttime Warming Asymmetry

A central component of this research is the comparison of maximum and minimum temperature trends.

The difference between their estimated warming rates will be calculated:

\[
W_{asymmetry} = Sen(T_{min}) - Sen(T_{max})
\]

A positive value indicates a greater estimated warming rate in minimum temperature, whereas a negative value indicates a greater estimated warming rate in maximum temperature.

This comparison will provide a quantitative assessment of daytime–nighttime warming asymmetry.

### 5.8. Interprovincial Comparison

The nine provinces will be compared using:

- Maximum temperature trends.
- Minimum temperature trends.
- DTR trends.
- TX90p and TN90p changes.
- TR20, TR23, and TR25 frequencies.
- Change-point years.
- Seasonal warming characteristics.

The objective is to identify regional similarities and differences in the evolution of daytime and nighttime temperatures.

## 6. Research Questions

The research addresses the following questions:

1. Have maximum and minimum temperatures increased significantly across Southeastern Türkiye between 1981 and 2025?
2. Is nighttime warming occurring more rapidly than daytime warming?
3. Has the Diurnal Temperature Range decreased over the study period?
4. Are warm nighttime conditions becoming more frequent?
5. Have extreme nighttime temperatures increased more rapidly than extreme daytime temperatures?
6. Do the nine provinces exhibit different warming characteristics?
7. Are the observed trends consistent across all seasons?

## 7. Expected Scientific Contribution

This study aims to provide a regional assessment of the changing relationship between daytime and nighttime temperatures.

Its main scientific contributions are expected to include:

- A comparative assessment of daytime and nighttime warming.
- Quantification of long-term changes in DTR.
- Identification of changes in warm-day and warm-night frequency.
- Assessment of tropical night evolution.
- Detection of potential climatic change points.
- A comparative evaluation of nine provinces within a common analytical framework.

By combining conventional temperature trends with percentile-based extremes and tropical night indicators, the research will provide a more comprehensive understanding of regional temperature variability.

The study will also contribute to the assessment of potential environmental and human thermal-stress implications associated with increasing nighttime temperatures.

## 8. Results

**Note:** Numerical findings will be added after downloading and processing the NASA POWER data. No statistical values or conclusions are assumed in advance.

The results section will report the following:

### 8.1. Long-Term Temperature Trends

Annual and seasonal Mann–Kendall statistics, Sen's slopes, significance levels, and trend directions for maximum and minimum temperatures will be presented separately for all nine provinces.

### 8.2. Changes in Diurnal Temperature Range

The temporal evolution of DTR will be evaluated to determine whether the daily difference between maximum and minimum temperatures has increased or decreased.

### 8.3. Daytime and Nighttime Warming Comparison

The estimated warming rates of maximum and minimum temperatures will be compared for each province.

### 8.4. Extreme Temperature Changes

Changes in TX90p and TN90p will be evaluated to identify differences in the frequency of unusually warm daytime and nighttime conditions.

### 8.5. Tropical Night Frequency

The annual frequency of TR20, TR23, and TR25 events will be compared across the nine provinces.

### 8.6. Climatic Change Points

Potential change points identified by the Pettitt test will be evaluated alongside the long-term trend results.

### 8.7. Regional Comparison

A comparative synthesis will identify which provinces exhibit the strongest daytime warming, nighttime warming, DTR changes, and increases in tropical night frequency.

## 9. Planned Figures and Outputs

The research will generate publication-oriented figures and statistical tables.

| Figure | Description |
|---|---|
| Figure 1 | Annual maximum temperature trends across nine provinces |
| Figure 2 | Annual minimum temperature trends across nine provinces |
| Figure 3 | Temporal evolution of Diurnal Temperature Range |
| Figure 4 | Comparison of daytime and nighttime warming rates |
| Figure 5 | Spatially comparative provincial temperature trend plots |
| Figure 6 | TX90p temporal changes |
| Figure 7 | TN90p temporal changes |
| Figure 8 | TR20 annual frequency |
| Figure 9 | TR23 annual frequency |
| Figure 10 | TR25 annual frequency |
| Figure 11 | Seasonal maximum and minimum temperature trends |
| Figure 12 | Pettitt change-point analysis |
| Figure 13 | Provincial comparison of temperature trend magnitudes |
| Figure 14 | Summary of daytime–nighttime warming asymmetry |

All figures will be generated using R and saved in the repository.

## 10. Reproducibility and Computational Environment

All data retrieval, processing, statistical analyses, and visualizations will be conducted in R.

The workflow will include:

1. Automated NASA POWER data retrieval.
2. Data quality assessment and missing-value inspection.
3. Daily temperature processing.
4. Calculation of DTR and extreme temperature indices.
5. Annual and seasonal aggregation.
6. Statistical trend and change-point analyses.
7. Provincial comparisons.
8. Generation of publication-quality figures.
9. Export of statistical results into Excel and CSV formats.

The repository will contain R scripts, processed datasets where redistribution is permitted, figures, and statistical result tables.

## 11. Repository Structure

```text
Daytime-Nighttime-Warming-Asymmetry-Southeastern-Turkiye/
│
├── README.md
│
├── data/
│   ├── raw/
│   └── processed/
│
├── scripts/
│   ├── 01_NASA_POWER_Data_Download.R
│   ├── 02_Data_Preprocessing.R
│   ├── 03_Descriptive_Statistics.R
│   ├── 04_Mann_Kendall_Sen_Analysis.R
│   ├── 05_Pettitt_Change_Point.R
│   ├── 06_DTR_Analysis.R
│   ├── 07_Temperature_Extremes.R
│   ├── 08_Tropical_Nights.R
│   ├── 09_Seasonal_Analysis.R
│   └── 10_Provincial_Comparison.R
│
├── figures/
│
├── results/
│   ├── Statistical_Results.xlsx
│   └── Provincial_Comparison.csv
│
└── LICENSE
```

## 12. Limitations and Interpretation

NASA POWER temperature estimates are gridded products and should not be interpreted as direct measurements from individual meteorological stations.

The results may therefore differ from station-based observations because of spatial resolution, data assimilation, and underlying product characteristics.

The analysis will also account for temporal consistency, missing observations, percentile-reference definitions, and serial dependence in trend testing.

Where appropriate, modified Mann–Kendall procedures or pre-whitening approaches will be considered to evaluate the influence of autocorrelation.

The interpretation will distinguish statistical trends from causal explanations. Observed temperature changes alone will not be treated as proof of a specific physical mechanism.

## 13. Conclusion

This research is designed to investigate an important but often overlooked dimension of regional climate change: the different evolution of daytime and nighttime temperatures.

By examining maximum and minimum temperatures, DTR, warm-day and warm-night indices, and tropical nights, the study will provide a detailed assessment of temperature variability and warming asymmetry across Southeastern Türkiye.

The comparative analysis of nine provinces will help identify regional differences in the magnitude, timing, and characteristics of observed temperature changes.

The findings will contribute to climatological research on regional warming patterns and provide a reproducible analytical framework for examining temperature extremes using publicly accessible climate data.

---

**Research conducted by Ahmet Solmaz.**

*Geography | Climatology | Climate Change | Environmental Research | Statistical Climate Analysis*

**Data source:** NASA POWER  
https://power.larc.nasa.gov/

**Study period:** 1981–2025  
**Region:** Southeastern Türkiye  
**Analysis environment:** R
