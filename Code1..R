# ==============================================================================
# Project : Diurnal Warming Asymmetry & DTR in Southeastern Turkiye (1981-2025)
# Author  : Ahmet Solmaz
# Ref.    : 1991-2020 climatological baseline, province-by-province fetch
# Notes   : ASCII-safe labels, deduplicated pivot_wider, auto .xlsx & PNG
# ==============================================================================

suppressPackageStartupMessages({
  library(httr)
  library(jsonlite)
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(trend)
  library(ggplot2)
  library(openxlsx)
})

# ------------------------------------------------------------------------------
# 1. Directories (Windows / OneDrive safe ASCII paths)
# ------------------------------------------------------------------------------
base_out  <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
cache_dir <- file.path(base_out, "cache_raw")
fig_dir   <- file.path(base_out, "figures")
tab_dir   <- file.path(base_out, "tables")
dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir,   recursive = TRUE, showWarnings = FALSE)
dir.create(tab_dir,   recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 2. Nine Provinces (Sequential Order)
# ------------------------------------------------------------------------------
provinces <- data.frame(
  order    = 1:9,
  province = c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
               "Mardin", "Siirt", "Sanliurfa", "Sirnak"),
  lat      = c(37.7648, 37.8812, 37.9144, 37.0662, 36.7184,
               37.3131, 37.9333, 37.1591, 37.5164),
  lon      = c(38.2786, 41.1351, 40.2306, 37.3833, 37.1147,
               40.7436, 41.9500, 38.7969, 42.4611),
  stringsAsFactors = FALSE
)

# ------------------------------------------------------------------------------
# 3. Province-by-Province NASA POWER Fetch (with Cache & Retry)
# ------------------------------------------------------------------------------
FORCE_REFETCH <- FALSE

fetch_province_nasa <- function(prov_name, lat, lon, start_d = "19810101", end_d = "20251231", retries = 3) {
  cache_file <- file.path(cache_dir, paste0("nasa_power_", prov_name, "_1981_2025.csv"))
  if (file.exists(cache_file) && !FORCE_REFETCH) {
    message("  [CACHE] ", prov_name)
    df <- read.csv(cache_file, stringsAsFactors = FALSE)
    df$date <- as.Date(df$date)
    return(df %>% dplyr::distinct(province, date, .keep_all = TRUE))
  }
  
  url <- sprintf(
    "https://power.larc.nasa.gov/api/temporal/daily/point?parameters=T2M_MAX,T2M_MIN&community=AG&longitude=%.4f&latitude=%.4f&start=%s&end=%s&format=JSON",
    lon, lat, start_d, end_d
  )
  
  for (attempt in seq_len(retries)) {
    res <- tryCatch({
      resp <- httr::GET(url, httr::timeout(120))
      httr::stop_for_status(resp)
      parsed <- jsonlite::fromJSON(httr::content(resp, as = "text", encoding = "UTF-8"))
      tmax <- unlist(parsed$properties$parameter$T2M_MAX)
      tmin <- unlist(parsed$properties$parameter$T2M_MIN)
      
      df <- data.frame(
        province = prov_name,
        date     = as.Date(names(tmax), format = "%Y%m%d"),
        T2M_MAX  = as.numeric(tmax),
        T2M_MIN  = as.numeric(tmin),
        stringsAsFactors = FALSE
      )
      df$T2M_MAX[df$T2M_MAX <= -900] <- NA_real_
      df$T2M_MIN[df$T2M_MIN <= -900] <- NA_real_
      df <- df %>% dplyr::distinct(province, date, .keep_all = TRUE)
      write.csv(df, cache_file, row.names = FALSE)
      df
    }, error = function(e) {
      message(sprintf("  [RETRY %d/%d] %s: %s", attempt, retries, prov_name, e$message))
      Sys.sleep(3 * attempt)
      NULL
    })
    if (!is.null(res)) return(res)
  }
  stop("Failed to fetch NASA POWER data for: ", prov_name)
}

