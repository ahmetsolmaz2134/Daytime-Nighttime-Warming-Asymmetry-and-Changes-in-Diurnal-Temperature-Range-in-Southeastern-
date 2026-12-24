# Daytime–Nighttime Warming Asymmetry and Changes in Diurnal Temperature Range in Southeastern Türkiye (1981–2025)

## A Comprehensive Assessment of Temperature Trends, Extreme Thermal Conditions, Tropical Nights, Seasonal Warming, and Climatic Change Points

**Author:** Ahmet Solmaz  
**Study Region:** Southeastern Türkiye  
**Study Period:** 1981–2025  
**Spatial Coverage:** 9 Provinces  
**Temporal Resolution:** Daily  
**Primary Data Source:** NASA Prediction of Worldwide Energy Resources (NASA POWER)  
**Programming Environment:** R  
**Research Fields:** Geography, Climatology, Climate Change, Environmental Geography, Statistical Climate Analysis

---

## 1. Abstract

The temporal evolution of maximum and minimum temperatures provides important information about the changing characteristics of regional climate systems. However, climate warming does not necessarily occur at the same rate during daytime and nighttime periods. Differences between maximum and minimum temperature trends may influence the Diurnal Temperature Range (DTR), the frequency of extreme thermal conditions, and the persistence of warm nighttime environments.

This study investigates long-term daytime and nighttime temperature changes across nine provinces of Southeastern Türkiye between 1981 and 2025 using daily temperature data obtained from the NASA Prediction of Worldwide Energy Resources (NASA POWER) database.

The research examines maximum temperature (Tmax), minimum temperature (Tmin), estimated mean temperature, and DTR. It additionally investigates warming asymmetry, percentile-based extreme temperature indices (TX90p and TN90p), tropical nights (TR20, TR23, and TR25), seasonal temperature trends, and potential climatic change points.

The statistical framework includes the Mann–Kendall trend test, Sen's slope estimator, Pettitt change-point analysis, bootstrap confidence intervals, descriptive statistics, decadal comparisons, and interprovincial assessments.

The results reveal statistically significant warming in both maximum and minimum temperatures across all nine provinces. Maximum temperature trends range from +0.360 to +0.483 °C per decade, while minimum temperature trends range from +0.402 to +0.449 °C per decade.

Mardin exhibits the strongest maximum temperature trend (+0.483 °C per decade), whereas Şırnak exhibits the strongest minimum temperature trend (+0.449 °C per decade).

Despite these widespread warming trends, DTR trends are not statistically significant in any of the nine provinces. Similarly, all bootstrap 95% confidence intervals for the daytime–nighttime warming asymmetry include zero. Therefore, the results do not establish a statistically significant province-wide dominance of daytime or nighttime warming over the complete study period.

Extreme warm-day and warm-night frequencies have increased significantly in all nine provinces. TX90p trends range from +2.183 to +2.791 percentage points per decade, whereas TN90p trends range from +2.441 to +3.381 percentage points per decade.

The tropical night analysis identifies particularly pronounced changes. TR20 increases by +1.91 to +12.77 nights per decade, with the strongest trend occurring in Kilis. Şanlıurfa exhibits the highest mean annual TR20 frequency, approximately 79.64 nights.

Seasonal analysis demonstrates that summer is particularly important for understanding regional warming. The regional mean summer Tmin trend reaches +0.625 °C per decade, exceeding the corresponding Tmax trend of +0.515 °C per decade.

Pettitt analysis identifies statistically significant change points in maximum and minimum temperatures, predominantly concentrated between 2004 and 2006. In contrast, DTR change points are not statistically significant.

Overall, the findings demonstrate substantial regional warming, increasing extreme thermal conditions, and a pronounced increase in nighttime heat exposure. They also demonstrate that temperature trends, extreme conditions, and warming characteristics vary considerably between provinces and seasons.

---

## 2. Introduction and Research Background

Climate change is transforming the thermal characteristics of regional environments. Increasing temperatures influence atmospheric processes, hydrological conditions, ecosystems, agricultural production, and human thermal exposure.

Nevertheless, the investigation of climate warming requires more than the examination of annual mean temperature.

Maximum and minimum temperatures represent different aspects of the daily thermal cycle. Maximum temperatures are associated primarily with daytime thermal conditions, whereas minimum temperatures provide information about nighttime conditions.

A region may experience different rates of daytime and nighttime warming. These differences are important because they can influence the daily temperature range and the occurrence of extreme thermal conditions.

The Diurnal Temperature Range is defined as:

\[
DTR=T_{\max}-T_{\min}
\]

A decreasing DTR may indicate relatively stronger nighttime warming, whereas an increasing DTR may indicate relatively stronger daytime warming. However, DTR trends alone do not establish the statistical significance of the difference between maximum and minimum temperature trends.

The comparison of Tmax and Tmin trends is therefore essential for evaluating daytime–nighttime warming asymmetry.

Southeastern Türkiye represents an important geographical setting for this investigation because of its pronounced seasonal temperature variability, continental climatic characteristics, and high summer temperatures.

The nine provinces examined in this research provide an opportunity to investigate regional differences in warming characteristics and nighttime thermal conditions.

The study is particularly relevant because increasing nighttime temperatures may reduce the availability of cooler nighttime conditions during warm periods. This has potential implications for thermal comfort, environmental vulnerability, and regional adaptation planning.

The research therefore adopts an integrated climatological approach combining long-term temperature trends, extreme indices, tropical nights, seasonal analysis, and change-point detection.

## 3. Research Questions

The research addresses the following questions:

1. Have maximum and minimum temperatures increased significantly across the nine provinces between 1981 and 2025?
2. Which provinces exhibit the strongest daytime and nighttime warming trends?
3. Are maximum and minimum temperatures warming at statistically distinguishable rates?
4. Have the temporal characteristics of DTR changed significantly?
5. Are unusually warm days and nights becoming more frequent?
6. How rapidly are tropical night frequencies increasing?
7. Which provinces experience the greatest frequency of nights exceeding 20, 23, and 25 °C?
8. Are there identifiable structural changes in maximum and minimum temperature series?
9. Do the observed warming trends differ between winter, spring, summer, and autumn?
10. Which provinces exhibit the most pronounced changes in extreme nighttime thermal conditions?

## 4. Research Objectives

The principal objective is to determine the magnitude, direction, and temporal characteristics of daytime and nighttime warming in Southeastern Türkiye.

The specific objectives are:

- To quantify long-term Tmax and Tmin trends.
- To evaluate changes in DTR.
- To estimate daytime–nighttime warming asymmetry.
- To quantify the uncertainty associated with warming asymmetry.
- To investigate extreme warm-day and warm-night frequencies.
- To examine tropical night frequency using three temperature thresholds.
- To identify potential temperature change points.
- To compare pre-change and post-change temperature conditions.
- To examine seasonal differences in warming rates.
- To identify interprovincial differences in climatic behavior.
- To develop a reproducible statistical framework for regional climate-change assessment.

## 5. Study Area

The study covers nine provinces in Southeastern Türkiye:

| Province | Province | Province |
|---|---|---|
| Adıyaman | Batman | Diyarbakır |
| Gaziantep | Kilis | Mardin |
| Siirt | Şanlıurfa | Şırnak |

The study period extends from 1981 to 2025, providing 45 calendar years of daily temperature information.

The analysis is conducted independently for each province before the results are compared at the regional level.

This approach makes it possible to identify differences that may be obscured by regional averages.

## 6. Data Source and Variables

### 6.1. NASA POWER

Daily meteorological data were obtained from the NASA Prediction of Worldwide Energy Resources database.

**Official data portal:** https://power.larc.nasa.gov/

NASA POWER provides meteorological and solar-related datasets derived from satellite observations, atmospheric models, and other scientific data products.

The present research uses the following temperature parameters:

| Variable | NASA POWER Parameter | Unit |
|---|---|---|
| Daily maximum temperature | T2M_MAX | °C |
| Daily minimum temperature | T2M_MIN | °C |
| Daily mean temperature | Derived variable | °C |
| Diurnal Temperature Range | Derived variable | °C |

The estimated daily mean temperature is calculated as:

\[
T_{mean}=\frac{T_{\max}+T_{\min}}{2}
\]

The Diurnal Temperature Range is calculated as:

\[
DTR=T_{\max}-T_{\min}
\]

### 6.2. Provincial Dataset Structure

The repository contains separate daily NASA POWER datasets for all nine provinces.

