# ==============================================================================
# Stage 8: Tropical Nights Analysis (TR20, TR23, TR25 | 1981-2025)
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
stage8_dir <- file.path(base_out, paste0("stage8_tropical_nights_", run_stamp))
fig_dir    <- file.path(stage8_dir, "figures")
tab_dir    <- file.path(stage8_dir, "tables")

dir.create(stage8_dir, recursive = TRUE, showWarnings = FALSE)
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
    season   = factor(
      dplyr::case_when(
        month %in% c(12, 1, 2) ~ "DJF",
        month %in% c(3, 4, 5)  ~ "MAM",
        month %in% c(6, 7, 8)  ~ "JJA",
        TRUE                   ~ "SON"
      ),
      levels = c("DJF", "MAM", "JJA", "SON")
    ),
    decade = dplyr::case_when(
      year <= 1989 ~ "1980s",
      year <= 1999 ~ "1990s",
      year <= 2009 ~ "2000s",
      year <= 2019 ~ "2010s",
      TRUE         ~ "2020s"
    ),
    TR20 = as.integer(!is.na(T2M_MIN) & T2M_MIN > 20),
    TR23 = as.integer(!is.na(T2M_MIN) & T2M_MIN > 23),
    TR25 = as.integer(!is.na(T2M_MIN) & T2M_MIN > 25)
  )

# ------------------------------------------------------------------------------
# 3. Annual Counts, Decadal Means & Seasonal Distribution
# ------------------------------------------------------------------------------
annual_tr <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    TR20 = sum(TR20, na.rm = TRUE),
    TR23 = sum(TR23, na.rm = TRUE),
    TR25 = sum(TR25, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, year)

annual_tr_long <- annual_tr %>%
  tidyr::pivot_longer(cols = c(TR20, TR23, TR25), names_to = "metric", values_to = "days") %>%
  dplyr::mutate(metric = factor(metric, levels = c("TR20", "TR23", "TR25")))

# Peak years per province and threshold
peak_years <- annual_tr_long %>%
  dplyr::group_by(province, metric) %>%
  dplyr::slice_max(order_by = days, n = 1, with_ties = TRUE) %>%
  dplyr::summarise(
    peak_days  = max(days, na.rm = TRUE),
    peak_years = paste(year, collapse = ", "),
    .groups    = "drop"
  )

# Decadal means
decadal_tr <- daily_df %>%
  dplyr::mutate(decade = factor(decade, levels = c("1980s", "1990s", "2000s", "2010s", "2020s"))) %>%
  dplyr::group_by(province, decade) %>%
  dplyr::summarise(
    n_years   = dplyr::n_distinct(year),
    TR20_mean = round(sum(TR20, na.rm = TRUE) / n_years, 2),
    TR23_mean = round(sum(TR23, na.rm = TRUE) / n_years, 2),
    TR25_mean = round(sum(TR25, na.rm = TRUE) / n_years, 2),
    .groups   = "drop"
  )

# Seasonal distribution (mean annual days & share %)
seasonal_tr <- daily_df %>%
  dplyr::group_by(province, season) %>%
  dplyr::summarise(
    n_years   = dplyr::n_distinct(year),
    TR20_mean = sum(TR20, na.rm = TRUE) / n_years,
    TR23_mean = sum(TR23, na.rm = TRUE) / n_years,
    TR25_mean = sum(TR25, na.rm = TRUE) / n_years,
    .groups   = "drop"
  ) %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    TR20_pct = round((TR20_mean / pmax(sum(TR20_mean), 1e-9)) * 100, 1),
    TR23_pct = round((TR23_mean / pmax(sum(TR23_mean), 1e-9)) * 100, 1),
    TR25_pct = round((TR25_mean / pmax(sum(TR25_mean), 1e-9)) * 100, 1),
    TR20_mean = round(TR20_mean, 2),
    TR23_mean = round(TR23_mean, 2),
    TR25_mean = round(TR25_mean, 2)
  ) %>%
  dplyr::ungroup()

# ------------------------------------------------------------------------------
# 4. Mann-Kendall & Sen's Slope
# ------------------------------------------------------------------------------
mk_sen_tr <- dplyr::bind_rows(lapply(levels(annual_tr$province), function(pv) {
  sub_p <- annual_tr %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  dplyr::bind_rows(lapply(c("TR20", "TR23", "TR25"), function(m) {
    x  <- as.numeric(sub_p[[m]])
    mk <- trend::mk.test(x)
    ss <- trend::sens.slope(x)
    pk <- peak_years %>% dplyr::filter(province == pv, metric == m)
    data.frame(
      province    = pv,
      metric      = m,
      mean_days   = round(mean(x, na.rm = TRUE), 2),
      sd_days     = round(stats::sd(x, na.rm = TRUE), 2),
      peak_days   = pk$peak_days[1],
      peak_years  = pk$peak_years[1],
      mk_tau      = round(as.numeric(mk$estimates["tau"]), 4),
      mk_p        = round(as.numeric(mk$p.value), 5),
      sig_05      = as.numeric(mk$p.value) < 0.05,
      sen_yr      = round(as.numeric(ss$estimates)[1], 4),
      sen_decade  = round(as.numeric(ss$estimates)[1] * 10, 2),
      stringsAsFactors = FALSE
    )
  }))
})) %>%
  dplyr::mutate(
    province = factor(province, levels = province_levels),
    metric   = factor(metric, levels = c("TR20", "TR23", "TR25"))
  )

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook & CSV Tables
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
hdr <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