daily_list <- vector("list", nrow(provinces))
for (i in seq_len(nrow(provinces))) {
  p <- provinces[i, ]
  message(sprintf("[%d/9] Processing %s...", p$order, p$province))
  daily_list[[i]] <- fetch_province_nasa(p$province, p$lat, p$lon)
  if (i < nrow(provinces)) Sys.sleep(1.5)
}

daily_df <- dplyr::bind_rows(daily_list) %>%
  dplyr::distinct(province, date, .keep_all = TRUE)

# ------------------------------------------------------------------------------
# 4. Derived Variables & 1991-2020 Windowed Percentiles (TX90p, TN90p)
# ------------------------------------------------------------------------------
daily_df <- daily_df %>%
  dplyr::filter(date >= as.Date("1981-01-01"), date <= as.Date("2025-12-31")) %>%
  dplyr::mutate(
    year   = lubridate::year(date),
    month  = lubridate::month(date),
    doy    = lubridate::yday(date),
    season = dplyr::case_when(
      month %in% c(12, 1, 2) ~ "DJF",
      month %in% c(3, 4, 5)  ~ "MAM",
      month %in% c(6, 7, 8)  ~ "JJA",
      TRUE                   ~ "SON"
    ),
    DTR   = T2M_MAX - T2M_MIN,
    Tmean = (T2M_MAX + T2M_MIN) / 2,
    TR20  = as.integer(!is.na(T2M_MIN) & T2M_MIN > 20),
    TR23  = as.integer(!is.na(T2M_MIN) & T2M_MIN > 23),
    TR25  = as.integer(!is.na(T2M_MIN) & T2M_MIN > 25)
  )

ref_1991_2020 <- daily_df %>% dplyr::filter(year >= 1991, year <= 2020)
doys <- 1:366

thresh_tbl <- dplyr::bind_rows(lapply(provinces$province, function(pv) {
  sub_p <- ref_1991_2020 %>% dplyr::filter(province == pv)
  data.frame(
    province = pv,
    doy = doys,
    q90_tx = sapply(doys, function(d) {
      diffs <- abs(sub_p$doy - d)
      circ_d <- pmin(diffs, 366 - diffs)
      stats::quantile(sub_p$T2M_MAX[circ_d <= 7], probs = 0.90, na.rm = TRUE, names = FALSE)
    }),
    q90_tn = sapply(doys, function(d) {
      diffs <- abs(sub_p$doy - d)
      circ_d <- pmin(diffs, 366 - diffs)
      stats::quantile(sub_p$T2M_MIN[circ_d <= 7], probs = 0.90, na.rm = TRUE, names = FALSE)
    }),
    stringsAsFactors = FALSE
  )
}))

daily_df <- daily_df %>%
  dplyr::left_join(thresh_tbl, by = c("province", "doy")) %>%
  dplyr::mutate(
    TX90_flag = as.integer(!is.na(T2M_MAX) & T2M_MAX > q90_tx),
    TN90_flag = as.integer(!is.na(T2M_MIN) & T2M_MIN > q90_tn)
  )

# ------------------------------------------------------------------------------
# 5. Annual Aggregation & Descriptive Metrics
# ------------------------------------------------------------------------------
annual_df <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    Tmax_mean = mean(T2M_MAX, na.rm = TRUE),
    Tmin_mean = mean(T2M_MIN, na.rm = TRUE),
    Tmean_est = mean(Tmean, na.rm = TRUE),
    DTR_mean  = mean(DTR, na.rm = TRUE),
    Tmax_sd   = stats::sd(T2M_MAX, na.rm = TRUE),
    Tmin_sd   = stats::sd(T2M_MIN, na.rm = TRUE),
    DTR_sd    = stats::sd(DTR, na.rm = TRUE),
    CV_DTR    = (DTR_sd / DTR_mean) * 100,
    TX90p     = mean(TX90_flag, na.rm = TRUE) * 100,
    TN90p     = mean(TN90_flag, na.rm = TRUE) * 100,
    TR20_days = sum(TR20, na.rm = TRUE),
    TR23_days = sum(TR23, na.rm = TRUE),
    TR25_days = sum(TR25, na.rm = TRUE),
    .groups = "drop"
  )

