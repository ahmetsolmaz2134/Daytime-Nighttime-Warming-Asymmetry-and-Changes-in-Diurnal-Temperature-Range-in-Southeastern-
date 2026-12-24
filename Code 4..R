# ==============================================================================
# Stage 3: Descriptive Statistics & Interannual Variability (1981-2025)
# Author : Ahmet Solmaz
# Scope  : 9 Provinces of Southeastern Turkiye (New timestamped folder per run)
# Notes  : ASCII-safe labels, English journal-grade PNG (300 DPI) + .xlsx
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
  library(openxlsx)
})

# ------------------------------------------------------------------------------
# 1. Create a Brand-New Output Folder on Every Run
# ------------------------------------------------------------------------------
base_out   <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
qc_rds     <- file.path(base_out, "qc_stage2", "clean_daily_SE_Turkiye_1981_2025.rds")
cache_dir  <- file.path(base_out, "cache_raw")

run_stamp  <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage3_dir <- file.path(base_out, paste0("stage3_descriptive_stats_", run_stamp))
fig_dir    <- file.path(stage3_dir, "figures")
tab_dir    <- file.path(stage3_dir, "tables")

dir.create(stage3_dir, recursive = TRUE, showWarnings = FALSE)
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
    message("Stage 2 RDS not found. Loading cache_raw CSV files...")
    daily_df <- dplyr::bind_rows(lapply(cache_files, read.csv, stringsAsFactors = FALSE))
  } else {
    message("Select daily CSV/XLSX interactively...")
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
      year     = lubridate::year(date),
      month    = lubridate::month(date),
      doy      = lubridate::yday(date),
      season   = dplyr::case_when(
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
    DTR       = ifelse(is.na(DTR), T2M_MAX - T2M_MIN, DTR),
    Tmean_est = ifelse(is.na(Tmean_est), (T2M_MAX + T2M_MIN) / 2, Tmean_est)
  )

# ------------------------------------------------------------------------------
# 3. Annual Series (1981-2025)
# ------------------------------------------------------------------------------
annual_df <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    n_days         = dplyr::n(),
    Tmax_mean      = mean(T2M_MAX, na.rm = TRUE),
    Tmax_min       = suppressWarnings(min(T2M_MAX, na.rm = TRUE)),
    Tmax_max       = suppressWarnings(max(T2M_MAX, na.rm = TRUE)),
    Tmax_sd        = stats::sd(T2M_MAX, na.rm = TRUE),
    Tmin_mean      = mean(T2M_MIN, na.rm = TRUE),
    Tmin_min       = suppressWarnings(min(T2M_MIN, na.rm = TRUE)),
    Tmin_max       = suppressWarnings(max(T2M_MIN, na.rm = TRUE)),
    Tmin_sd        = stats::sd(T2M_MIN, na.rm = TRUE),
    Tmean_est_mean = mean(Tmean_est, na.rm = TRUE),
    Tmean_est_sd   = stats::sd(Tmean_est, na.rm = TRUE),
    DTR_mean       = mean(DTR, na.rm = TRUE),
    DTR_min        = suppressWarnings(min(DTR, na.rm = TRUE)),
    DTR_max        = suppressWarnings(max(DTR, na.rm = TRUE)),
    DTR_sd         = stats::sd(DTR, na.rm = TRUE),
    TR20_days      = sum(!is.na(T2M_MIN) & T2M_MIN > 20),
    TR23_days      = sum(!is.na(T2M_MIN) & T2M_MIN > 23),
    TR25_days      = sum(!is.na(T2M_MIN) & T2M_MIN > 25),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, year) %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    DTR_roll11 = if (requireNamespace("zoo", quietly = TRUE)) {
      zoo::rollapply(DTR_mean, width = 11, FUN = mean, fill = NA, align = "center")
    } else {
      as.numeric(stats::filter(DTR_mean, rep(1/11, 11), sides = 2))
    }
  ) %>%
  dplyr::ungroup()

