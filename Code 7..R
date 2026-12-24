# ==============================================================================
# Stage 7: Warm Days (TX90p) & Warm Nights (TN90p) Extremes (1981-2025)
# Author : Ahmet Solmaz
# Scope  : 9 Provinces of Southeastern Turkiye (Ref: 1991-2020 windowed q90)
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
stage7_dir <- file.path(base_out, paste0("stage7_tx90p_tn90p_extremes_", run_stamp))
fig_dir    <- file.path(stage7_dir, "figures")
tab_dir    <- file.path(stage7_dir, "tables")

dir.create(stage7_dir, recursive = TRUE, showWarnings = FALSE)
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
      province = trimws(as.character(province)),
      date     = as.Date(date),
      T2M_MAX  = ifelse(!is.na(T2M_MAX) & T2M_MAX <= -900, NA_real_, as.numeric(T2M_MAX)),
      T2M_MIN  = ifelse(!is.na(T2M_MIN) & T2M_MIN <= -900, NA_real_, as.numeric(T2M_MIN))
    ) %>%
    dplyr::distinct(province, date, .keep_all = TRUE)
}

daily_df <- daily_df %>%
  dplyr::filter(date >= as.Date("1981-01-01"), date <= as.Date("2025-12-31")) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    year     = lubridate::year(date),
    month    = lubridate::month(date),
    doy      = lubridate::yday(date),
    season   = dplyr::case_when(
      month %in% c(12, 1, 2) ~ "DJF",
      month %in% c(3, 4, 5)  ~ "MAM",
      month %in% c(6, 7, 8)  ~ "JJA",
      TRUE                   ~ "SON"
    )
  )

# ------------------------------------------------------------------------------
# 3. 1991-2020 Windowed 90th Percentile Thresholds (ETCCDI-style +/- 7 days)
# ------------------------------------------------------------------------------
ref_df <- daily_df %>% dplyr::filter(year >= 1991, year <= 2020)
doys   <- 1:366

thresh_tbl <- dplyr::bind_rows(lapply(levels(daily_df$province), function(pv) {
  sub_p <- ref_df %>% dplyr::filter(province == pv)
  data.frame(
    province = pv,
    doy      = doys,
    q90_tx   = sapply(doys, function(d) {
      diffs  <- abs(sub_p$doy - d)
      circ_d <- pmin(diffs, 366 - diffs)
      stats::quantile(sub_p$T2M_MAX[circ_d <= 7], probs = 0.90, na.rm = TRUE, names = FALSE)
    }),
    q90_tn   = sapply(doys, function(d) {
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
    TN90_flag = as.integer(!is.na(T2M_MIN) & T2M_MIN > q90_tn)
  )

# ------------------------------------------------------------------------------
# 4. Annual TX90p & TN90p Series + Sub-Period Comparison
# ------------------------------------------------------------------------------
annual_ext <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    n_tx_valid = sum(!is.na(T2M_MAX)),
    n_tn_valid = sum(!is.na(T2M_MIN)),
    TX90p      = (sum(TX90_flag, na.rm = TRUE) / n_tx_valid) * 100,
    TN90p      = (sum(TN90_flag, na.rm = TRUE) / n_tn_valid) * 100,
    diff_TN_TX = TN90p - TX90p,
    .groups    = "drop"
  ) %>%
  dplyr::arrange(province, year)

subperiod_summary <- annual_ext %>%
  dplyr::mutate(
    period = dplyr::case_when(
      year <= 1990                  ~ "1981-1990",
      year >= 1991 & year <= 2020   ~ "1991-2020 (Ref)",
      TRUE                          ~ "2021-2025"
    )
  ) %>%
  dplyr::group_by(province, period) %>%
  dplyr::summarise(
    TX90p_mean = round(mean(TX90p, na.rm = TRUE), 2),
    TN90p_mean = round(mean(TN90p, na.rm = TRUE), 2),
    gap_TN_TX  = round(mean(diff_TN_TX, na.rm = TRUE), 2),
    .groups    = "drop"
  )

# ------------------------------------------------------------------------------
# 5. Mann-Kendall & Sen's Slope for TX90p, TN90p & Extreme Asymmetry
# ------------------------------------------------------------------------------
calc_trend_row <- function(x, yrs) {
  ok <- is.finite(x)
  x  <- x[ok]; yrs <- yrs[ok]
  mk <- trend::mk.test(x)
  ss <- trend::sens.slope(x)
  data.frame(
    mk_tau     = round(as.numeric(mk$estimates["tau"]), 4),
    mk_p       = round(as.numeric(mk$p.value), 5),
    sen_yr     = round(as.numeric(ss$estimates)[1], 4),
    sen_decade = round(as.numeric(ss$estimates)[1] * 10, 3),
    stringsAsFactors = FALSE
  )
}

ext_trends <- dplyr::bind_rows(lapply(levels(annual_ext$province), function(pv) {
  sub_a <- annual_ext %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  tx_tr <- calc_trend_row(sub_a$TX90p, sub_a$year)
  tn_tr <- calc_trend_row(sub_a$TN90p, sub_a$year)
  
  data.frame(
    province       = pv,
    TX90p_mean_all = round(mean(sub_a$TX90p, na.rm = TRUE), 2),
    TN90p_mean_all = round(mean(sub_a$TN90p, na.rm = TRUE), 2),
    TX90p_tau      = tx_tr$mk_tau,
    TX90p_p        = tx_tr$mk_p,
    TX90p_sen_dec  = tx_tr$sen_decade,
    TN90p_tau      = tn_tr$mk_tau,
    TN90p_p        = tn_tr$mk_p,
    TN90p_sen_dec  = tn_tr$sen_decade,
    delta_sen_dec  = round(tn_tr$sen_decade - tx_tr$sen_decade, 3),
    dominant_ext   = dplyr::case_when(
      (tn_tr$sen_decade - tx_tr$sen_decade) > 0.25  ~ "Night-extremes faster",
      (tn_tr$sen_decade - tx_tr$sen_decade) < -0.25 ~ "Day-extremes faster",
      TRUE                                          ~ "Comparable increase"
    ),
    stringsAsFactors = FALSE
  )
})) %>%
  dplyr::mutate(province = factor(province, levels = province_levels))

# ------------------------------------------------------------------------------
# 6. Export Excel Workbook & CSV Tables
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
hdr <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

sheets_s7 <- list(
  "TX90p_TN90p_Trends"   = ext_trends,
  "Subperiod_Comparison" = subperiod_summary,
  "Annual_TX90p_TN90p"   = annual_ext %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3))),
  "Thresholds_1991_2020" = thresh_tbl %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 2)))
)