# ------------------------------------------------------------------------------
# 6. Mann-Kendall, Sen's Slope, Pettitt & Deduplicated Asymmetry Summary
# ------------------------------------------------------------------------------
run_series_stats <- function(x, years) {
  ok <- !is.na(x) & is.finite(x)
  x <- x[ok]; years <- years[ok]
  if (length(x) < 10) {
    return(data.frame(
      mk_tau = NA_real_, mk_p = NA_real_, sen_yr = NA_real_,
      sen_decade = NA_real_, pettitt_year = NA_real_, pettitt_p = NA_real_,
      stringsAsFactors = FALSE
    ))
  }
  mk <- trend::mk.test(x)
  ss <- trend::sens.slope(x)
  pt <- trend::pettitt.test(x)
  data.frame(
    mk_tau       = as.numeric(mk$estimates["tau"]),
    mk_p         = as.numeric(mk$p.value),
    sen_yr       = as.numeric(ss$estimates),
    sen_decade   = as.numeric(ss$estimates) * 10,
    pettitt_year = as.numeric(years[as.integer(pt$estimate)]),
    pettitt_p    = as.numeric(pt$p.value),
    stringsAsFactors = FALSE
  )
}

metrics_to_test <- c("Tmax_mean", "Tmin_mean", "Tmean_est", "DTR_mean",
                     "TX90p", "TN90p", "TR20_days", "TR23_days", "TR25_days")

stats_long <- dplyr::bind_rows(lapply(provinces$province, function(pv) {
  sub_a <- annual_df %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  dplyr::bind_rows(lapply(metrics_to_test, function(m) {
    res <- run_series_stats(sub_a[[m]], sub_a$year)
    res$province <- pv
    res$metric   <- m
    res
  }))
})) %>%
  dplyr::select(province, metric, dplyr::everything()) %>%
  dplyr::distinct(province, metric, .keep_all = TRUE) %>%
  dplyr::mutate(
    mk_tau       = as.numeric(mk_tau),
    mk_p         = as.numeric(mk_p),
    sen_yr       = as.numeric(sen_yr),
    sen_decade   = as.numeric(sen_decade),
    pettitt_year = as.numeric(pettitt_year),
    pettitt_p    = as.numeric(pettitt_p)
  )

asymmetry_tbl <- stats_long %>%
  dplyr::filter(metric %in% c("Tmax_mean", "Tmin_mean", "DTR_mean", "TX90p", "TN90p")) %>%
  dplyr::select(province, metric, sen_decade, mk_p, pettitt_year) %>%
  tidyr::pivot_wider(
    id_cols     = province,
    names_from  = metric,
    values_from = c(sen_decade, mk_p, pettitt_year),
    values_fn   = dplyr::first
  ) %>%
  dplyr::mutate(
    dplyr::across(-province, as.numeric),
    W_asymmetry_dec  = sen_decade_Tmin_mean - sen_decade_Tmax_mean,
    extreme_asym_dec = sen_decade_TN90p - sen_decade_TX90p,
    regime_note      = ifelse(W_asymmetry_dec > 0, "Nocturnal-dominant", "Diurnal-dominant")
  )

# Seasonal asymmetry
seasonal_df <- daily_df %>%
  dplyr::group_by(province, year, season) %>%
  dplyr::summarise(
    Tmax_s = mean(T2M_MAX, na.rm = TRUE),
    Tmin_s = mean(T2M_MIN, na.rm = TRUE),
    DTR_s  = mean(DTR, na.rm = TRUE),
    .groups = "drop"
  )

seasonal_asym <- dplyr::bind_rows(lapply(provinces$province, function(pv) {
  dplyr::bind_rows(lapply(c("DJF", "MAM", "JJA", "SON"), function(se) {
    sub_s <- seasonal_df %>% dplyr::filter(province == pv, season == se) %>% dplyr::arrange(year)
    s_max <- trend::sens.slope(sub_s$Tmax_s)
    s_min <- trend::sens.slope(sub_s$Tmin_s)
    s_dtr <- trend::sens.slope(sub_s$DTR_s)
    data.frame(
      province     = pv,
      season       = se,
      sen_tmax_dec = as.numeric(s_max$estimates) * 10,
      sen_tmin_dec = as.numeric(s_min$estimates) * 10,
      sen_dtr_dec  = as.numeric(s_dtr$estimates) * 10,
      W_asym_dec   = (as.numeric(s_min$estimates) - as.numeric(s_max$estimates)) * 10,
      stringsAsFactors = FALSE
    )
  }))
}))

