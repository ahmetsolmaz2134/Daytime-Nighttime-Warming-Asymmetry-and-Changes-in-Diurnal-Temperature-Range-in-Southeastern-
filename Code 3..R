# ==============================================================================
# Stage 4: Mann-Kendall, Sen's Slope, Pettitt & Diurnal Warming Asymmetry
# Author : Ahmet Solmaz
# Scope  : 9 Provinces of Southeastern Turkiye (1981-2025, Ref: 1991-2020)
# Notes  : New timestamped folder + auto-open Excel/folder/plot windows
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(trend)
  library(ggplot2)
  library(openxlsx)
})

AUTO_OPEN_WINDOWS <- TRUE

# ------------------------------------------------------------------------------
# 1. Create a Brand-New Output Folder
# ------------------------------------------------------------------------------
base_out   <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
qc_rds     <- file.path(base_out, "qc_stage2", "clean_daily_SE_Turkiye_1981_2025.rds")
cache_dir  <- file.path(base_out, "cache_raw")

run_stamp  <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage4_dir <- file.path(base_out, paste0("stage4_asymmetry_trends_", run_stamp))
fig_dir    <- file.path(stage4_dir, "figures")
tab_dir    <- file.path(stage4_dir, "tables")

dir.create(stage4_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir,    recursive = TRUE, showWarnings = FALSE)
dir.create(tab_dir,    recursive = TRUE, showWarnings = FALSE)

province_levels <- c(
  "Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
  "Mardin", "Siirt", "Sanliurfa", "Sirnak"
)

# ------------------------------------------------------------------------------
# 2. Load Preprocessed Daily Data (RDS -> cache_raw -> file.choose fallback)
# ------------------------------------------------------------------------------
if (file.exists(qc_rds)) {
  message("Loading Stage 2 clean dataset: ", qc_rds)
  daily_df <- readRDS(qc_rds)
} else {
  cache_files <- list.files(cache_dir, pattern = "^nasa_power_.*\\.csv$", full.names = TRUE)
  if (length(cache_files) > 0) {
    daily_df <- dplyr::bind_rows(lapply(cache_files, read.csv, stringsAsFactors = FALSE))
  } else {
    chosen <- file.choose()
    daily_df <- if (grepl("\\.xlsx$", chosen, ignore.case = TRUE)) {
      openxlsx::read.xlsx(chosen)
    } else {
      read.csv(chosen, stringsAsFactors = FALSE)
    }
  }
  daily_df <- daily_df %>%
    dplyr::mutate(
      province  = trimws(as.character(province)),
      date      = as.Date(date),
      T2M_MAX   = ifelse(!is.na(T2M_MAX) & T2M_MAX <= -900, NA_real_, as.numeric(T2M_MAX)),
      T2M_MIN   = ifelse(!is.na(T2M_MIN) & T2M_MIN <= -900, NA_real_, as.numeric(T2M_MIN)),
      year      = lubridate::year(date),
      month     = lubridate::month(date),
      doy       = lubridate::yday(date),
      season    = dplyr::case_when(
        month %in% c(12, 1, 2) ~ "DJF",
        month %in% c(3, 4, 5)  ~ "MAM",
        month %in% c(6, 7, 8)  ~ "JJA",
        TRUE                   ~ "SON"
      ),
      DTR       = T2M_MAX - T2M_MIN,
      Tmean_est = (T2M_MAX + T2M_MIN) / 2
    ) %>%
    dplyr::distinct(province, date, .keep_all = TRUE)
}

daily_df <- daily_df %>%
  dplyr::filter(date >= as.Date("1981-01-01"), date <= as.Date("2025-12-31")) %>%
  dplyr::mutate(
    province  = factor(province, levels = province_levels),
    season    = factor(season, levels = c("DJF", "MAM", "JJA", "SON")),
    year      = lubridate::year(date),
    month     = lubridate::month(date),
    doy       = lubridate::yday(date),
    DTR       = ifelse(is.na(DTR), T2M_MAX - T2M_MIN, DTR),
    Tmean_est = ifelse(is.na(Tmean_est), (T2M_MAX + T2M_MIN) / 2, Tmean_est)
  )

# ------------------------------------------------------------------------------
# 3. 1991-2020 Windowed Percentiles (TX90p, TN90p) & Tropical Nights
# ------------------------------------------------------------------------------
ref_df <- daily_df %>% dplyr::filter(year >= 1991, year <= 2020)
doys   <- 1:366