| Province | Dataset |
|---|---|
| Adıyaman | `nasa_power_Adiyaman_1981_2025.csv` |
| Batman | `nasa_power_Batman_1981_2025.csv` |
| Diyarbakır | `nasa_power_Diyarbakir_1981_2025.csv` |
| Gaziantep | `nasa_power_Gaziantep_1981_2025.csv` |
| Kilis | `nasa_power_Kilis_1981_2025.csv` |
| Mardin | `nasa_power_Mardin_1981_2025.csv` |
| Siirt | `nasa_power_Siirt_1981_2025.csv` |
| Şanlıurfa | `nasa_power_Sanliurfa_1981_2025.csv` |
| Şırnak | `nasa_power_Sirnak_1981_2025.csv` |

A combined daily dataset is also available:

`NASA_POWER_SE_Turkiye_1981_2025_daily.csv`

### 6.3. Data Quality Control

The data-processing framework includes:

- Missing-value inspection.
- Tmax–Tmin consistency assessment.
- Identification of inverted maximum and minimum temperature records.
- Temporal continuity assessment.
- Daily variable calculation.
- Annual aggregation.
- Seasonal aggregation.
- Provincial data organization.

A separate quality-control report is available as:

`Stage2_QC_Report_1981_2025.xlsx`

The inverted-temperature inspection output is:

`qc_inverted_tmax_tmin_rows.csv`

The presence of a quality-control file should not be interpreted as evidence that all potential uncertainties in gridded meteorological data have been eliminated.

## 7. Statistical Methodology

### 7.1. Descriptive Statistics

Descriptive statistics were used to characterize the long-term temperature distributions of the nine provinces.

The following indicators were examined:

- Mean daily maximum temperature.
- Mean daily minimum temperature.
- Mean estimated daily temperature.
- Mean DTR.
- Standard deviation.
- Absolute minimum and maximum observations.
- Annual variability.
- Coefficient of variation.
- Annual tropical night averages.

The coefficient of variation was calculated as:

\[
CV=\frac{SD}{Mean}\times100
\]

The coefficient of variation was used to compare relative variability between temperature variables.

### 7.2. Mann–Kendall Trend Test

The Mann–Kendall test was employed to investigate monotonic temporal trends.

The method is widely used in climatological and hydrological research because it does not require the observations to follow a normal distribution.

The test was applied to:

- Annual Tmax.
- Annual Tmin.
- Annual DTR.
- TX90p.
- TN90p.
- TR20.
- TR23.
- TR25.
- Seasonal temperature series.

The significance level was defined as:

\[
\alpha=0.05
\]

A positive Kendall statistic indicates an increasing trend, while a negative statistic indicates a decreasing trend.

The p value was used to evaluate statistical significance.

### 7.3. Sen's Slope Estimator

Sen's slope was used to estimate the magnitude of monotonic trends.

For temperature variables, the results are presented in °C per decade.

For percentile indices, the results are expressed in percentage points per decade.

For tropical night indices, the results are expressed in nights per decade.

The slope estimator provides a robust measure of trend magnitude and is less sensitive to extreme individual observations than ordinary least-squares slope estimation.

### 7.4. Daytime–Nighttime Warming Asymmetry

The relative difference between daytime and nighttime warming was evaluated using:

\[
A=Sen(T_{\min})-Sen(T_{\max})
\]

The interpretation is:

- \(A>0\): The estimated nighttime warming rate is greater.
- \(A<0\): The estimated daytime warming rate is greater.
- \(A\approx0\): The estimated warming rates are similar.

The asymmetry indicator was calculated in °C per decade.

Importantly, the sign of the asymmetry estimate describes the direction of the estimated difference, not necessarily a statistically significant difference.

### 7.5. Bootstrap Confidence Intervals

Bootstrap analysis was used to evaluate the uncertainty associated with warming asymmetry.

The 95% confidence intervals were calculated using the bootstrap results included in:

`Asymmetry_Bootstrap_95CI.csv`

The analysis considered whether the confidence interval included zero.

If the interval includes zero, the observed difference between daytime and nighttime warming cannot be considered statistically distinguishable from zero at the corresponding confidence level.

The bootstrap output also contains:

- Bootstrap standard error.
- Probability of positive asymmetry.
- Bootstrap test probability.
- Statistical asymmetry classification.

### 7.6. Pettitt Change-Point Test

The Pettitt test was used to identify potential change points in annual temperature series.

The analysis was conducted separately for:

- Tmax.
- Tmin.
- DTR.

The detected breakpoint year was used to divide the series into pre-change and post-change segments.

Mean temperature differences were calculated as:

\[
\Delta T=\overline{T}_{post}-\overline{T}_{pre}
\]

The statistical significance of the Pettitt results was evaluated using the reported p values.

### 7.7. Extreme Temperature Indices

Two percentile-based indices were examined.

**TX90p – Warm Days**

The percentage of days when daily maximum temperature exceeds its 90th percentile reference threshold.

**TN90p – Warm Nights**

The percentage of days when daily minimum temperature exceeds its 90th percentile reference threshold.

The reference climatological period is 1991–2020.

These indices were used to examine changes in the frequency of unusually warm daytime and nighttime conditions.

The results are expressed as percentage points per decade.

### 7.8. Tropical Night Indices

Three threshold-based indicators were calculated.

| Index | Definition | Unit |
|---|---|---|
| TR20 | Tmin > 20 °C | Nights/year |
| TR23 | Tmin > 23 °C | Nights/year |
| TR25 | Tmin > 25 °C | Nights/year |

The annual number of threshold-exceedance nights was calculated for each province.

The analysis examined:

- Annual frequency.
- Long-term trend.
- Sen's slope.
- Mann–Kendall significance.
- Peak annual frequency.
- Decadal mean frequency.

### 7.9. Seasonal Trend Analysis

The temperature series were divided into four meteorological seasons.

| Season | Months |
|---|---|
| Winter (DJF) | December–January–February |
| Spring (MAM) | March–April–May |
| Summer (JJA) | June–July–August |
| Autumn (SON) | September–October–November |

For each province and season, Tmax, Tmin, and DTR trends were calculated.

Seasonal warming asymmetry was also examined.

### 7.10. Decadal and Subperiod Comparisons

The study uses different temporal comparisons to investigate the evolution of temperature conditions.

The main subperiods include:

- 1981–1990.
- 1991–2020 reference period.
- 2021–2025.

Decadal tropical night means were also calculated for the 1980s, 1990s, 2000s, 2010s, and 2020–2025.

The final interval contains six years and is therefore interpreted as a partial decade.

---

# 8. Results and Detailed Scientific Interpretation

## 8.1. Long-Term Maximum and Minimum Temperature Trends

The Mann–Kendall and Sen's slope results demonstrate significant increases in both maximum and minimum temperatures in all nine provinces.

### Table 1. Provincial temperature trends

| Province | Tmax Sen (°C/decade) | Tmax p | Tmin Sen (°C/decade) | Tmin p | DTR Sen (°C/decade) | DTR p |
|---|---:|---:|---:|---:|---:|---:|
| Adıyaman | +0.360 | 0.0003 | +0.402 | <0.001 | −0.056 | 0.295 |
| Batman | +0.451 | <0.001 | +0.404 | <0.001 | +0.033 | 0.538 |
| Diyarbakır | +0.461 | <0.001 | +0.400 | <0.001 | +0.055 | 0.440 |
| Gaziantep | +0.443 | <0.001 | +0.412 | <0.001 | +0.050 | 0.406 |
| Kilis | +0.439 | <0.001 | +0.420 | <0.001 | +0.026 | 0.747 |
| Mardin | +0.483 | <0.001 | +0.417 | <0.001 | +0.072 | 0.156 |
| Siirt | +0.444 | <0.001 | +0.441 | <0.001 | −0.024 | 0.564 |
| Şanlıurfa | +0.398 | <0.001 | +0.416 | <0.001 | −0.014 | 0.822 |
| Şırnak | +0.445 | <0.001 | +0.449 | <0.001 | −0.011 | 0.868 |

### 8.1.1. Maximum Temperature

All nine provinces exhibit positive and statistically significant Tmax trends.

The strongest trend occurs in Mardin:

\[
Sen(T_{\max})=+0.483\ ^\circ C/decade
\]

The second-highest trend occurs in Diyarbakır:

\[
Sen(T_{\max})=+0.461\ ^\circ C/decade
\]

The third-highest trend occurs in Batman:

\[
Sen(T_{\max})=+0.451\ ^\circ C/decade
\]

The lowest trend occurs in Adıyaman:

\[
Sen(T_{\max})=+0.360\ ^\circ C/decade
\]

The difference between the highest and lowest provincial Tmax slopes is:

\[
0.483-0.360=0.123\ ^\circ C/decade
\]

This demonstrates that the magnitude of daytime warming differs between provinces, even though all nine exhibit significant positive trends.

### 8.1.2. Minimum Temperature

Minimum temperatures also exhibit statistically significant increasing trends in all nine provinces.

Şırnak records the highest Tmin slope:

\[
Sen(T_{\min})=+0.449\ ^\circ C/decade
\]

Siirt follows with:

\[
Sen(T_{\min})=+0.441\ ^\circ C/decade
\]

Kilis exhibits:

\[
Sen(T_{\min})=+0.420\ ^\circ C/decade
\]

Adıyaman records the lowest Tmin slope:

\[
Sen(T_{\min})=+0.402\ ^\circ C/decade
\]

The results indicate that nighttime warming is a widespread characteristic of the regional temperature record.

### 8.1.3. Diurnal Temperature Range

DTR trends exhibit a different pattern.

Five provinces show positive DTR slopes:

- Batman: +0.033 °C/decade.
- Diyarbakır: +0.055 °C/decade.
- Gaziantep: +0.050 °C/decade.
- Kilis: +0.026 °C/decade.
- Mardin: +0.072 °C/decade.

Four provinces show negative slopes:

- Adıyaman: −0.056 °C/decade.
- Siirt: −0.024 °C/decade.
- Şanlıurfa: −0.014 °C/decade.
- Şırnak: −0.011 °C/decade.

None of these DTR trends is statistically significant at the 0.05 level.

Consequently, the results demonstrate widespread warming without establishing a statistically significant long-term expansion or contraction of DTR in any province.

This is an important distinction between temperature increase and changes in the daily temperature range.

## 8.2. Provincial Mean Temperature Characteristics

### Table 2. Mean temperature characteristics

| Province | Mean Tmax (°C) | Mean Tmin (°C) | Mean Tmean (°C) | Mean DTR (°C) |
|---|---:|---:|---:|---:|
| Adıyaman | 17.207 | 5.004 | 11.106 | 12.202 |
| Batman | 22.638 | 9.917 | 16.278 | 12.721 |
| Diyarbakır | 22.528 | 8.840 | 15.684 | 13.687 |
| Gaziantep | 22.594 | 9.311 | 15.953 | 13.283 |
| Kilis | 24.215 | 11.066 | 17.641 | 13.149 |
| Mardin | 22.600 | 9.004 | 15.802 | 13.596 |
| Siirt | 21.123 | 9.361 | 15.242 | 11.762 |
| Şanlıurfa | 24.693 | 11.168 | 17.930 | 13.525 |
| Şırnak | 20.806 | 9.121 | 14.963 | 11.685 |

Şanlıurfa exhibits the highest mean maximum temperature (24.693 °C) and estimated mean temperature (17.930 °C).

Kilis follows with a mean maximum temperature of 24.215 °C.

Adıyaman has the lowest mean maximum temperature (17.207 °C) and mean minimum temperature (5.004 °C).

Diyarbakır exhibits the highest mean DTR, reaching 13.687 °C.

Şırnak exhibits the lowest mean DTR, with 11.685 °C.

These differences demonstrate the distinct climatological characteristics of the provinces.

### 8.2.1. Absolute Temperature Extremes

The absolute maximum daily Tmax values in the provincial datasets are:

| Province | Absolute Maximum Tmax (°C) |
|---|---:|
| Adıyaman | 39.95 |
| Batman | 45.76 |
| Diyarbakır | 46.18 |
| Gaziantep | 45.98 |
| Kilis | 48.45 |
| Mardin | 45.84 |
| Siirt | 43.99 |
| Şanlıurfa | 48.01 |
| Şırnak | 43.32 |

Kilis records the highest absolute maximum Tmax (48.45 °C), followed by Şanlıurfa (48.01 °C).

The absolute minimum Tmin values are:

| Province | Absolute Minimum Tmin (°C) |
|---|---:|
| Adıyaman | −21.27 |
| Batman | −21.44 |
| Diyarbakır | −21.69 |
| Gaziantep | −13.72 |
| Kilis | −6.33 |
| Mardin | −22.04 |
| Siirt | −23.15 |
| Şanlıurfa | −10.96 |
| Şırnak | −20.97 |

Siirt records the lowest absolute minimum Tmin (−23.15 °C).

These observations illustrate the considerable seasonal thermal range represented in the regional datasets.

## 8.3. Annual Temperature Variability

The coefficient of variation was used to compare the relative interannual variability of maximum and minimum temperatures.

### Table 3. Annual temperature variability

| Province | Tmax CV (%) | Tmin CV (%) | Tmean CV (%) | DTR CV (%) |
|---|---:|---:|---:|---:|
| Adıyaman | 5.500 | 18.569 | 8.193 | 3.725 |
| Batman | 4.314 | 8.759 | 5.542 | 3.157 |
| Diyarbakır | 4.627 | 9.826 | 5.956 | 3.203 |
| Gaziantep | 4.296 | 8.520 | 5.353 | 3.585 |
| Kilis | 3.746 | 6.893 | 4.542 | 3.737 |
| Mardin | 4.368 | 9.318 | 5.637 | 3.142 |
| Siirt | 4.464 | 9.508 | 5.900 | 3.042 |
| Şanlıurfa | 3.730 | 7.234 | 4.674 | 3.242 |
| Şırnak | 4.403 | 9.263 | 5.752 | 3.231 |

Adıyaman exhibits the highest annual Tmin coefficient of variation (18.569%).

This indicates relatively high interannual variability in minimum temperatures compared with the other provinces.

Şanlıurfa exhibits the lowest Tmax coefficient of variation (3.730%), followed closely by Kilis (3.746%).

The results demonstrate that relative variability is not uniform across temperature variables or provinces.

## 8.4. Daytime–Nighttime Warming Asymmetry

The difference between maximum and minimum temperature trends was investigated using the asymmetry indicator:

\[
A=Sen(T_{\min})-Sen(T_{\max})
\]

### Table 4. Warming asymmetry and bootstrap confidence intervals

| Province | A (°C/decade) | 95% CI Lower | 95% CI Upper | Bootstrap SE | Significant |
|---|---:|---:|---:|---:|---|
| Adıyaman | +0.0428 | −0.1282 | +0.1249 | 0.0628 | No |
| Batman | −0.0468 | −0.1070 | +0.1011 | 0.0529 | No |
| Diyarbakır | −0.0605 | −0.1150 | +0.1157 | 0.0580 | No |
| Gaziantep | −0.0304 | −0.1202 | +0.1177 | 0.0583 | No |
| Kilis | −0.0189 | −0.1170 | +0.1177 | 0.0595 | No |
| Mardin | −0.0659 | −0.1162 | +0.1206 | 0.0590 | No |
| Siirt | −0.0031 | −0.0924 | +0.1004 | 0.0491 | No |
| Şanlıurfa | +0.0187 | −0.1230 | +0.1240 | 0.0620 | No |
| Şırnak | +0.0039 | −0.1101 | +0.1166 | 0.0574 | No |

### 8.4.1. Provincial Interpretation

Adıyaman has the highest positive asymmetry estimate:

\[
A=+0.0428\ ^\circ C/decade
\]

This indicates a relatively stronger estimated nighttime warming rate.

Mardin has the most negative estimate:

\[
A=-0.0659\ ^\circ C/decade
\]

This indicates a relatively stronger estimated daytime warming rate.

Diyarbakır also exhibits a negative estimate of −0.0605 °C per decade.

Siirt exhibits an estimate close to zero:

\[
A=-0.0031\ ^\circ C/decade
\]

However, all nine confidence intervals include zero.

Therefore, none of the provinces exhibits statistically established warming asymmetry at the 95% confidence level.

### 8.4.2. Scientific Interpretation

The findings demonstrate that both daytime and nighttime temperatures have increased significantly, but their estimated differences are relatively small compared with the uncertainty of the asymmetry estimates.

This result should not be interpreted as evidence that daytime and nighttime warming are exactly identical.

Rather, the statistical evidence is insufficient to establish a reliable difference between their estimated warming rates.

The distinction is particularly important for scientific interpretation because significant individual trends do not automatically imply a significant difference between those trends.

## 8.5. Extreme Warm-Day and Warm-Night Trends

The TX90p and TN90p indices were used to examine changes in the frequency of unusually warm days and nights.

### Table 5. Provincial extreme temperature trends

| Province | TX90p Mean (%) | TN90p Mean (%) | TX90p Sen (%/decade) | TN90p Sen (%/decade) |
|---|---:|---:|---:|---:|
| Adıyaman | 10.11 | 9.73 | +2.183 | +2.441 |
| Batman | 9.93 | 9.67 | +2.533 | +2.740 |
| Diyarbakır | 9.95 | 10.06 | +2.618 | +2.740 |
| Gaziantep | 10.34 | 9.77 | +2.740 | +2.446 |
| Kilis | 10.00 | 9.81 | +2.386 | +2.568 |
| Mardin | 9.56 | 9.63 | +2.714 | +2.740 |
| Siirt | 9.98 | 9.41 | +2.740 | +2.917 |
| Şanlıurfa | 10.06 | 9.58 | +2.395 | +2.509 |
| Şırnak | 9.63 | 9.39 | +2.791 | +3.381 |