# ------------------------------------------------------------------------------
# 7. Export Workbook (.xlsx)
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Asymmetry_Summary"); openxlsx::writeData(wb, "Asymmetry_Summary", asymmetry_tbl)
openxlsx::addWorksheet(wb, "Seasonal_Asymmetry"); openxlsx::writeData(wb, "Seasonal_Asymmetry", seasonal_asym)
openxlsx::addWorksheet(wb, "MK_Sen_Pettitt_All"); openxlsx::writeData(wb, "MK_Sen_Pettitt_All", stats_long)
openxlsx::addWorksheet(wb, "Annual_Series");      openxlsx::writeData(wb, "Annual_Series", annual_df)
openxlsx::saveWorkbook(wb, file.path(tab_dir, "SE_Turkiye_DTR_Asymmetry_1991_2020ref.xlsx"), overwrite = TRUE)

# ------------------------------------------------------------------------------
# 8. Publication-Grade Plots (300 DPI)
# ------------------------------------------------------------------------------
p_asym <- ggplot(asymmetry_tbl, aes(x = stats::reorder(province, W_asymmetry_dec), y = W_asymmetry_dec, fill = regime_note)) +
  geom_col(width = 0.65) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  coord_flip() +
  scale_fill_manual(values = c("Nocturnal-dominant" = "#B2182B", "Diurnal-dominant" = "#2166AC")) +
  labs(
    title = "Diurnal-Nocturnal Warming Asymmetry (1981-2025, Ref: 1991-2020)",
    subtitle = "W_asym = Sen(Tmin) - Sen(Tmax) [deg C / decade]",
    x = NULL, y = "deg C / decade", fill = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "top", plot.title = element_text(face = "bold"))

ggsave(file.path(fig_dir, "01_warming_asymmetry_1991_2020ref.png"), p_asym, width = 9, height = 5.5, dpi = 300)

p_seas <- ggplot(seasonal_asym, aes(x = factor(season, levels = c("DJF", "MAM", "JJA", "SON")), y = province, fill = W_asym_dec)) +
  geom_tile(color = "white", linewidth = 0.6) +
  geom_text(aes(label = sprintf("%.2f", W_asym_dec)), size = 3.2, color = "black") +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", midpoint = 0) +
  labs(
    title = "Seasonal Diurnal-Nocturnal Warming Asymmetry (1981-2025)",
    subtitle = "W_asym = Sen(Tmin) - Sen(Tmax) [deg C / decade]",
    x = "Season", y = NULL, fill = "deg C / dec"
  ) +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(fig_dir, "02_seasonal_asymmetry_heatmap.png"), p_seas, width = 8.5, height = 6, dpi = 300)

p_tr <- annual_df %>%
  dplyr::select(province, year, TR20_days, TR23_days, TR25_days) %>%
  tidyr::pivot_longer(cols = dplyr::starts_with("TR"), names_to = "threshold", values_to = "days") %>%
  ggplot(aes(x = year, y = days, color = threshold)) +
  geom_line(linewidth = 0.6, alpha = 0.85) +
  facet_wrap(~province, ncol = 3) +
  scale_color_manual(
    values = c("TR20_days" = "#FDAE61", "TR23_days" = "#F46D43", "TR25_days" = "#A50026"),
    labels = c("TR20 (>20 C)", "TR23 (>23 C)", "TR25 (>25 C)")
  ) +
  labs(
    title = "Tropical Nights Evolution Across 9 Provinces (1981-2025)",
    x = "Year", y = "Annual Days", color = "Threshold"
  ) +
  theme_bw(base_size = 10) +
  theme(legend.position = "top", strip.background = element_rect(fill = "grey95"))

ggsave(file.path(fig_dir, "03_tropical_nights_facets.png"), p_tr, width = 11, height = 8, dpi = 300)

message("DONE. Outputs saved in: ", base_out)