thresh_tbl <- dplyr::bind_rows(lapply(levels(daily_df$province), function(pv) {
  sub_p <- ref_df %>% dplyr::filter(province == pv)
  data.frame(
    province = pv,
    doy = doys,
    q90_tx = sapply(doys, function(d) {
      diffs  <- abs(sub_p$doy - d)
      circ_d <- pmin(diffs, 366 - diffs)
      stats::quantile(sub_p$T2M_MAX[circ_d <= 7], probs = 0.90, na.rm = TRUE, names = FALSE)
    }),
    q90_tn = sapply(doys, function(d) {
      diffs  <- abs(sub_p$doy - d)
      circ_d <- pmin(diffs, 366 - diffs)
      stats::quantile(sub_p$T2M_MIN[circ_d <= 7], probs = 0.90, na.rm = TRUE, names = FALSE)
    }),
    stringsAsFactors = FALSE
  )
})) %>%
  dplyr::mutate(province = factor(province, levels = province_levels))

daily_df <- daily_df %>%
  dplyr::left_join(thresh_tbl, by = c("province", "doy")) %>%
  dplyr::mutate(
    TX90_flag = as.integer(!is.na(T2M_MAX) & T2M_MAX > q90_tx),
    TN90_flag = as.integer(!is.na(T2M_MIN) & T2M_MIN > q90_tn),
    TR20_flag = as.integer(!is.na(T2M_MIN) & T2M_MIN > 20),
    TR23_flag = as.integer(!is.na(T2M_MIN) & T2M_MIN > 23),
    TR25_flag = as.integer(!is.na(T2M_MIN) & T2M_MIN > 25)
  )

annual_df <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    Tmax_mean = mean(T2M_MAX, na.rm = TRUE),
    Tmin_mean = mean(T2M_MIN, na.rm = TRUE),
    Tmean_est = mean(Tmean_est, na.rm = TRUE),
    DTR_mean  = mean(DTR, na.rm = TRUE),
    TX90p     = mean(TX90_flag, na.rm = TRUE) * 100,
    TN90p     = mean(TN90_flag, na.rm = TRUE) * 100,
    TR20_days = sum(TR20_flag, na.rm = TRUE),
    TR23_days = sum(TR23_flag, na.rm = TRUE),
    TR25_days = sum(TR25_flag, na.rm = TRUE),
    .groups   = "drop"
  )

# ------------------------------------------------------------------------------
# 4. Mann-Kendall, Sen's Slope & Pettitt Change-Point
# ------------------------------------------------------------------------------
run_stats <- function(x, years) {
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

metrics_vec <- c("Tmax_mean", "Tmin_mean", "Tmean_est", "DTR_mean",
                 "TX90p", "TN90p", "TR20_days", "TR23_days", "TR25_days")

stats_long <- dplyr::bind_rows(lapply(levels(annual_df$province), function(pv) {
  sub_a <- annual_df %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  dplyr::bind_rows(lapply(metrics_vec, function(m) {
    out <- run_stats(sub_a[[m]], sub_a$year)
    out$province <- pv
    out$metric   <- m
    out
  }))
})) %>%
  dplyr::select(province, metric, dplyr::everything()) %>%
  dplyr::distinct(province, metric, .keep_all = TRUE) %>%
  dplyr::mutate(
    province     = factor(province, levels = province_levels),
    sig_mk_05    = mk_p < 0.05,
    sig_pt_05    = pettitt_p < 0.05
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
    regime_type      = ifelse(W_asymmetry_dec > 0, "Nocturnal-dominant", "Diurnal-dominant")
  ) %>%
  dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 4)))

# Seasonal Asymmetry (DJF, MAM, JJA, SON)
seasonal_df <- daily_df %>%
  dplyr::group_by(province, year, season) %>%
  dplyr::summarise(
    Tmax_s = mean(T2M_MAX, na.rm = TRUE),
    Tmin_s = mean(T2M_MIN, na.rm = TRUE),
    DTR_s  = mean(DTR, na.rm = TRUE),
    .groups = "drop"
  )

seasonal_asym <- dplyr::bind_rows(lapply(levels(seasonal_df$province), function(pv) {
  dplyr::bind_rows(lapply(c("DJF", "MAM", "JJA", "SON"), function(se) {
    sub_s <- seasonal_df %>% dplyr::filter(province == pv, season == se) %>% dplyr::arrange(year)
    s_max <- as.numeric(trend::sens.slope(sub_s$Tmax_s)$estimates) * 10
    s_min <- as.numeric(trend::sens.slope(sub_s$Tmin_s)$estimates) * 10
    s_dtr <- as.numeric(trend::sens.slope(sub_s$DTR_s)$estimates) * 10
    data.frame(
      province     = pv,
      season       = se,
      sen_tmax_dec = round(s_max, 4),
      sen_tmin_dec = round(s_min, 4),
      sen_dtr_dec  = round(s_dtr, 4),
      W_asym_dec   = round(s_min - s_max, 4),
      stringsAsFactors = FALSE
    )
  }))
})) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    season   = factor(season, levels = c("DJF", "MAM", "JJA", "SON"))
  )

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
sheets_out <- list(
  "Asymmetry_Summary"  = asymmetry_tbl,
  "Seasonal_Asymmetry" = seasonal_asym,
  "MK_Sen_Pettitt_All" = stats_long %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 4))),
  "Annual_Indices"     = annual_df %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 4)))
)