All TX90p and TN90p trends are statistically significant at the 0.05 level.

### 8.5.1. TX90p Results

The strongest TX90p trend occurs in Şırnak:

\[
Sen(TX90p)=+2.791\ percentage\ points/decade
\]

Mardin follows with +2.714 percentage points per decade.

Siirt and Gaziantep each exhibit +2.740 percentage points per decade.

Adıyaman has the lowest TX90p trend (+2.183 percentage points per decade).

### 8.5.2. TN90p Results

The strongest TN90p trend occurs in Şırnak:

\[
Sen(TN90p)=+3.381\ percentage\ points/decade
\]

Siirt follows with +2.917 percentage points per decade.

Batman, Diyarbakır, and Mardin each exhibit substantial increases.

Adıyaman has the lowest TN90p trend (+2.441 percentage points per decade).

### 8.5.3. Daytime and Nighttime Extreme Comparison

The difference between TN90p and TX90p slopes is:

\[
\Delta=Sen(TN90p)-Sen(TX90p)
\]

The results show:

- Positive differences in eight provinces.
- A negative difference in Gaziantep.
- The largest positive difference in Şırnak (+0.590 percentage points per decade).
- The largest negative difference in Gaziantep (−0.294 percentage points per decade).

This comparison indicates that the estimated increase in extreme warm nights is greater than the increase in extreme warm days in most provinces.

However, the difference between the two extreme-index slopes should not be interpreted as statistically significant without a separate uncertainty assessment.

## 8.6. Subperiod Comparison of Extreme Temperatures

The TX90p and TN90p indices were also compared across three periods.

### Table 6. TX90p and TN90p subperiod comparison

| Province | TX90p 1981–90 | TN90p 1981–90 | TX90p 2021–25 | TN90p 2021–25 |
|---|---:|---:|---:|---:|
| Adıyaman | 7.23 | 5.72 | 20.87 | 17.90 |
| Batman | 6.30 | 5.20 | 23.17 | 21.08 |
| Diyarbakır | 6.27 | 6.82 | 22.62 | 22.23 |
| Gaziantep | 6.27 | 5.94 | 24.42 | 20.26 |
| Kilis | 6.08 | 5.56 | 20.98 | 21.08 |
| Mardin | 5.34 | 5.50 | 21.03 | 21.08 |
| Siirt | 6.02 | 4.57 | 23.22 | 20.20 |
| Şanlıurfa | 6.46 | 5.48 | 22.18 | 18.83 |
| Şırnak | 4.90 | 4.03 | 20.92 | 20.42 |

The comparison demonstrates substantial increases in both warm-day and warm-night frequencies between the early and final study periods.

The most pronounced TX90p value during 2021–2025 occurs in Gaziantep (24.42%).

Batman, Siirt, and Diyarbakır also exhibit high TX90p values.

The highest TN90p value during 2021–2025 occurs in Diyarbakır (22.23%), followed by Batman (21.08%), Kilis (21.08%), and Mardin (21.08%).

These values show that extreme warm conditions have become considerably more frequent relative to the early study period.

The 2021–2025 interval contains five years, so it should be interpreted as a short subperiod rather than a climatological normal.

## 8.7. Tropical Night Frequency: TR20

TR20 represents the number of days per year when minimum temperature exceeds 20 °C.

### Table 7. TR20 statistics and trends

| Province | Mean Nights/Year | Peak Count | Peak Year | Sen (Nights/Decade) | Kendall Tau |
|---|---:|---:|---:|---:|---:|
| Adıyaman | 4.47 | 13 | 2020, 2023 | +1.91 | 0.4479 |
| Batman | 68.09 | 94 | 2024 | +8.30 | 0.5928 |
| Diyarbakır | 57.69 | 91 | 2024 | +9.02 | 0.6074 |
| Gaziantep | 40.80 | 92 | 2024 | +11.43 | 0.5920 |
| Kilis | 56.00 | 106 | 2024 | +12.77 | 0.6809 |
| Mardin | 53.16 | 90 | 2024 | +9.08 | 0.6341 |
| Siirt | 60.13 | 87 | 2024 | +9.13 | 0.6110 |
| Şanlıurfa | 79.64 | 110 | 2024 | +8.71 | 0.5529 |
| Şırnak | 57.44 | 92 | 2024 | +10.64 | 0.6511 |

All TR20 trends are statistically significant at the 0.05 level.

### 8.7.1. Highest Annual Frequency

Şanlıurfa has the highest average TR20 frequency:

\[
79.64\ nights/year
\]

Its maximum annual frequency reaches 110 nights in 2024.

Kilis records the highest estimated trend:

\[
+12.77\ nights/decade
\]

Gaziantep follows with +11.43 nights per decade.

Şırnak also exhibits a substantial increase of +10.64 nights per decade.

### 8.7.2. Regional Interpretation

The results demonstrate that the increase in tropical nights is not restricted to the provinces with the highest average temperatures.

For example, Kilis exhibits the strongest TR20 trend, while Şanlıurfa maintains the highest mean annual frequency.

This distinction shows that the magnitude of an existing tropical night burden and the rate at which it is increasing are different characteristics.

## 8.8. Tropical Night Frequency: TR23

TR23 represents the number of nights when minimum temperature exceeds 23 °C.

### Table 8. TR23 statistics and trends

| Province | Mean Nights/Year | Peak Count | Peak Year | Sen (Nights/Decade) |
|---|---:|---:|---:|---:|
| Adıyaman | 0.36 | 5 | 2023 | 0.00 |
| Batman | 30.31 | 69 | 2024 | +8.82 |
| Diyarbakır | 19.71 | 52 | 2024 | +6.83 |
| Gaziantep | 6.51 | 36 | 2024 | +2.35 |
| Kilis | 6.91 | 48 | 2024 | +2.74 |
| Mardin | 15.38 | 48 | 2024 | +5.61 |
| Siirt | 22.36 | 52 | 2024 | +7.78 |
| Şanlıurfa | 36.44 | 84 | 2024 | +9.85 |
| Şırnak | 17.80 | 46 | 2024 | +6.73 |

The strongest TR23 increase occurs in Şanlıurfa:

\[
+9.85\ nights/decade
\]

Batman follows with +8.82 nights per decade.

Siirt exhibits +7.78 nights per decade.

Adıyaman has a very low mean frequency, with 0.36 nights annually, and a Sen slope of zero.

The zero slope does not mean that TR23 events never occur. The series contains occasional events, including five nights in 2023.

## 8.9. Tropical Night Frequency: TR25

TR25 represents nights when minimum temperature exceeds 25 °C.

### Table 9. TR25 statistics and trends

| Province | Mean Nights/Year | Peak Count | Peak Year | Sen (Nights/Decade) |
|---|---:|---:|---:|---:|
| Adıyaman | 0.00 | 0 | No events | 0.00 |
| Batman | 8.84 | 32 | 2025 | +3.87 |
| Diyarbakır | 3.64 | 21 | 2025 | +1.64 |
| Gaziantep | 1.18 | 8 | 2025 | 0.00 |
| Kilis | 1.11 | 6 | 1998, 2020 | 0.00 |
| Mardin | 2.82 | 19 | 2025 | +1.11 |
| Siirt | 5.62 | 23 | 2025 | +2.42 |
| Şanlıurfa | 12.96 | 47 | 2024 | +5.00 |
| Şırnak | 3.13 | 20 | 2025 | +1.43 |

Şanlıurfa exhibits the highest mean TR25 frequency:

\[
12.96\ nights/year
\]

It also exhibits the strongest increasing trend:

\[
+5.00\ nights/decade
\]

Batman follows with +3.87 nights per decade.

Siirt exhibits +2.42 nights per decade.

Adıyaman has no recorded TR25 events during the study period.

Gaziantep and Kilis have zero Sen slopes despite occasional threshold exceedances.

For Kilis, the maximum annual TR25 count is six nights, recorded in 1998 and 2020.

These results illustrate the strong provincial differences in the occurrence of very warm nights.

## 8.10. Decadal Evolution of Tropical Nights

The decadal means demonstrate the temporal evolution of tropical night frequencies.

### Table 10. Decadal mean TR20 frequency

| Province | 1980s | 1990s | 2000s | 2010s | 2020–2025 |
|---|---:|---:|---:|---:|---:|
| Adıyaman | 1.56 | 2.60 | 4.30 | 5.50 | 10.50 |
| Batman | 54.89 | 63.10 | 64.30 | 79.00 | 84.33 |
| Diyarbakır | 43.56 | 49.60 | 55.40 | 70.10 | 75.50 |
| Gaziantep | 25.56 | 29.90 | 37.80 | 52.40 | 67.50 |
| Kilis | 30.89 | 46.40 | 59.20 | 69.90 | 81.17 |
| Mardin | 37.11 | 46.50 | 50.60 | 65.00 | 72.83 |
| Siirt | 45.78 | 52.20 | 59.30 | 72.00 | 76.50 |
| Şanlıurfa | 63.44 | 76.10 | 79.30 | 88.60 | 95.50 |
| Şırnak | 39.78 | 48.40 | 57.80 | 69.90 | 77.67 |

