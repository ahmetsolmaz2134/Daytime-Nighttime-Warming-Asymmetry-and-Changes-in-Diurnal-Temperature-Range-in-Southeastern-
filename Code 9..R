# ==============================================================================
# Stage 9: Seasonal Analysis (DJF, MAM, JJA, SON | 1981-2025)
# Author : Ahmet Solmaz
# Scope  : 9 Provinces of Southeastern Turkiye
# Notes  : New timestamped folder, ASCII-safe labels, auto-open windows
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
# 1. Create a Brand-New Output Folder on Every Run
# ------------------------------------------------------------------------------
base_out   <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
qc_rds     <- file.path(base_out, "qc_stage2", "clean_daily_SE_Turkiye_1981_2025.rds")
cache_dir  <- file.path(base_out, "cache_raw")

run_stamp  <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage9_dir <- file.path(base_out, paste0("stage9_seasonal_analysis_", run_stamp))
fig_dir    <- file.path(stage9_dir, "figures")
tab_dir    <- file.path(stage9_dir, "tables")

dir.create(stage9_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir,    recursive = TRUE, showWarnings = FALSE)
dir.create(tab_dir,    recursive = TRUE, showWarnings = FALSE)

province_levels <- c(
  "Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
  "Mardin", "Siirt", "Sanliurfa", "Sirnak"
)

season_levels <- c("DJF", "MAM", "JJA", "SON")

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
      province = trimws(as.character(province)),
      date     = as.Date(date),
      T2M_MAX  = ifelse(!is.na(T2M_MAX) & T2M_MAX <= -900, NA_real_, as.numeric(T2M_MAX)),
      T2M_MIN  = ifelse(!is.na(T2M_MIN) & T2M_MIN <= -900, NA_real_, as.numeric(T2M_MIN)),
      DTR      = T2M_MAX - T2M_MIN
    ) %>%
    dplyr::distinct(province, date, .keep_all = TRUE)
}

daily_df <- daily_df %>%
  dplyr::filter(date >= as.Date("1981-01-01"), date <= as.Date("2025-12-31")) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    year     = lubridate::year(date),
    month    = lubridate::month(date),
    season   = factor(
      dplyr::case_when(
        month %in% c(12, 1, 2) ~ "DJF",
        month %in% c(3, 4, 5)  ~ "MAM",
        month %in% c(6, 7, 8)  ~ "JJA",
        TRUE                   ~ "SON"
      ),
      levels = season_levels
    ),
    DTR = ifelse(is.na(DTR), T2M_MAX - T2M_MIN, DTR)
  )

# ------------------------------------------------------------------------------
# 3. Seasonal Annual Series (Province x Year x Season)
# ------------------------------------------------------------------------------
seasonal_annual <- daily_df %>%
  dplyr::group_by(province, year, season) %>%
  dplyr::summarise(
    Tmax_s = mean(T2M_MAX, na.rm = TRUE),
    Tmin_s = mean(T2M_MIN, na.rm = TRUE),
    DTR_s  = mean(DTR, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, season, year)

# ------------------------------------------------------------------------------
# 4. Mann-Kendall, Sen's Slope & Seasonal Asymmetry
# ------------------------------------------------------------------------------
calc_trend <- function(x) {
  x <- x[is.finite(x)]
  if (length(x) < 10) {
    return(list(tau = NA_real_, p = NA_real_, sen_dec = NA_real_))
  }
  mk <- trend::mk.test(x)
  ss <- trend::sens.slope(x)
  list(
    tau     = round(as.numeric(mk$estimates["tau"]), 4),
    p       = round(as.numeric(mk$p.value), 5),
    sen_dec = round(as.numeric(ss$estimates)[1] * 10, 4)
  )
}

seasonal_trends <- dplyr::bind_rows(lapply(levels(seasonal_annual$province), function(pv) {
  dplyr::bind_rows(lapply(season_levels, function(se) {
    sub_s <- seasonal_annual %>%
      dplyr::filter(province == pv, season == se) %>%
      dplyr::arrange(year)
    
    tr_max <- calc_trend(sub_s$Tmax_s)
    tr_min <- calc_trend(sub_s$Tmin_s)
    tr_dtr <- calc_trend(sub_s$DTR_s)
    
    a_seas <- tr_min$sen_dec - tr_max$sen_dec
    
    data.frame(
      province        = pv,
      season          = se,
      Tmax_mean       = round(mean(sub_s$Tmax_s, na.rm = TRUE), 2),
      Tmin_mean       = round(mean(sub_s$Tmin_s, na.rm = TRUE), 2),
      DTR_mean        = round(mean(sub_s$DTR_s, na.rm = TRUE), 2),
      Tmax_tau        = tr_max$tau,
      Tmax_p          = tr_max$p,
      Tmax_sen_dec    = tr_max$sen_dec,
      Tmin_tau        = tr_min$tau,
      Tmin_p          = tr_min$p,
      Tmin_sen_dec    = tr_min$sen_dec,
      DTR_tau         = tr_dtr$tau,
      DTR_p           = tr_dtr$p,
      DTR_sen_dec     = tr_dtr$sen_dec,
      A_season_dec    = round(a_seas, 4),
      regime_season   = dplyr::case_when(
        is.na(a_seas)   ~ "NA",
        a_seas > 0.05   ~ "Nocturnal-dominant",
        a_seas < -0.05  ~ "Diurnal-dominant",
        TRUE            ~ "Near-symmetric"
      ),
      stringsAsFactors = FALSE
    )
  }))
})) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    season   = factor(season, levels = season_levels)
  )