hdr <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

for (nm in names(sheets_out)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_out[[nm]], borders = "columns")
  openxlsx::addStyle(wb, nm, hdr, rows = 1, cols = seq_len(ncol(sheets_out[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_out[[nm]])), widths = "auto")
}

xlsx_path <- file.path(tab_dir, paste0("Stage4_Asymmetry_Trends_", run_stamp, ".xlsx"))
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# ------------------------------------------------------------------------------
# 6. Academic English Figures (300 DPI)
# ------------------------------------------------------------------------------
theme_pub <- function(base_size = 11) {
  ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      strip.background = ggplot2::element_rect(fill = "grey94", color = "grey40"),
      strip.text       = ggplot2::element_text(face = "bold"),
      plot.title       = ggplot2::element_text(face = "bold", size = base_size + 2),
      legend.position  = "top"
    )
}

p_asym <- ggplot(asymmetry_tbl, aes(x = reorder(province, W_asymmetry_dec), y = W_asymmetry_dec, fill = regime_type)) +
  geom_col(width = 0.65) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  coord_flip() +
  scale_fill_manual(values = c("Nocturnal-dominant" = "#B2182B", "Diurnal-dominant" = "#2166AC")) +
  labs(
    title    = "Diurnal-Nocturnal Warming Asymmetry in Southeastern Turkiye (1981-2025)",
    subtitle = "W_asym = Sen(Tmin) - Sen(Tmax) [deg C / decade]; Ref: 1991-2020",
    x = NULL, y = "Warming Asymmetry (deg C / decade)", fill = NULL
  ) +
  theme_pub(11)

p_seas <- ggplot(seasonal_asym, aes(x = season, y = province, fill = W_asym_dec)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.2f", W_asym_dec)), size = 3.2, color = "grey10") +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", midpoint = 0) +
  labs(
    title    = "Seasonal Diurnal-Nocturnal Warming Asymmetry (1981-2025)",
    subtitle = "Positive values indicate faster nighttime warming than daytime warming",
    x = "Season", y = NULL, fill = "deg C / dec"
  ) +
  theme_pub(11)

p_ext <- asymmetry_tbl %>%
  dplyr::select(province, sen_decade_TX90p, sen_decade_TN90p) %>%
  tidyr::pivot_longer(-province, names_to = "idx", values_to = "rate") %>%
  dplyr::mutate(idx = ifelse(idx == "sen_decade_TN90p", "TN90p (Warm Nights)", "TX90p (Warm Days)")) %>%
  ggplot(aes(x = province, y = rate, fill = idx)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.68) +
  scale_fill_manual(values = c("TN90p (Warm Nights)" = "#B2182B", "TX90p (Warm Days)" = "#E66101")) +
  labs(
    title    = "Trends in Warm Nights (TN90p) vs. Warm Days (TX90p) [1981-2025]",
    subtitle = "Sen's slope (% days / decade; 1991-2020 windowed baseline)",
    x = NULL, y = "Trend (% days / decade)", fill = NULL
  ) +
  theme_pub(10.5) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1))

fig1_path <- file.path(fig_dir, "01_warming_asymmetry_by_province.png")
fig2_path <- file.path(fig_dir, "02_seasonal_asymmetry_heatmap.png")
fig3_path <- file.path(fig_dir, "03_extreme_tn90p_vs_tx90p_trends.png")

ggsave(fig1_path, p_asym, width = 9.2, height = 5.6, dpi = 300)
ggsave(fig2_path, p_seas, width = 8.8, height = 6.2, dpi = 300)
ggsave(fig3_path, p_ext,  width = 10.2, height = 5.8, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Open Outputs in Separate Windows (RStudio Plots + Windows Explorer/Excel)
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_asym)
    dev.new(noRStudioGD = FALSE); print(p_seas)
    dev.new(noRStudioGD = FALSE); print(p_ext)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage4_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 4 completed. Folder: ", stage4_dir)
message("Excel workbook: ", xlsx_path)