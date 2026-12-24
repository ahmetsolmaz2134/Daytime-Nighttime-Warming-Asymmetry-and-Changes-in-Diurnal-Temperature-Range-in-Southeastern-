# ==============================================================================
# Stage 5: Pettitt Change-Point Analysis (Tmax, Tmin, DTR | 1981-2025)
# Author : Ahmet Solmaz
# Scope  : 9 Provinces of Southeastern Turkiye
# Fix    : Scalar guard for pt$estimate[1] (avoids length > 1 error)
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
stage5_dir <- file.path(base_out, paste0("stage5_pettitt_changepoint_", run_stamp))
fig_dir    <- file.path(stage5_dir, "figures")
tab_dir    <- file.path(stage5_dir, "tables")

dir.create(stage5_dir, recursive = TRUE, showWarnings = FALSE)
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
    DTR      = ifelse(is.na(DTR), T2M_MAX - T2M_MIN, DTR)
  )

# ------------------------------------------------------------------------------
# 3. Annual Series (Tmax, Tmin, DTR)
# ------------------------------------------------------------------------------
annual_df <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    Tmax = mean(T2M_MAX, na.rm = TRUE),
    Tmin = mean(T2M_MIN, na.rm = TRUE),
    DTR  = mean(DTR, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, year)

# ------------------------------------------------------------------------------
# 4. Pettitt Change-Point Detection & Pre/Post Regime Statistics
# ------------------------------------------------------------------------------
safe_sen_decade <- function(vec) {
  vec <- vec[is.finite(vec)]
  if (length(vec) < 5) return(NA_real_)
  round(as.numeric(trend::sens.slope(vec)$estimates)[1] * 10, 4)
}

pettitt_records <- list()
regime_segments <- list()
idx <- 1

for (pv in levels(annual_df$province)) {
  sub_p <- annual_df %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  yrs   <- as.integer(sub_p$year)
  
  for (ser in c("Tmax", "Tmin", "DTR")) {
    x  <- as.numeric(sub_p[[ser]])
    pt <- trend::pettitt.test(x)
    
    # Scalar guards for trend::pettitt.test outputs
    cp_pos <- as.integer(pt$estimate[1])
    if (is.na(cp_pos) || cp_pos < 1L) cp_pos <- 1L
    if (cp_pos > length(x)) cp_pos <- length(x)
    
    cp_year <- yrs[cp_pos]
    u_stat  <- as.numeric(pt$statistic[1])
    p_val   <- as.numeric(pt$p.value[1])
    
    pre_idx  <- seq_len(cp_pos)
    post_idx <- if (cp_pos < length(x)) seq.int(cp_pos + 1L, length(x)) else integer(0)
    
    pre_x  <- x[pre_idx]
    post_x <- if (length(post_idx) > 0L) x[post_idx] else NA_real_
    
    pre_mean  <- mean(pre_x, na.rm = TRUE)
    post_mean <- if (length(post_idx) > 0L) mean(post_x, na.rm = TRUE) else NA_real_
    diff_mean <- post_mean - pre_mean
    
    pettitt_records[[idx]] <- data.frame(
      province        = pv,
      series          = ser,
      n_years         = length(x),
      pettitt_U       = round(u_stat, 3),
      p_value         = round(p_val, 5),
      sig_05          = isTRUE(p_val < 0.05),
      breakpoint_year = cp_year,
      pre_period      = sprintf("%d-%d", min(yrs), cp_year),
      post_period     = if (length(post_idx) > 0L) sprintf("%d-%d", cp_year + 1L, max(yrs)) else "NA",
      pre_mean        = round(pre_mean, 3),
      post_mean       = round(post_mean, 3),
      diff_post_pre   = round(diff_mean, 3),
      pre_sd          = round(stats::sd(pre_x, na.rm = TRUE), 3),
      post_sd         = if (length(post_idx) > 0L) round(stats::sd(post_x, na.rm = TRUE), 3) else NA_real_,
      pre_sen_dec     = safe_sen_decade(pre_x),
      post_sen_dec    = if (length(post_idx) > 0L) safe_sen_decade(post_x) else NA_real_,
      shift_direction = dplyr::case_when(
        is.na(diff_mean) ~ "NA",
        diff_mean > 0    ~ "Increase",
        diff_mean < 0    ~ "Decrease",
        TRUE             ~ "No change"
      ),
      stringsAsFactors = FALSE
    )
    
    seg_list <- list(
      data.frame(
        province = pv, series = ser, regime = "Pre-break",
        start_year = min(yrs), end_year = cp_year,
        mean_val = pre_mean, breakpoint_year = cp_year, p_value = p_val,
        stringsAsFactors = FALSE
      )
    )
    if (length(post_idx) > 0L) {
      seg_list[[2]] <- data.frame(
        province = pv, series = ser, regime = "Post-break",
        start_year = cp_year + 1L, end_year = max(yrs),
        mean_val = post_mean, breakpoint_year = cp_year, p_value = p_val,
        stringsAsFactors = FALSE
      )
    }
    regime_segments[[idx]] <- dplyr::bind_rows(seg_list)
    idx <- idx + 1L
  }
}

pettitt_long <- dplyr::bind_rows(pettitt_records) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    series   = factor(series, levels = c("Tmax", "Tmin", "DTR"))
  )

regime_df <- dplyr::bind_rows(regime_segments) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    series   = factor(series, levels = c("Tmax", "Tmin", "DTR"))
  )