The decadal comparison shows an overall increase in TR20 frequency across all nine provinces.

The strongest absolute TR20 burden is observed in Şanlıurfa.

The most pronounced early-to-late increase is evident in Kilis and Gaziantep.

The 2020–2025 interval is a six-year partial decade. Its values should not be directly interpreted as equivalent to the complete ten-year periods.

### 8.10.1. Decadal TR23 and TR25 Changes

The decadal comparison also reveals increases in more restrictive tropical night thresholds.

For Şanlıurfa:

- TR23 increases from 22.22 nights in the 1980s to 59.00 nights in 2020–2025.
- TR25 increases from 6.78 nights in the 1980s to 29.17 nights in 2020–2025.

For Batman:

- TR23 increases from 16.22 to 50.67 nights.
- TR25 increases from 2.56 to 19.83 nights.

For Diyarbakır:

- TR23 increases from 9.22 to 36.50 nights.
- TR25 increases from 0.67 to 12.17 nights.

These comparisons demonstrate that the increase is not limited to nights just above 20 °C. More restrictive nighttime temperature thresholds also show substantial changes in several provinces.

## 8.11. Annual Tropical Night Records

The year 2024 is particularly important in the TR20 records.

### Table 11. Maximum annual TR20 frequencies

| Province | Maximum TR20 | Year |
|---|---:|---:|
| Şanlıurfa | 110 | 2024 |
| Kilis | 106 | 2024 |
| Batman | 94 | 2024 |
| Gaziantep | 92 | 2024 |
| Şırnak | 92 | 2024 |
| Diyarbakır | 91 | 2024 |
| Mardin | 90 | 2024 |
| Siirt | 87 | 2024 |
| Adıyaman | 13 | 2020, 2023 |

For TR23, the highest annual count is 84 nights in Şanlıurfa in 2024.

For TR25, the highest annual count is 47 nights in Şanlıurfa in 2024.

The concentration of provincial TR20 maxima in 2024 is a notable feature of the dataset.

However, a single extreme year should not be used as the sole basis for explaining the long-term warming process. The trend results provide the broader temporal context.

## 8.12. Pettitt Change-Point Analysis

The Pettitt test was used to identify potential structural changes in annual temperature series.

### Table 12. Provincial change-point years

| Province | Tmax Breakpoint | Tmin Breakpoint | DTR Breakpoint |
|---|---:|---:|---:|
| Adıyaman | 2005 | 2005 | 1994 |
| Batman | 2013 | 2005 | 1988 |
| Diyarbakır | 2004 | 2005 | 2020 |
| Gaziantep | 2005 | 2006 | 2020 |
| Kilis | 2005 | 2006 | 2019 |
| Mardin | 2004 | 2005 | 1997 |
| Siirt | 2013 | 2005 | 2002 |
| Şanlıurfa | 2005 | 2005 | 2008 |
| Şırnak | 1997 | 2004 | 2008 |

### 8.12.1. Maximum Temperature Change Points

The Tmax change points are concentrated primarily around 2004–2005.

The exceptions are:

- Batman: 2013.
- Siirt: 2013.
- Şırnak: 1997.

All reported Tmax Pettitt p values are below 0.01.

This indicates statistically significant evidence of a change point in each provincial Tmax series under the applied test.

### 8.12.2. Minimum Temperature Change Points

Minimum temperature change points are more concentrated.

Most provinces exhibit change points between 2004 and 2006.

Şırnak exhibits a breakpoint in 2004.

Batman, Diyarbakır, Siirt, and Şanlıurfa exhibit a breakpoint in 2005 or a closely related period.

All reported Tmin Pettitt p values are below 0.001.

### 8.12.3. DTR Change Points

DTR breakpoints vary more widely, from 1988 to 2020.

However, none of the reported DTR Pettitt p values is statistically significant at the 0.05 level.

The estimated breakpoint years therefore indicate the locations of the strongest detected distributional changes, but do not establish statistically significant DTR regime shifts.

This is consistent with the non-significant Mann–Kendall DTR results.

## 8.13. Pre-Change and Post-Change Temperature Differences

The mean temperature values before and after the detected change points were compared.

### Table 13. Mean temperature differences

| Province | Tmax Pre (°C) | Tmax Post (°C) | Difference | Tmin Pre (°C) | Tmin Post (°C) | Difference |
|---|---:|---:|---:|---:|---:|---:|
| Adıyaman | 16.774 | 17.748 | +0.973 | 4.537 | 5.590 | +1.053 |
| Batman | 22.282 | 23.619 | +1.337 | 9.436 | 10.520 | +1.084 |
| Diyarbakır | 21.990 | 23.143 | +1.153 | 8.359 | 9.443 | +1.084 |
| Gaziantep | 22.103 | 23.210 | +1.107 | 8.868 | 9.918 | +1.051 |
| Kilis | 23.755 | 24.791 | +1.035 | 10.639 | 11.652 | +1.013 |
| Mardin | 22.062 | 23.216 | +1.154 | 8.541 | 9.583 | +1.043 |
| Siirt | 20.774 | 22.085 | +1.312 | 8.845 | 10.007 | +1.162 |
| Şanlıurfa | 24.262 | 25.232 | +0.970 | 10.706 | 11.745 | +1.039 |
| Şırnak | 20.100 | 21.235 | +1.136 | 8.581 | 9.738 | +1.156 |

The largest Tmax mean shift occurs in Batman:

\[
\Delta T_{\max}=+1.337^\circ C
\]

Siirt follows with +1.312 °C.

The largest Tmin mean shift occurs in Siirt:

\[
\Delta T_{\min}=+1.162^\circ C
\]

Şırnak follows with +1.156 °C.

All nine provinces exhibit positive pre/post mean differences in both Tmax and Tmin.

These results provide an additional perspective on the magnitude of the temperature changes associated with the detected breakpoints.

The pre/post differences are descriptive comparisons and should not be interpreted as independent estimates of causal climate-change effects.

## 8.14. Seasonal Temperature Trends

Seasonal analysis provides important information about when warming is most pronounced.

### Table 14. Regional mean seasonal Sen slopes

| Season | Tmax (°C/decade) | Tmin (°C/decade) | DTR (°C/decade) | Mean Asymmetry |
|---|---:|---:|---:|---:|
| Winter (DJF) | +0.415 | +0.234 | +0.187 | −0.181 |
| Spring (MAM) | +0.397 | +0.379 | +0.014 | −0.018 |
| Summer (JJA) | +0.515 | +0.625 | −0.090 | +0.110 |
| Autumn (SON) | +0.469 | +0.501 | −0.013 | +0.032 |

### 8.14.1. Winter

The regional mean winter Tmax trend is +0.415 °C per decade.

The corresponding Tmin trend is +0.234 °C per decade.

This indicates a stronger estimated daytime warming rate during winter.

Eight of the nine provinces exhibit statistically significant winter Tmax trends, while two exhibit statistically significant winter Tmin trends.

### 8.14.2. Spring

Spring exhibits relatively similar maximum and minimum temperature trends.

The regional mean Tmax slope is +0.397 °C per decade.

The regional mean Tmin slope is +0.379 °C per decade.

Seven provinces exhibit significant Tmax trends, whereas all nine exhibit significant Tmin trends.

### 8.14.3. Summer

Summer demonstrates the most important seasonal contrast.

The regional mean Tmin trend reaches:

\[
+0.625^\circ C/decade
\]

The regional mean Tmax trend reaches:

\[
+0.515^\circ C/decade
\]

The estimated minimum temperature warming rate is therefore approximately 0.110 °C per decade greater than the maximum temperature warming rate.

All nine provinces exhibit statistically significant summer Tmax and Tmin trends.

All nine provinces are classified as nocturnal-dominant in the seasonal asymmetry output.

This result is particularly important because it indicates that nighttime warming is relatively pronounced during the warmest season.

### 8.14.4. Autumn

Autumn also exhibits stronger regional minimum temperature warming.

The regional mean Tmax slope is +0.469 °C per decade.

The regional mean Tmin slope is +0.501 °C per decade.

All nine provinces exhibit statistically significant autumn Tmax and Tmin trends.

The seasonal results demonstrate that the relative magnitude of daytime and nighttime warming varies considerably throughout the year.

## 8.15. Provincial Seasonal Trend Results

The following tables provide the individual provincial Sen slopes for maximum and minimum temperatures.

### Table 15. Winter trends (DJF)