# ------------------------------------------------------------------------------
# 4. Seasonal Descriptive Statistics (DJF, MAM, JJA, SON)
# ------------------------------------------------------------------------------
seasonal_summary <- daily_df %>%
  dplyr::group_by(province, season) %>%
  dplyr::summarise(
    Tmax_mean      = mean(T2M_MAX, na.rm = TRUE),
    Tmax_min       = suppressWarnings(min(T2M_MAX, na.rm = TRUE)),
    Tmax_max       = suppressWarnings(max(T2M_MAX, na.rm = TRUE)),
    Tmax_sd        = stats::sd(T2M_MAX, na.rm = TRUE),
    Tmin_mean      = mean(T2M_MIN, na.rm = TRUE),
    Tmin_min       = suppressWarnings(min(T2M_MIN, na.rm = TRUE)),
    Tmin_max       = suppressWarnings(max(T2M_MIN, na.rm = TRUE)),
    Tmin_sd        = stats::sd(T2M_MIN, na.rm = TRUE),
    Tmean_est_mean = mean(Tmean_est, na.rm = TRUE),
    Tmean_est_sd   = stats::sd(Tmean_est, na.rm = TRUE),
    DTR_mean       = mean(DTR, na.rm = TRUE),
    DTR_sd         = stats::sd(DTR, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, season)

# ------------------------------------------------------------------------------
# 5. Overall Province Summary & Interannual Variability
# ------------------------------------------------------------------------------
daily_overall <- daily_df %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    Tmax_mean_daily      = mean(T2M_MAX, na.rm = TRUE),
    Tmax_abs_min         = suppressWarnings(min(T2M_MAX, na.rm = TRUE)),
    Tmax_abs_max         = suppressWarnings(max(T2M_MAX, na.rm = TRUE)),
    Tmax_sd_daily        = stats::sd(T2M_MAX, na.rm = TRUE),
    Tmin_mean_daily      = mean(T2M_MIN, na.rm = TRUE),
    Tmin_abs_min         = suppressWarnings(min(T2M_MIN, na.rm = TRUE)),
    Tmin_abs_max         = suppressWarnings(max(T2M_MIN, na.rm = TRUE)),
    Tmin_sd_daily        = stats::sd(T2M_MIN, na.rm = TRUE),
    Tmean_est_mean_daily = mean(Tmean_est, na.rm = TRUE),
    Tmean_est_sd_daily   = stats::sd(Tmean_est, na.rm = TRUE),
    DTR_mean_daily       = mean(DTR, na.rm = TRUE),
    DTR_min_daily        = suppressWarnings(min(DTR, na.rm = TRUE)),
    DTR_max_daily        = suppressWarnings(max(DTR, na.rm = TRUE)),
    DTR_sd_daily         = stats::sd(DTR, na.rm = TRUE),
    .groups = "drop"
  )

interannual_var <- annual_df %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    Tmax_ann_mean    = mean(Tmax_mean, na.rm = TRUE),
    Tmax_ann_sd      = stats::sd(Tmax_mean, na.rm = TRUE),
    Tmax_ann_cv_pct  = (Tmax_ann_sd / abs(Tmax_ann_mean)) * 100,
    Tmin_ann_mean    = mean(Tmin_mean, na.rm = TRUE),
    Tmin_ann_sd      = stats::sd(Tmin_mean, na.rm = TRUE),
    Tmin_ann_cv_pct  = (Tmin_ann_sd / abs(Tmin_ann_mean)) * 100,
    Tmean_ann_mean   = mean(Tmean_est_mean, na.rm = TRUE),
    Tmean_ann_sd     = stats::sd(Tmean_est_mean, na.rm = TRUE),
    Tmean_ann_cv_pct = (Tmean_ann_sd / abs(Tmean_ann_mean)) * 100,
    DTR_ann_mean     = mean(DTR_mean, na.rm = TRUE),
    DTR_ann_sd       = stats::sd(DTR_mean, na.rm = TRUE),
    DTR_ann_cv_pct   = (DTR_ann_sd / abs(DTR_ann_mean)) * 100,
    TR20_ann_mean    = mean(TR20_days, na.rm = TRUE),
    TR23_ann_mean    = mean(TR23_days, na.rm = TRUE),
    TR25_ann_mean    = mean(TR25_days, na.rm = TRUE),
    .groups = "drop"
  )

overall_comparative <- daily_overall %>%
  dplyr::left_join(interannual_var, by = "province") %>%
  dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3)))

# ------------------------------------------------------------------------------
# 6. Export Excel Workbook & CSV Tables into the New Folder
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()

sheets_list <- list(
  "Province_Overall_Summary" = overall_comparative,
  "Interannual_Variability"  = interannual_var %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3))),
  "Seasonal_Means_Summary"   = seasonal_summary %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3))),
  "Annual_Series_1981_2025"  = annual_df %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3)))
)

header_style <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center", valign = "center"
)

for (nm in names(sheets_list)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_list[[nm]], startRow = 1, borders = "columns")
  openxlsx::addStyle(wb, nm, header_style, rows = 1, cols = seq_len(ncol(sheets_list[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_list[[nm]])), widths = "auto")
  write.csv(sheets_list[[nm]], file.path(tab_dir, paste0(nm, ".csv")), row.names = FALSE)
}

xlsx_path <- file.path(tab_dir, paste0("Stage3_Descriptive_Statistics_", run_stamp, ".xlsx"))
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# ------------------------------------------------------------------------------
# 7. Academic English Figures (300 DPI) into the New Folder
# ------------------------------------------------------------------------------
theme_pub <- function(base_size = 11) {
  ggplot2::theme_bw(base_size = base_size) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      strip.background = ggplot2::element_rect(fill = "grey94", color = "grey40"),
      strip.text       = ggplot2::element_text(face = "bold"),
      plot.title       = ggplot2::element_text(face = "bold", size = base_size + 2),
      plot.subtitle    = ggplot2::element_text(color = "grey30", size = base_size - 1),
      legend.position  = "top"
    )
}