regional_season_summary <- seasonal_trends %>%
  dplyr::group_by(season) %>%
  dplyr::summarise(
    n_provinces         = dplyr::n(),
    mean_Tmax_sen_dec   = round(mean(Tmax_sen_dec, na.rm = TRUE), 3),
    mean_Tmin_sen_dec   = round(mean(Tmin_sen_dec, na.rm = TRUE), 3),
    mean_DTR_sen_dec    = round(mean(DTR_sen_dec, na.rm = TRUE), 3),
    mean_A_season_dec   = round(mean(A_season_dec, na.rm = TRUE), 3),
    n_nocturnal_dom     = sum(regime_season == "Nocturnal-dominant", na.rm = TRUE),
    n_sig_Tmin_p05      = sum(Tmin_p < 0.05, na.rm = TRUE),
    n_sig_Tmax_p05      = sum(Tmax_p < 0.05, na.rm = TRUE),
    .groups             = "drop"
  )

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook & CSV Tables
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
hdr <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

sheets_s9 <- list(
  "Seasonal_Trends_Province" = seasonal_trends,
  "Regional_Season_Summary"  = regional_season_summary,
  "Seasonal_Annual_Series"   = seasonal_annual %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3)))
)

for (nm in names(sheets_s9)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_s9[[nm]], borders = "columns")
  openxlsx::addStyle(wb, nm, hdr, rows = 1, cols = seq_len(ncol(sheets_s9[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_s9[[nm]])), widths = "auto")
  write.csv(sheets_s9[[nm]], file.path(tab_dir, paste0(nm, ".csv")), row.names = FALSE)
}

xlsx_path <- file.path(tab_dir, paste0("Stage9_Seasonal_Analysis_", run_stamp, ".xlsx"))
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

# Figure 1: Heatmaps of Tmax, Tmin, and DTR Sen's slopes
heat_df <- seasonal_trends %>%
  dplyr::select(province, season, Tmax_sen_dec, Tmin_sen_dec, DTR_sen_dec) %>%
  tidyr::pivot_longer(
    cols = c(Tmax_sen_dec, Tmin_sen_dec, DTR_sen_dec),
    names_to = "metric", values_to = "sen_dec"
  ) %>%
  dplyr::mutate(
    metric = factor(
      metric,
      levels = c("Tmax_sen_dec", "Tmin_sen_dec", "DTR_sen_dec"),
      labels = c("Tmax Trend", "Tmin Trend", "DTR Trend")
    )
  )

p_heat <- ggplot(heat_df, aes(x = season, y = province, fill = sen_dec)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.2f", sen_dec)), size = 2.9, color = "grey10") +
  facet_wrap(~metric, nrow = 1) +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", midpoint = 0) +
  labs(
    title    = "Seasonal Sen's Slope Trends for Tmax, Tmin, and DTR (1981-2025)",
    subtitle = "Decadal rates (deg C / decade) across 9 provinces of Southeastern Turkiye",
    x = "Season", y = NULL, fill = "deg C / dec"
  ) +
  theme_pub(10.5)

# Figure 2: Seasonal asymmetry A_season = Sen(Tmin) - Sen(Tmax)
p_asym_s <- ggplot(seasonal_trends, aes(x = season, y = province, fill = A_season_dec)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.2f", A_season_dec)), size = 3.2, color = "grey10") +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", midpoint = 0) +
  labs(
    title    = "Seasonal Warming Asymmetry A = Sen(Tmin) - Sen(Tmax) [1981-2025]",
    subtitle = "Positive values = faster nighttime warming in that season (deg C / decade)",
    x = "Season", y = NULL, fill = "A (deg C / dec)"
  ) +
  theme_pub(11)

# Figure 3: Regional mean seasonal trends comparison
reg_long <- regional_season_summary %>%
  dplyr::select(season, mean_Tmax_sen_dec, mean_Tmin_sen_dec, mean_DTR_sen_dec) %>%
  tidyr::pivot_longer(-season, names_to = "metric", values_to = "val") %>%
  dplyr::mutate(
    metric = factor(
      metric,
      levels = c("mean_Tmax_sen_dec", "mean_Tmin_sen_dec", "mean_DTR_sen_dec"),
      labels = c("Tmax (deg C/dec)", "Tmin (deg C/dec)", "DTR (deg C/dec)")
    )
  )

p_reg_s <- ggplot(reg_long, aes(x = season, y = val, fill = metric)) +
  geom_col(position = position_dodge(width = 0.76), width = 0.68) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  scale_fill_manual(values = c(
    "Tmax (deg C/dec)" = "#E66101",
    "Tmin (deg C/dec)" = "#B2182B",
    "DTR (deg C/dec)"  = "#2166AC"
  )) +
  labs(
    title    = "Regional Mean Seasonal Trends Across Southeastern Turkiye (1981-2025)",
    subtitle = "Average of 9-province Sen's slopes by meteorological season",
    x = "Season", y = "Mean Trend (deg C / decade)", fill = NULL
  ) +
  theme_pub(11)

fig1_path <- file.path(fig_dir, "01_seasonal_trends_heatmaps.png")
fig2_path <- file.path(fig_dir, "02_seasonal_asymmetry_heatmap.png")
fig3_path <- file.path(fig_dir, "03_regional_seasonal_trends_bar.png")

ggsave(fig1_path, p_heat,   width = 12.2, height = 6.0, dpi = 300)
ggsave(fig2_path, p_asym_s, width = 8.8,  height = 6.0, dpi = 300)
ggsave(fig3_path, p_reg_s,  width = 9.5,  height = 5.6, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Open Outputs in Separate Windows
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_heat)
    dev.new(noRStudioGD = FALSE); print(p_asym_s)
    dev.new(noRStudioGD = FALSE); print(p_reg_s)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage9_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 9 completed. Folder: ", stage9_dir)
message("Excel workbook: ", xlsx_path)