| Province | Tmax Sen | Tmin Sen | DTR Sen |
|---|---:|---:|---:|
| Adıyaman | +0.2303 | +0.1419 | +0.0840 |
| Batman | +0.5038 | +0.2524 | +0.2389 |
| Diyarbakır | +0.4074 | +0.2666 | +0.2173 |
| Gaziantep | +0.3455 | +0.1645 | +0.1756 |
| Kilis | +0.3779 | +0.2331 | +0.1839 |
| Mardin | +0.4907 | +0.2212 | +0.2864 |
| Siirt | +0.5237 | +0.3057 | +0.1724 |
| Şanlıurfa | +0.3896 | +0.2372 | +0.1396 |
| Şırnak | +0.4651 | +0.2825 | +0.1811 |

All slopes are expressed in °C per decade.

Siirt exhibits the strongest winter Tmax trend (+0.5237 °C per decade).

Mardin exhibits the strongest winter DTR trend (+0.2864 °C per decade).

### Table 16. Spring trends (MAM)

| Province | Tmax Sen | Tmin Sen | DTR Sen |
|---|---:|---:|---:|
| Adıyaman | +0.2864 | +0.3561 | −0.0525 |
| Batman | +0.4134 | +0.3540 | +0.0404 |
| Diyarbakır | +0.4168 | +0.3781 | +0.0684 |
| Gaziantep | +0.4532 | +0.3724 | +0.0553 |
| Kilis | +0.5044 | +0.4085 | +0.0701 |
| Mardin | +0.4666 | +0.3597 | +0.1286 |
| Siirt | +0.3342 | +0.4150 | −0.0593 |
| Şanlıurfa | +0.3117 | +0.3463 | −0.0740 |
| Şırnak | +0.3873 | +0.4212 | −0.0475 |

Kilis exhibits the strongest spring Tmax trend (+0.5044 °C per decade).

Şırnak exhibits the strongest spring Tmin trend (+0.4212 °C per decade).

Siirt also exhibits relatively strong spring nighttime warming (+0.4150 °C per decade).

### Table 17. Summer trends (JJA)

| Province | Tmax Sen | Tmin Sen | DTR Sen |
|---|---:|---:|---:|
| Adıyaman | +0.5207 | +0.6788 | −0.1472 |
| Batman | +0.5136 | +0.6271 | −0.0901 |
| Diyarbakır | +0.5265 | +0.6122 | −0.0582 |
| Gaziantep | +0.5354 | +0.6016 | −0.0275 |
| Kilis | +0.5019 | +0.5559 | −0.0851 |
| Mardin | +0.5043 | +0.6212 | −0.0900 |
| Siirt | +0.5215 | +0.6689 | −0.1146 |
| Şanlıurfa | +0.4868 | +0.6121 | −0.0954 |
| Şırnak | +0.5210 | +0.6443 | −0.1036 |

Summer is characterized by stronger Tmin than Tmax warming in all nine provinces.

Adıyaman exhibits the strongest summer Tmin trend (+0.6788 °C per decade).

Siirt follows with +0.6689 °C per decade.

The negative DTR slopes in all nine provinces are consistent with the relatively stronger estimated nighttime warming during summer.

The DTR trend is statistically significant in Adıyaman, Batman, Mardin, Siirt, and Şırnak, but not in Diyarbakır, Gaziantep, Kilis, or Şanlıurfa.

### Table 18. Autumn trends (SON)

| Province | Tmax Sen | Tmin Sen | DTR Sen |
|---|---:|---:|---:|
| Adıyaman | +0.4471 | +0.4509 | −0.0085 |
| Batman | +0.4880 | +0.5050 | −0.0048 |
| Diyarbakır | +0.4686 | +0.5183 | −0.0043 |
| Gaziantep | +0.4347 | +0.4910 | −0.0212 |
| Kilis | +0.4551 | +0.5200 | −0.0383 |
| Mardin | +0.4851 | +0.4731 | +0.0218 |
| Siirt | +0.5030 | +0.5184 | −0.0151 |
| Şanlıurfa | +0.4601 | +0.5020 | −0.0245 |
| Şırnak | +0.4775 | +0.5298 | −0.0212 |

Şırnak exhibits the strongest autumn Tmin trend (+0.5298 °C per decade).

Siirt and Diyarbakır also demonstrate substantial autumn nighttime warming.

All nine provinces exhibit statistically significant autumn Tmax and Tmin trends.

## 8.16. Integrated Provincial Assessment

The combined statistical results identify different provincial characteristics.

| Province | Main Statistical Characteristics |
|---|---|
| Adıyaman | Lowest Tmax trend (+0.360 °C/decade), highest Tmin CV (18.569%), positive asymmetry estimate, no TR25 events |
| Batman | Strong Tmax warming (+0.451 °C/decade), TR23 trend of +8.82 nights/decade, TR25 trend of +3.87 nights/decade |
| Diyarbakır | Tmax trend of +0.461 °C/decade, highest mean DTR (13.687 °C), strong TR20 increase |
| Gaziantep | TX90p trend of +2.740 percentage points/decade, TR20 increase of +11.43 nights/decade |
| Kilis | Highest TR20 trend (+12.77 nights/decade), high mean Tmax (24.215 °C), high absolute Tmax (48.45 °C) |
| Mardin | Highest Tmax trend (+0.483 °C/decade), strong summer warming, significant maximum and minimum temperature change points |
| Siirt | High Tmin trend (+0.441 °C/decade), strong summer Tmin warming (+0.6689 °C/decade), lowest absolute Tmin (−23.15 °C) |
| Şanlıurfa | Highest mean Tmax (24.693 °C), highest mean TR20 (79.64 nights/year), highest TR25 trend (+5.00 nights/decade) |
| Şırnak | Highest Tmin trend (+0.449 °C/decade), highest TN90p trend (+3.381 percentage points/decade), strong seasonal nighttime warming |

The integrated comparison demonstrates that different provinces dominate different dimensions of regional warming.

Mardin is particularly important in terms of maximum temperature trends.

Şırnak stands out in minimum temperature warming and extreme warm-night trends.

Kilis exhibits the strongest TR20 increase.

Şanlıurfa has the highest mean frequency of tropical nights and the highest TR25 trend.

These findings demonstrate that regional warming should not be represented by a single provincial ranking.

---

# 9. Complete Figure Collection

All 29 PNG figures generated during the analysis are included below.

The figures are organized according to their analytical themes.

## 9.1. Overall Temperature Trends and DTR

### Figure 1. Provincial Temperature and DTR Summary

![Provincial temperature and DTR summary](01_province_temperature_dtr_summary.png)

### Figure 2. Ranked Warming and DTR Comparison

![Ranked warming and DTR comparison](02_ranked_warming_and_dtr_panel.png)

### Figure 3. Interannual Variability and DTR Coefficient of Variation

![Interannual variability and CV](03_interannual_variability_cv_dtr.png)

### Figure 4. Annual DTR Trajectories

![Annual DTR trajectories](04_annual_dtr_trajectories.png)

### Figure 5. Pre-Change and Post-Change Mean Temperature Shifts

![Pre and post mean shifts](02_pre_post_mean_shifts.png)

## 9.2. Daytime–Nighttime Warming Asymmetry

### Figure 6. Warming Asymmetry by Province

![Warming asymmetry by province](01_warming_asymmetry_by_province.png)

### Figure 7. Bootstrap 95% Confidence Intervals

![Bootstrap asymmetry confidence intervals](01_asymmetry_forest_95CI.png)

### Figure 8. Warming Asymmetry Using the 1991–2020 Reference Period

![Warming asymmetry reference period](01_warming_asymmetry_1991_2020ref.png)

### Figure 9. Comparison of Tmax and Tmin Sen Slopes

![Tmax Tmin Sen slope comparison](02_sen_tmax_vs_tmin_1to1.png)

### Figure 10. Bootstrap Distributions of Warming Asymmetry

![Bootstrap distributions](03_asymmetry_bootstrap_distributions.png)

## 9.3. Extreme Temperature Indices

### Figure 11. Annual TX90p and TN90p Variations

![Annual TX90p TN90p](01_tx90p_tn90p_annual_facets.png)

### Figure 12. Sen's Slopes of TX90p and TN90p

![TX90p TN90p Sen slopes](02_tx90p_tn90p_sen_slopes.png)

### Figure 13. Comparison of Extreme Warm-Day and Warm-Night Trends

![Extreme trends comparison](03_extreme_tn90p_vs_tx90p_trends.png)

### Figure 14. Extreme Temperature Trend Asymmetry

![Extreme trend asymmetry](03_extreme_trend_asymmetry_delta.png)

## 9.4. Tropical Night Analysis

### Figure 15. Annual Tropical Night Frequencies

![Annual tropical nights](01_tropical_nights_annual_facets.png)