pettitt_wide <- pettitt_long %>%
  dplyr::select(province, series, breakpoint_year, p_value, pre_mean, post_mean, diff_post_pre) %>%
  tidyr::pivot_wider(
    id_cols     = province,
    names_from  = series,
    values_from = c(breakpoint_year, p_value, pre_mean, post_mean, diff_post_pre)
  )

bp_freq <- pettitt_long %>%
  dplyr::group_by(series, breakpoint_year) %>%
  dplyr::summarise(
    n_provinces = dplyr::n(),
    n_sig_05    = sum(sig_05, na.rm = TRUE),
    provinces   = paste(as.character(province), collapse = ", "),
    .groups     = "drop"
  ) %>%
  dplyr::arrange(series, breakpoint_year)

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook & CSV Tables
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
sheets_stage5 <- list(
  "Pettitt_Summary_Wide"  = pettitt_wide,
  "Pettitt_Detailed_Long" = pettitt_long,
  "Breakpoint_Frequency"  = bp_freq,
  "Regime_Segments"       = regime_df %>% dplyr::mutate(mean_val = round(mean_val, 3))
)

hdr_style <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

for (nm in names(sheets_stage5)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_stage5[[nm]], borders = "columns")
  openxlsx::addStyle(wb, nm, hdr_style, rows = 1, cols = seq_len(ncol(sheets_stage5[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_stage5[[nm]])), widths = "auto")
  write.csv(sheets_stage5[[nm]], file.path(tab_dir, paste0(nm, ".csv")), row.names = FALSE)
}

xlsx_path <- file.path(tab_dir, paste0("Stage5_Pettitt_Changepoint_", run_stamp, ".xlsx"))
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

p_bp <- ggplot(pettitt_long, aes(x = breakpoint_year, y = province, color = series, shape = sig_05)) +
  geom_point(size = 3.6, position = position_dodge(width = 0.55), stroke = 1.1) +
  scale_color_manual(values = c("Tmax" = "#D95F02", "Tmin" = "#B2182B", "DTR" = "#2166AC")) +
  scale_shape_manual(values = c("FALSE" = 1, "TRUE" = 16), labels = c("p >= 0.05", "p < 0.05")) +
  scale_x_continuous(breaks = seq(1985, 2025, by = 5), limits = c(1982, 2024)) +
  labs(
    title    = "Pettitt Change-Point Years for Tmax, Tmin, and DTR (1981-2025)",
    subtitle = "Filled circles indicate statistically significant shifts (p < 0.05)",
    x = "Detected Breakpoint Year", y = NULL, color = "Series", shape = "Significance"
  ) +
  theme_pub(11)

p_shift <- ggplot(pettitt_long, aes(x = province, y = diff_post_pre, fill = series)) +
  geom_col(position = position_dodge(width = 0.78), width = 0.7) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  facet_wrap(~series, scales = "free_y", ncol = 1) +
  scale_fill_manual(values = c("Tmax" = "#D95F02", "Tmin" = "#B2182B", "DTR" = "#2166AC")) +
  labs(
    title    = "Post-Break Minus Pre-Break Mean Shifts (Pettitt Regimes)",
    subtitle = "Difference in mean temperature / DTR (deg C) across detected change-points",
    x = NULL, y = "Delta Mean (deg C)", fill = NULL
  ) +
  theme_pub(10.5) +
  guides(fill = "none")

ann_long <- annual_df %>%
  tidyr::pivot_longer(cols = c(Tmax, Tmin, DTR), names_to = "series", values_to = "val") %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    series   = factor(series, levels = c("Tmax", "Tmin", "DTR"))
  )

dtr_bp  <- pettitt_long %>% dplyr::filter(series == "DTR")
dtr_reg <- regime_df %>% dplyr::filter(series == "DTR")

p_reg <- ggplot(ann_long %>% dplyr::filter(series == "DTR"), aes(x = year, y = val)) +
  geom_line(color = "grey55", linewidth = 0.6) +
  geom_segment(
    data = dtr_reg,
    aes(x = start_year, xend = end_year, y = mean_val, yend = mean_val),
    color = "#2166AC", linewidth = 1.25
  ) +
  geom_vline(
    data = dtr_bp,
    aes(xintercept = breakpoint_year, linetype = sig_05),
    color = "#B2182B", linewidth = 0.7
  ) +
  scale_linetype_manual(values = c("FALSE" = "dashed", "TRUE" = "solid"), labels = c("p >= 0.05", "p < 0.05")) +
  facet_wrap(~province, ncol = 3) +
  labs(
    title    = "Annual DTR Series with Pettitt Breakpoints and Regime Means (1981-2025)",
    subtitle = "Blue segments: pre/post-break means; Red vertical lines: detected Pettitt change-points",
    x = "Year", y = "Mean DTR (deg C)", linetype = "Breakpoint"
  ) +
  theme_pub(10)

fig1_path <- file.path(fig_dir, "01_pettitt_breakpoints_timeline.png")
fig2_path <- file.path(fig_dir, "02_pre_post_mean_shifts.png")
fig3_path <- file.path(fig_dir, "03_pettitt_dtr_regimes_facets.png")

ggsave(fig1_path, p_bp,    width = 10.5, height = 5.8, dpi = 300)
ggsave(fig2_path, p_shift, width = 10.0, height = 7.6, dpi = 300)
ggsave(fig3_path, p_reg,   width = 11.5, height = 8.2, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Open Outputs in Separate Windows
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_bp)
    dev.new(noRStudioGD = FALSE); print(p_shift)
    dev.new(noRStudioGD = FALSE); print(p_reg)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage5_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 5 completed. Folder: ", stage5_dir)
message("Excel workbook: ", xlsx_path)