df_fig1 <- daily_overall %>%
  dplyr::select(province, Tmax_mean_daily, Tmean_est_mean_daily, Tmin_mean_daily, DTR_mean_daily) %>%
  tidyr::pivot_longer(-province, names_to = "metric", values_to = "value") %>%
  dplyr::mutate(
    metric = factor(
      metric,
      levels = c("Tmax_mean_daily", "Tmean_est_mean_daily", "Tmin_mean_daily", "DTR_mean_daily"),
      labels = c("Mean Tmax", "Mean Tmean_est", "Mean Tmin", "Mean DTR")
    )
  )

p1 <- ggplot(df_fig1, aes(x = reorder(province, value), y = value, fill = metric)) +
  geom_col(position = position_dodge(width = 0.78), width = 0.72) +
  coord_flip() +
  facet_wrap(~metric, scales = "free_x", nrow = 1) +
  scale_fill_manual(values = c(
    "Mean Tmax"      = "#B2182B",
    "Mean Tmean_est" = "#E66101",
    "Mean Tmin"      = "#2166AC",
    "Mean DTR"       = "#35978F"
  )) +
  labs(
    title    = "Comparative Thermal Regimes and Diurnal Temperature Range (1981-2025)",
    subtitle = "NASA POWER daily series across 9 provinces of Southeastern Turkiye (Tmean_est = [Tmax + Tmin] / 2)",
    x = NULL, y = "Temperature / DTR (deg C)", fill = NULL
  ) +
  theme_pub(10) +
  guides(fill = "none")

ggsave(file.path(fig_dir, "01_province_temperature_dtr_summary.png"), p1, width = 13, height = 5.5, dpi = 300)

p2 <- ggplot(seasonal_summary, aes(x = season, y = province, fill = DTR_mean)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.1f C\n(%.1f)", DTR_mean, Tmean_est_mean)), size = 3.0, color = "grey10") +
  scale_fill_gradientn(colours = c("#EFF3FF", "#BDD7E7", "#6BAED6", "#2171B5", "#084594")) +
  labs(
    title    = "Seasonal Diurnal Temperature Range and Estimated Mean Temperature (1981-2025)",
    subtitle = "Cell values: Mean DTR (deg C) with estimated mean temperature (Tmean_est) in parentheses",
    x = "Season", y = NULL, fill = "Mean DTR (deg C)"
  ) +
  theme_pub(11)

ggsave(file.path(fig_dir, "02_seasonal_temperature_dtr_heatmap.png"), p2, width = 8.8, height = 6.2, dpi = 300)

df_fig3 <- interannual_var %>%
  dplyr::select(province, DTR_ann_sd, DTR_ann_cv_pct, Tmean_ann_sd, Tmean_ann_cv_pct) %>%
  tidyr::pivot_longer(-province, names_to = "var_metric", values_to = "val") %>%
  dplyr::mutate(
    panel = ifelse(grepl("DTR", var_metric), "Annual DTR Variability", "Annual Tmean_est Variability"),
    stat  = ifelse(grepl("_sd", var_metric), "SD (deg C)", "CV (%)")
  )

p3 <- ggplot(df_fig3, aes(x = province, y = val, fill = stat)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.68) +
  facet_wrap(~panel, scales = "free_y", ncol = 1) +
  scale_fill_manual(values = c("SD (deg C)" = "#2B8CBE", "CV (%)" = "#D95F02")) +
  labs(
    title    = "Interannual Variability Across Southeastern Turkiye (1981-2025)",
    subtitle = "Standard deviation (SD) and coefficient of variation (CV) computed from annual means",
    x = NULL, y = "Magnitude", fill = "Metric"
  ) +
  theme_pub(10.5) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1))

ggsave(file.path(fig_dir, "03_interannual_variability_cv_dtr.png"), p3, width = 10, height = 7.2, dpi = 300)

p4 <- ggplot(annual_df, aes(x = year, y = DTR_mean)) +
  geom_line(color = "grey55", linewidth = 0.6) +
  geom_line(aes(y = DTR_roll11), color = "#B2182B", linewidth = 1.05, na.rm = TRUE) +
  facet_wrap(~province, ncol = 3) +
  labs(
    title    = "Annual Diurnal Temperature Range Trajectories (1981-2025)",
    subtitle = "Grey: annual mean DTR; Red: 11-year centered moving average",
    x = "Year", y = "Mean DTR (deg C)"
  ) +
  theme_pub(10)

ggsave(file.path(fig_dir, "04_annual_dtr_trajectories.png"), p4, width = 11.5, height = 8.2, dpi = 300)

message("New Stage 3 folder created: ", stage3_dir)
message("Excel workbook: ", xlsx_path)
message("Figures folder: ", fig_dir)