### Figure 16. Decadal TR20, TR23, and TR25 Heatmap

![Decadal tropical night heatmap](02_decadal_heatmap_tr20_tr23_tr25.png)

### Figure 17. Provincial Tropical Night Distributions

![Tropical night provincial distributions](03_tropical_nights_facets.png)

### Figure 18. Sen's Slopes of Tropical Night Indices

![Tropical night Sen slopes](03_sen_slopes_tropical_nights.png)

### Figure 19. Seasonal Distribution of Tropical Nights

![Seasonal tropical night distribution](04_seasonal_share_tropical_nights.png)

## 9.5. Seasonal Temperature Analysis

### Figure 20. Seasonal Temperature Trend Heatmaps

![Seasonal trend heatmaps](01_seasonal_trends_heatmaps.png)

### Figure 21. Seasonal Warming Asymmetry Heatmap

![Seasonal warming asymmetry](02_seasonal_asymmetry_heatmap.png)

### Figure 22. Additional Seasonal Asymmetry Assessment

![Seasonal asymmetry assessment](02_seasonal_asymmetry_heatmap21.png)

### Figure 23. Additional Seasonal Asymmetry Comparison

![Seasonal asymmetry comparison](02_seasonal_asymmetry_heatmap72.png)

### Figure 24. Seasonal Temperature and DTR Heatmap

![Seasonal temperature and DTR](02_seasonal_temperature_dtr_heatmap.png)

### Figure 25. Regional Seasonal Trend Comparison

![Regional seasonal trends](03_regional_seasonal_trends_bar.png)

## 9.6. Change-Point Analysis

### Figure 26. Pettitt Change-Point Timeline

![Pettitt change-point timeline](01_pettitt_breakpoints_timeline.png)

### Figure 27. DTR Change-Point Regimes

![DTR change-point regimes](03_pettitt_dtr_regimes_facets.png)

### Figure 28. Provincial Breakpoint Alignment Matrix

![Breakpoint alignment matrix](03_breakpoint_alignment_matrix.png)

## 9.7. Integrated Provincial Comparison

### Figure 29. Master Interprovincial Comparison Heatmap

![Master interprovincial comparison](01_interprovincial_master_heatmap.png)

---

# 10. Data Files and Statistical Outputs

The repository contains the original provincial daily datasets, combined datasets, processed statistical results, and Excel workbooks.

## 10.1. Main Statistical CSV Files

| File | Description |
|---|---|
| `Master_Comparison_Matrix.csv` | Integrated comparison of all provinces and major indicators |
| `MK_Sen_Summary.csv` | Mann–Kendall and Sen's slope results |
| `Asymmetry_Bootstrap_95CI.csv` | Warming asymmetry and bootstrap confidence intervals |
| `TX90p_TN90p_Trends.csv` | Extreme warm-day and warm-night trends |
| `Annual_Counts.csv` | Annual TR20, TR23, and TR25 frequencies |
| `Annual_Series_1981_2025.csv` | Annual temperature series |
| `Annual_TX90p_TN90p.csv` | Annual extreme temperature indices |
| `Pettitt_Summary_Wide.csv` | Provincial Pettitt summary |
| `Pettitt_Detailed_Long.csv` | Detailed change-point results |
| `Breakpoints_Comparison.csv` | Comparison of breakpoint years |
| `Breakpoint_Frequency.csv` | Frequency of detected breakpoint years |
| `Decadal_Means.csv` | Decadal tropical night means |
| `Interannual_Variability.csv` | Interannual variability statistics |
| `Province_Overall_Summary.csv` | Provincial descriptive statistics |
| `Peak_Years.csv` | Peak annual tropical night observations |
| `Subperiod_Comparison.csv` | Comparison of selected temporal periods |
| `Seasonal_Annual_Series.csv` | Seasonal annual temperature series |
| `Seasonal_Trends_Province.csv` | Province-level seasonal trend results |
| `Seasonal_Means_Summary.csv` | Seasonal mean statistics |
| `Seasonal_Distribution.csv` | Seasonal distribution results |
| `Regional_Season_Summary.csv` | Regional seasonal trend summary |
| `Thresholds_1991_2020.csv` | Reference-period percentile thresholds |
| `Regime_Segments.csv` | Pre-change and post-change segments |
| `Top_Rankings_Summary.csv` | Provincial rankings |
| `Z_Score_Profiles.csv` | Standardized provincial trend profiles |

## 10.2. Original and Combined Daily Data

The following datasets are available:

- `nasa_power_Adiyaman_1981_2025.csv`
- `nasa_power_Batman_1981_2025.csv`
- `nasa_power_Diyarbakir_1981_2025.csv`
- `nasa_power_Gaziantep_1981_2025.csv`
- `nasa_power_Kilis_1981_2025.csv`
- `nasa_power_Mardin_1981_2025.csv`
- `nasa_power_Sanliurfa_1981_2025.csv`
- `nasa_power_Siirt_1981_2025.csv`
- `nasa_power_Sirnak_1981_2025.csv`
- `NASA_POWER_SE_Turkiye_1981_2025_daily.csv`

## 10.3. Excel Workbooks

| Workbook | Main Content |
|---|---|
| `Stage2_QC_Report_1981_2025.xlsx` | Quality control and data inspection |
| `Stage3_Descriptive_Statistics_SE_Turkiye_1981_2025.xlsx` | Descriptive statistics |
| `Stage4_Asymmetry_Trends_20261224_052800.xlsx` | Temperature trends and asymmetry |
| `Stage5_Pettitt_Changepoint_20261224_053005.xlsx` | Change-point analysis |
| `Stage6_Warming_Asymmetry_CI_20261224_053125.xlsx` | Bootstrap asymmetry analysis |
| `Stage7_TX90p_TN90p_Extremes_20261224_053258.xlsx` | Extreme temperature indices |
| `Stage8_Tropical_Nights_20261224_053452.xlsx` | Tropical night analysis |
| `Stage9_Seasonal_Analysis_20261224_053610.xlsx` | Seasonal analysis |
| `Stage10_Interprovincial_Comparison_20261224_053735.xlsx` | Provincial comparison |
| `SE_Turkiye_DTR_Asymmetry_1991_2020ref.xlsx` | Reference-period analysis |

---

# 11. Principal Scientific Findings

The integrated results reveal several important characteristics of regional climate change.

### 11.1. Warming is statistically significant across all nine provinces

Both Tmax and Tmin have increased significantly during 1981–2025.

The regional warming signal is therefore not restricted to one or two provinces.

### 11.2. Maximum and minimum temperature trends exhibit provincial differences

Mardin has the strongest Tmax trend (+0.483 °C per decade), whereas Şırnak has the strongest Tmin trend (+0.449 °C per decade).

This indicates that the geographical distribution of maximum and minimum temperature trends is not identical.

### 11.3. DTR does not exhibit a significant long-term trend

Although the estimated DTR slopes differ in direction, none is statistically significant at the provincial level.

The observed warming should therefore not automatically be interpreted as a statistically established contraction or expansion of the daily temperature range.

### 11.4. Warming asymmetry is statistically uncertain

The asymmetry estimates indicate different directions among provinces.

However, all nine bootstrap confidence intervals include zero.

The evidence therefore supports widespread warming but does not establish a statistically significant dominance of daytime or nighttime warming across the complete study period.

### 11.5. Extreme warm-day and warm-night frequencies have increased

All nine provinces exhibit significant positive TX90p and TN90p trends.

The strongest TN90p increase occurs in Şırnak (+3.381 percentage points per decade).

### 11.6. Tropical nights have increased considerably

The TR20 trends range from +1.91 to +12.77 nights per decade.

Kilis has the strongest TR20 trend, whereas Şanlıurfa has the highest mean annual TR20 frequency.

### 11.7. Nighttime warming is particularly pronounced in summer

The regional mean summer Tmin trend (+0.625 °C per decade) exceeds the Tmax trend (+0.515 °C per decade).

All nine provinces exhibit significant summer warming in both maximum and minimum temperatures.

### 11.8. Temperature change points are concentrated around the mid-2000s

The majority of maximum and minimum temperature breakpoints occur between 2004 and 2006.

All reported Tmax and Tmin Pettitt tests are statistically significant at the 0.05 level.

### 11.9. Provincial climate characteristics are heterogeneous

The provinces differ in their average thermal conditions, warming trends, extreme temperature frequencies, tropical night counts, and seasonal responses.

This reinforces the importance of province-level climate assessments.

---

# 12. Discussion

The findings provide a multidimensional perspective on temperature changes in Southeastern Türkiye.

The significant increases in both maximum and minimum temperatures demonstrate that the regional thermal environment has changed substantially over the 45-year study period.

However, the relationship between daytime and nighttime warming is more complex.