for (nm in names(sheets_s7)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_s7[[nm]], borders = "columns")
  openxlsx::addStyle(wb, nm, hdr, rows = 1, cols = seq_len(ncol(sheets_s7[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_s7[[nm]])), widths = "auto")
  write.csv(sheets_s7[[nm]], file.path(tab_dir, paste0(nm, ".csv")), row.names = FALSE)
}

xlsx_path <- file.path(tab_dir, paste0("Stage7_TX90p_TN90p_Extremes_", run_stamp, ".xlsx"))
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# ------------------------------------------------------------------------------
# 7. Academic English Figures (300 DPI)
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

# Figure 1: Annual TX90p vs TN90p trajectories
p_traj <- annual_ext %>%
  tidyr::pivot_longer(cols = c(TX90p, TN90p), names_to = "index", values_to = "pct_days") %>%
  ggplot(aes(x = year, y = pct_days, color = index)) +
  geom_line(linewidth = 0.75, alpha = 0.9) +
  facet_wrap(~province, ncol = 3) +
  scale_color_manual(
    values = c("TX90p" = "#E66101", "TN90p" = "#B2182B"),
    labels = c("TX90p (Warm Days)", "TN90p (Warm Nights)")
  ) +
  labs(
    title    = "Annual Warm Days (TX90p) and Warm Nights (TN90p) [1981-2025]",
    subtitle = "Windowed 90th percentile thresholds based on 1991-2020 climatology",
    x = "Year", y = "Annual Frequency (% of days)", color = NULL
  ) +
  theme_pub(10)

# Figure 2: Sen's slope comparison (TN90p vs TX90p)
p_slopes <- ext_trends %>%
  dplyr::select(province, TX90p_sen_dec, TN90p_sen_dec) %>%
  tidyr::pivot_longer(-province, names_to = "metric", values_to = "sen_dec") %>%
  dplyr::mutate(metric = ifelse(metric == "TN90p_sen_dec", "TN90p (Warm Nights)", "TX90p (Warm Days)")) %>%
  ggplot(aes(x = province, y = sen_dec, fill = metric)) +
  geom_col(position = position_dodge(width = 0.76), width = 0.68) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  scale_fill_manual(values = c("TN90p (Warm Nights)" = "#B2182B", "TX90p (Warm Days)" = "#E66101")) +
  labs(
    title    = "Decadal Trends in Warm Nights (TN90p) vs. Warm Days (TX90p)",
    subtitle = "Sen's slope (% days / decade) across 9 provinces of Southeastern Turkiye",
    x = NULL, y = "Sen's Slope (% days / decade)", fill = NULL
  ) +
  theme_pub(10.5) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1))

# Figure 3: Extreme asymmetry delta = Sen(TN90p) - Sen(TX90p)
p_delta <- ggplot(ext_trends, aes(x = reorder(province, delta_sen_dec), y = delta_sen_dec, fill = dominant_ext)) +
  geom_col(width = 0.65) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  coord_flip() +
  scale_fill_manual(values = c(
    "Night-extremes faster" = "#B2182B",
    "Day-extremes faster"   = "#2166AC",
    "Comparable increase"   = "#7F7F7F"
  )) +
  labs(
    title    = "Asymmetry in Extreme Temperature Trends (1981-2025)",
    subtitle = "Delta = Sen(TN90p) - Sen(TX90p) [% days / decade]",
    x = NULL, y = "Delta Sen's Slope (% days / decade)", fill = NULL
  ) +
  theme_pub(11)

fig1_path <- file.path(fig_dir, "01_tx90p_tn90p_annual_facets.png")
fig2_path <- file.path(fig_dir, "02_tx90p_tn90p_sen_slopes.png")
fig3_path <- file.path(fig_dir, "03_extreme_trend_asymmetry_delta.png")

ggsave(fig1_path, p_traj,   width = 11.5, height = 8.2, dpi = 300)
ggsave(fig2_path, p_slopes, width = 10.2, height = 5.8, dpi = 300)
ggsave(fig3_path, p_delta,  width = 9.2,  height = 5.5, dpi = 300)

# ------------------------------------------------------------------------------
# 8. Open Outputs in Separate Windows
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_traj)
    dev.new(noRStudioGD = FALSE); print(p_slopes)
    dev.new(noRStudioGD = FALSE); print(p_delta)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage7_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 7 completed. Folder: ", stage7_dir)
message("Excel workbook: ", xlsx_path)