sheets_s8 <- list(
  "MK_Sen_Summary"        = mk_sen_tr,
  "Peak_Years"            = peak_years,
  "Decadal_Means"         = decadal_tr,
  "Seasonal_Distribution" = seasonal_tr,
  "Annual_Counts"         = annual_tr
)

for (nm in names(sheets_s8)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_s8[[nm]], borders = "columns")
  openxlsx::addStyle(wb, nm, hdr, rows = 1, cols = seq_len(ncol(sheets_s8[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_s8[[nm]])), widths = "auto")
  write.csv(sheets_s8[[nm]], file.path(tab_dir, paste0(nm, ".csv")), row.names = FALSE)
}

xlsx_path <- file.path(tab_dir, paste0("Stage8_Tropical_Nights_", run_stamp, ".xlsx"))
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

p_ann <- ggplot(annual_tr_long, aes(x = year, y = days, color = metric)) +
  geom_line(linewidth = 0.7, alpha = 0.9) +
  facet_wrap(~province, ncol = 3) +
  scale_color_manual(
    values = c("TR20" = "#FDAE61", "TR23" = "#F46D43", "TR25" = "#A50026"),
    labels = c("TR20 (>20 C)", "TR23 (>23 C)", "TR25 (>25 C)")
  ) +
  labs(
    title    = "Annual Tropical Nights (TR20, TR23, TR25) in Southeastern Turkiye (1981-2025)",
    subtitle = "Annual count of nights exceeding minimum temperature thresholds",
    x = "Year", y = "Days / year", color = "Threshold"
  ) +
  theme_pub(10)

dec_long <- decadal_tr %>%
  tidyr::pivot_longer(cols = c(TR20_mean, TR23_mean, TR25_mean), names_to = "metric", values_to = "mean_days") %>%
  dplyr::mutate(metric = factor(metric, levels = c("TR20_mean", "TR23_mean", "TR25_mean"),
                                labels = c("TR20 (>20 C)", "TR23 (>23 C)", "TR25 (>25 C)")))

p_dec <- ggplot(dec_long, aes(x = decade, y = province, fill = mean_days)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.1f", mean_days)), size = 3.0, color = "grey10") +
  facet_wrap(~metric, nrow = 1) +
  scale_fill_gradientn(colours = c("#FFF5EB", "#FDD0A2", "#FD8D3C", "#D94801", "#7F2704")) +
  labs(
    title    = "Decadal Mean Tropical Nights Across 9 Provinces (1981-2025)",
    subtitle = "Mean annual days per decade for TR20, TR23, and TR25",
    x = "Decade", y = NULL, fill = "Days / yr"
  ) +
  theme_pub(10.5)

p_sen <- ggplot(mk_sen_tr, aes(x = province, y = sen_decade, fill = metric)) +
  geom_col(position = position_dodge(width = 0.76), width = 0.68) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  scale_fill_manual(
    values = c("TR20" = "#FDAE61", "TR23" = "#F46D43", "TR25" = "#A50026"),
    labels = c("TR20 (>20 C)", "TR23 (>23 C)", "TR25 (>25 C)")
  ) +
  labs(
    title    = "Sen's Slope Trends for Tropical Nights (1981-2025)",
    subtitle = "Decadal rate of change (days / decade) across 9 provinces",
    x = NULL, y = "Sen's Slope (days / decade)", fill = "Threshold"
  ) +
  theme_pub(10.5) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1))

seas_tr20_long <- seasonal_tr %>%
  dplyr::select(province, season, TR20_pct)

p_seas <- ggplot(seas_tr20_long, aes(x = province, y = TR20_pct, fill = season)) +
  geom_col(position = "stack", width = 0.7) +
  scale_fill_manual(values = c("DJF" = "#4575B4", "MAM" = "#91BFDB", "JJA" = "#D73027", "SON" = "#FC8D59")) +
  labs(
    title    = "Seasonal Distribution of TR20 (>20 C) Tropical Nights (1981-2025)",
    subtitle = "Share (%) of mean annual TR20 nights by meteorological season",
    x = NULL, y = "Share (%)", fill = "Season"
  ) +
  theme_pub(10.5) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1))

fig1_path <- file.path(fig_dir, "01_tropical_nights_annual_facets.png")
fig2_path <- file.path(fig_dir, "02_decadal_heatmap_tr20_tr23_tr25.png")
fig3_path <- file.path(fig_dir, "03_sen_slopes_tropical_nights.png")
fig4_path <- file.path(fig_dir, "04_seasonal_share_tropical_nights.png")

ggsave(fig1_path, p_ann,  width = 11.5, height = 8.2, dpi = 300)
ggsave(fig2_path, p_dec,  width = 12.0, height = 5.8, dpi = 300)
ggsave(fig3_path, p_sen,  width = 10.2, height = 5.6, dpi = 300)
ggsave(fig4_path, p_seas, width = 10.0, height = 5.5, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Open Outputs in Separate Windows
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_ann)
    dev.new(noRStudioGD = FALSE); print(p_dec)
    dev.new(noRStudioGD = FALSE); print(p_sen)
    dev.new(noRStudioGD = FALSE); print(p_seas)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage8_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 8 completed. Folder: ", stage8_dir)
message("Excel workbook: ", xlsx_path)