Although some provinces exhibit relatively stronger estimated nighttime warming, others exhibit relatively stronger daytime warming. The bootstrap confidence intervals show that these differences are not statistically distinguishable from zero at the 95% confidence level.

This result highlights the importance of separating the statistical significance of individual temperature trends from the significance of the difference between those trends.

The extreme temperature indices provide another important dimension.

The significant increases in TX90p and TN90p indicate that unusually warm conditions have become more frequent during both daytime and nighttime periods.

The increase in tropical night frequency is particularly relevant for understanding changes in nighttime thermal environments.

The TR20 results indicate substantial increases across all nine provinces, while TR23 and TR25 reveal more pronounced differences between the provinces.

Şanlıurfa is particularly important in terms of the frequency of tropical nights. Its high annual mean TR20 frequency and strong TR25 trend demonstrate the importance of nighttime thermal conditions in the province.

Kilis, on the other hand, exhibits the strongest TR20 trend. This distinction demonstrates that the province with the highest average nighttime heat burden is not necessarily the province with the fastest increase.

Seasonal analysis provides additional insight.

Summer is characterized by stronger estimated Tmin warming than Tmax warming in all nine provinces.

This result is consistent with the negative summer DTR slopes and the regional mean summer asymmetry estimate.

The change-point results provide further evidence of structural changes in maximum and minimum temperature series.

Nevertheless, the absence of statistically significant DTR change points indicates that changes in the daily temperature range are more heterogeneous than the general warming behavior of maximum and minimum temperatures.

Overall, the results demonstrate that regional warming should be assessed through multiple indicators, including mean temperature, maximum temperature, minimum temperature, extreme temperature indices, and nighttime heat frequency.

---

# 13. Environmental and Climatological Implications

The observed changes may have implications for several environmental systems.

### 13.1. Human Thermal Comfort

Increasing minimum temperatures and tropical night frequencies may reduce nighttime cooling opportunities.

This is relevant to studies of human thermal comfort and nighttime heat exposure.

### 13.2. Agricultural Systems

Changes in minimum and maximum temperatures may influence crop development, growing-season conditions, and agricultural thermal stress.

However, the present study does not directly quantify crop yields or agricultural damage.

### 13.3. Ecosystem Processes

Changes in nighttime temperature conditions may influence ecological processes, plant respiration, and seasonal biological activity.

Further ecological data would be required to quantify these effects.

### 13.4. Environmental Planning

The provincial differences in warming trends and tropical night frequencies may provide useful information for regional climate adaptation assessments.

### 13.5. Regional Climate Vulnerability

The combination of increasing extreme temperatures and tropical night frequencies indicates that future vulnerability assessments should consider both daytime and nighttime thermal conditions.

---

# 14. Methodological Limitations

Several limitations should be considered when interpreting the findings.

**Gridded meteorological data:** NASA POWER provides gridded estimates. The values are not equivalent to direct observations from individual meteorological stations.

**Spatial representation:** The provincial datasets represent the selected grid-cell locations rather than the complete spatial variability of each province.

**Trend-test dependence:** Climate time series may exhibit serial autocorrelation. This can influence the significance of trend tests. Further sensitivity analyses using autocorrelation-adjusted procedures may strengthen future work.

**Reference-period dependence:** TX90p and TN90p results depend on the 1991–2020 reference period and the percentile calculation procedure.

**Partial final decade:** The 2020–2025 interval contains six years and should not be treated as a complete decade.

**Warming asymmetry:** The estimated differences between Tmax and Tmin trends are not statistically significant according to the reported bootstrap confidence intervals.

**Threshold indicators:** TR20, TR23, and TR25 describe the frequency of nights exceeding fixed thresholds. Their interpretation should consider the climatological characteristics of each province.

**Causal attribution:** The study identifies temporal changes and statistical relationships. It does not independently attribute individual changes to specific physical drivers.

**Environmental impacts:** Potential agricultural, ecological, and human-health implications are discussed as areas of relevance rather than as directly measured outcomes.

---

# 15. Future Research Directions

The results provide a foundation for further research on regional climate variability and change.

Potential extensions include:

1. Validation against meteorological station observations.
2. Investigation of heatwave frequency, duration, and intensity.
3. Analysis of compound hot-day and warm-night events.
4. Examination of nighttime thermal stress.
5. Integration of temperature extremes with precipitation and drought indices.
6. Investigation of climatic conditions affecting agricultural production.
7. Assessment of regional environmental vulnerability.
8. Future climate projections using CMIP6 scenarios.
9. Comparison of regional warming patterns with other parts of Türkiye.
10. Evaluation of the robustness of trend estimates using autocorrelation-adjusted statistical procedures.

These extensions could provide additional information about the environmental implications of observed regional warming.

---

# 16. Reproducibility and Research Workflow

The research was developed using R and a structured statistical workflow.

The main analytical stages were:

| Stage | Procedure | Main Output |
|---|---|---|
| 1 | NASA POWER data preparation | Provincial daily datasets |
| 2 | Quality control | QC reports |
| 3 | Descriptive statistics | Temperature summaries |
| 4 | Trend analysis | Mann–Kendall and Sen results |
| 5 | Change-point analysis | Pettitt breakpoints |
| 6 | Bootstrap analysis | Warming asymmetry confidence intervals |
| 7 | Extreme temperature analysis | TX90p and TN90p |
| 8 | Tropical night analysis | TR20, TR23, and TR25 |
| 9 | Seasonal analysis | Seasonal temperature trends |
| 10 | Interprovincial comparison | Integrated statistical summaries |

The repository contains the principal datasets, statistical summaries, Excel workbooks, and graphical outputs required to inspect the analytical results.

---

# 17. Conclusion

This research investigates the temporal characteristics of daytime and nighttime warming across nine provinces of Southeastern Türkiye between 1981 and 2025.

The results demonstrate statistically significant increases in both maximum and minimum temperatures in all provinces.

Maximum temperature trends range from +0.360 to +0.483 °C per decade, while minimum temperature trends range from +0.402 to +0.449 °C per decade.

Mardin exhibits the strongest maximum temperature warming, whereas Şırnak exhibits the strongest minimum temperature warming.

Despite these widespread increases, the long-term DTR trends are not statistically significant in any province.

The bootstrap analysis also indicates that the observed differences between daytime and nighttime warming rates remain statistically uncertain.

The extreme temperature analysis reveals significant increases in both TX90p and TN90p across all nine provinces. The strongest increase in extreme warm-night frequency occurs in Şırnak, with +3.381 percentage points per decade.

The tropical night analysis identifies particularly important changes. TR20 increases most rapidly in Kilis (+12.77 nights per decade), while Şanlıurfa exhibits the highest mean annual frequency (79.64 nights) and the strongest TR25 trend (+5.00 nights per decade).

The seasonal results reveal that summer is especially important for understanding the relative magnitude of nighttime warming. The regional mean summer Tmin trend reaches +0.625 °C per decade, exceeding the corresponding Tmax trend of +0.515 °C per decade.

Pettitt analysis identifies significant structural changes in maximum and minimum temperature series, predominantly concentrated between 2004 and 2006. The DTR change-point results, however, are not statistically significant.

The integrated findings demonstrate that regional warming is widespread but heterogeneous in its magnitude, seasonal expression, and extreme-temperature characteristics.

The study emphasizes the importance of considering daytime and nighttime temperature indicators together when investigating regional climate change.

The increasing frequency of warm nights and the pronounced summer minimum-temperature trends indicate that nighttime thermal conditions should receive particular attention in future climatological and environmental research.

Ultimately, the research provides a reproducible statistical assessment of long-term temperature variability and change in Southeastern Türkiye and contributes to the understanding of regional warming characteristics through a combination of trend analysis, extreme temperature indices, tropical night indicators, seasonal assessment, and change-point detection.

---

## 18. Researcher and Academic Information

**Prepared by:** Ahmet Solmaz

**Academic Background:**

- Dicle University — Geography Teaching (2018–2022)
- Harran University — Master's Degree in Geography (2023–2026)

**Research Interests:**

- Geography
- Climatology
- Climate Variability and Change
- Temperature Trends
- Extreme Climate Events
- Hydroclimatology
- Environmental Geography
- Statistical Climate Analysis
- Climate Risk Assessment

**Research Tools:** R, NASA POWER, Statistical Trend Analysis, Climate Indices, and Data Visualization.

**Data Provider:** [NASA POWER](https://power.larc.nasa.gov/)

**Repository:** [Daytime–Nighttime Warming Asymmetry and Changes in Diurnal Temperature Range in Southeastern Türkiye](https://github.com/ahmetsolmaz2134/Daytime-Nighttime-Warming-Asymmetry-and-Changes-in-Diurnal-Temperature-Range-in-Southeastern-)

---

**Prepared by Ahmet Solmaz**

*Geography | Climatology | Climate Change | Environmental Research | Statistical Climate Analysis*
