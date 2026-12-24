# ==============================================================================
# Stage 6: Diurnal-Nocturnal Warming Asymmetry & Uncertainty (1981-2025)
# Author : Ahmet Solmaz
# Method : A = Sen(Tmin) - Sen(Tmax) + Moving Block Bootstrap 95% CI & p-value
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
N_BOOT            <- 2000L   # Bootstrap replicates
BLOCK_LEN         <- 3L      # Block length (years) to preserve autocorrelation
SEED_VAL          <- 2026L

# ------------------------------------------------------------------------------
# 1. Create a Brand-New Output Folder on Every Run
# ------------------------------------------------------------------------------
base_out   <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
qc_rds     <- file.path(base_out, "qc_stage2", "clean_daily_SE_Turkiye_1981_2025.rds")
cache_dir  <- file.path(base_out, "cache_raw")

run_stamp  <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage6_dir <- file.path(base_out, paste0("stage6_warming_asymmetry_", run_stamp))
fig_dir    <- file.path(stage6_dir, "figures")
tab_dir    <- file.path(stage6_dir, "tables")

dir.create(stage6_dir, recursive = TRUE, showWarnings = FALSE)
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
# 3. Annual Series (1981-2025)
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
# 4. Fast Sen's Slope & Paired Moving Block Bootstrap for A = Sen(Tmin)-Sen(Tmax)
# ------------------------------------------------------------------------------
sen_slope_pair <- function(x, y) {
  # Returns Sen's slope for x paired with time index y (scalar)
  n <- length(x)
  slopes <- numeric(0)
  for (i in seq_len(n - 1L)) {
    dy <- y[(i + 1L):n] - y[i]
    dx <- x[(i + 1L):n] - x[i]
    ok <- dy != 0 & is.finite(dx)
    if (any(ok)) slopes <- c(slopes, dx[ok] / dy[ok])
  }
  stats::median(slopes, na.rm = TRUE)
}

block_boot_asymmetry <- function(tmax, tmin, years, B = 2000L, L = 3L, seed = 2026L) {
  set.seed(seed)
  n <- length(years)
  
  # Observed Sen slopes (deg C / year)
  s_max_obs <- as.numeric(trend::sens.slope(tmax)$estimates)[1]
  s_min_obs <- as.numeric(trend::sens.slope(tmin)$estimates)[1]
  s_dtr_obs <- as.numeric(trend::sens.slope(tmax - tmin)$estimates)[1]
  A_obs     <- s_min_obs - s_max_obs
  
  # Moving block bootstrap indices
  n_blocks <- ceiling(n / L)
  max_start <- n - L + 1L
  
  boot_A <- numeric(B)
  boot_smax <- numeric(B)
  boot_smin <- numeric(B)
  
  for (b in seq_len(B)) {
    starts <- sample.int(max_start, size = n_blocks, replace = TRUE)
    idx <- unlist(lapply(starts, function(s) s:(s + L - 1L)))[seq_len(n)]
    # Keep time axis ordered 1..n, resample paired residual/series blocks
    tm_b <- tmax[idx]
    tn_b <- tmin[idx]
    sm_b <- sen_slope_pair(tm_b, years)
    sn_b <- sen_slope_pair(tn_b, years)
    boot_smax[b] <- sm_b
    boot_smin[b] <- sn_b
    boot_A[b]    <- sn_b - sm_b
  }
  
  # Convert to deg C / decade
  A_boot_dec <- boot_A * 10
  ci_low_dec <- as.numeric(stats::quantile(A_boot_dec, probs = 0.025, na.rm = TRUE))
  ci_hi_dec  <- as.numeric(stats::quantile(A_boot_dec, probs = 0.975, na.rm = TRUE))
  
  # Two-sided bootstrap p-value around H0: A = 0
  p_pos <- mean(A_boot_dec >= 0, na.rm = TRUE)
  p_neg <- mean(A_boot_dec <= 0, na.rm = TRUE)
  p_boot <- min(1, 2 * min(p_pos, p_neg))
  
  list(
    s_max_yr     = s_max_obs,
    s_min_yr     = s_min_obs,
    s_dtr_yr     = s_dtr_obs,
    A_yr         = A_obs,
    s_max_dec    = s_max_obs * 10,
    s_min_dec    = s_min_obs * 10,
    s_dtr_dec    = s_dtr_obs * 10,
    A_dec        = A_obs * 10,
    ci_low_dec   = ci_low_dec,
    ci_hi_dec    = ci_hi_dec,
    boot_se_dec  = stats::sd(A_boot_dec, na.rm = TRUE),
    p_boot_two   = p_boot,
    prob_A_gt_0  = p_pos,
    boot_A_dec   = A_boot_dec
  )
}

message("Running paired moving block bootstrap (B = ", N_BOOT, ", block = ", BLOCK_LEN, " yrs)...")
asym_list <- list()
boot_dist_list <- list()

for (i in seq_along(levels(annual_df$province))) {
  pv <- levels(annual_df$province)[i]
  sub_p <- annual_df %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  
  mk_max <- trend::mk.test(sub_p$Tmax)
  mk_min <- trend::mk.test(sub_p$Tmin)
  mk_dtr <- trend::mk.test(sub_p$DTR)
  
  bb <- block_boot_asymmetry(
    tmax  = sub_p$Tmax,
    tmin  = sub_p$Tmin,
    years = sub_p$year,
    B     = N_BOOT,
    L     = BLOCK_LEN,
    seed  = SEED_VAL + i
  )
  
  sig_asym <- !(bb$ci_low_dec <= 0 && bb$ci_hi_dec >= 0)
  regime <- dplyr::case_when(
    sig_asym & bb$A_dec > 0  ~ "Nocturnal-dominant (sig.)",
    sig_asym & bb$A_dec < 0  ~ "Diurnal-dominant (sig.)",
    TRUE                     ~ "Uncertain / Similar (95% CI spans 0)"
  )
  
  asym_list[[i]] <- data.frame(
    province       = pv,
    sen_tmax_yr    = round(bb$s_max_yr, 5),
    sen_tmin_yr    = round(bb$s_min_yr, 5),
    sen_dtr_yr     = round(bb$s_dtr_yr, 5),
    mk_p_tmax      = round(as.numeric(mk_max$p.value), 5),
    mk_p_tmin      = round(as.numeric(mk_min$p.value), 5),
    mk_p_dtr       = round(as.numeric(mk_dtr$p.value), 5),
    sen_tmax_dec   = round(bb$s_max_dec, 4),
    sen_tmin_dec   = round(bb$s_min_dec, 4),
    sen_dtr_dec    = round(bb$s_dtr_dec, 4),
    A_dec          = round(bb$A_dec, 4),
    A_ci95_low     = round(bb$ci_low_dec, 4),
    A_ci95_high    = round(bb$ci_hi_dec, 4),
    A_boot_se      = round(bb$boot_se_dec, 4),
    p_boot_A_eq_0  = round(bb$p_boot_two, 4),
    prob_A_gt_0    = round(bb$prob_A_gt_0, 4),
    sig_asym_95    = sig_asym,
    regime_label   = regime,
    stringsAsFactors = FALSE
  )
  
  boot_dist_list[[i]] <- data.frame(
    province   = pv,
    A_boot_dec = bb$boot_A_dec,
    stringsAsFactors = FALSE
  )
}

asym_df <- dplyr::bind_rows(asym_list) %>%
  dplyr::mutate(province = factor(province, levels = province_levels))

boot_df <- dplyr::bind_rows(boot_dist_list) %>%
  dplyr::mutate(province = factor(province, levels = province_levels))

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook & CSV
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
hdr <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

openxlsx::addWorksheet(wb, "Asymmetry_Bootstrap_95CI")
openxlsx::writeData(wb, "Asymmetry_Bootstrap_95CI", asym_df, borders = "columns")
openxlsx::addStyle(wb, "Asymmetry_Bootstrap_95CI", hdr, rows = 1, cols = seq_len(ncol(asym_df)), gridExpand = TRUE)
openxlsx::setColWidths(wb, "Asymmetry_Bootstrap_95CI", cols = seq_len(ncol(asym_df)), widths = "auto")

openxlsx::addWorksheet(wb, "Annual_Tmax_Tmin_DTR")
openxlsx::writeData(wb, "Annual_Tmax_Tmin_DTR", annual_df %>% dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 4))), borders = "columns")
openxlsx::addStyle(wb, "Annual_Tmax_Tmin_DTR", hdr, rows = 1, cols = seq_len(ncol(annual_df)), gridExpand = TRUE)
openxlsx::setColWidths(wb, "Annual_Tmax_Tmin_DTR", cols = seq_len(ncol(annual_df)), widths = "auto")

xlsx_path <- file.path(tab_dir, paste0("Stage6_Warming_Asymmetry_CI_", run_stamp, ".xlsx"))
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
write.csv(asym_df, file.path(tab_dir, "Asymmetry_Bootstrap_95CI.csv"), row.names = FALSE)

# ------------------------------------------------------------------------------
# 6. Publication-Grade English Figures (300 DPI)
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

# Figure 1: Forest Plot of A = Sen(Tmin) - Sen(Tmax) with 95% Block Bootstrap CI
p_forest <- ggplot(asym_df, aes(x = reorder(province, A_dec), y = A_dec, color = regime_label)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey30", linewidth = 0.8) +
  geom_errorbar(aes(ymin = A_ci95_low, ymax = A_ci95_high), width = 0.22, linewidth = 0.9) +
  geom_point(size = 3.5) +
  coord_flip() +
  scale_color_manual(values = c(
    "Nocturnal-dominant (sig.)"            = "#B2182B",
    "Diurnal-dominant (sig.)"              = "#2166AC",
    "Uncertain / Similar (95% CI spans 0)" = "#5E5E5E"
  )) +
  labs(
    title    = "Warming Asymmetry A = Sen(Tmin) - Sen(Tmax) with 95% Bootstrap CI",
    subtitle = sprintf("Moving block bootstrap (B = %d, block = %d yrs) | 1981-2025", N_BOOT, BLOCK_LEN),
    x = NULL, y = "Asymmetry A (deg C / decade)", color = NULL
  ) +
  theme_pub(11)

# Figure 2: Side-by-side Sen(Tmax) vs Sen(Tmin) scatter with 1:1 line
lims <- range(c(asym_df$sen_tmax_dec, asym_df$sen_tmin_dec), na.rm = TRUE)
pad  <- diff(lims) * 0.12
p_scatter <- ggplot(asym_df, aes(x = sen_tmax_dec, y = sen_tmin_dec, color = regime_label)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "grey40") +
  geom_point(size = 3.8) +
  geom_text(aes(label = province), vjust = -0.8, size = 3.3, show.legend = FALSE) +
  coord_equal(xlim = c(lims[1] - pad, lims[2] + pad), ylim = c(lims[1] - pad, lims[2] + pad)) +
  scale_color_manual(values = c(
    "Nocturnal-dominant (sig.)"            = "#B2182B",
    "Diurnal-dominant (sig.)"              = "#2166AC",
    "Uncertain / Similar (95% CI spans 0)" = "#5E5E5E"
  )) +
  labs(
    title    = "Daytime Sen(Tmax) vs. Nighttime Sen(Tmin) Warming Rates (1981-2025)",
    subtitle = "Points above the 1:1 line indicate faster nighttime warming (A > 0)",
    x = "Sen(Tmax) [deg C / decade]", y = "Sen(Tmin) [deg C / decade]", color = NULL
  ) +
  theme_pub(10.5)

# Figure 3: Bootstrap Distributions of A by Province
p_boot <- ggplot(boot_df, aes(x = A_boot_dec)) +
  geom_histogram(bins = 35, fill = "#6BAED6", color = "white", alpha = 0.85) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#B2182B", linewidth = 0.75) +
  geom_vline(data = asym_df, aes(xintercept = A_dec), color = "black", linewidth = 0.8) +
  facet_wrap(~province, ncol = 3, scales = "free_y") +
  labs(
    title    = "Bootstrap Distributions of Warming Asymmetry A (1981-2025)",
    subtitle = "Black solid line: observed A; Red dashed line: H0 (A = 0, symmetric warming)",
    x = "Bootstrap A (deg C / decade)", y = "Frequency"
  ) +
  theme_pub(10)

fig1_path <- file.path(fig_dir, "01_asymmetry_forest_95CI.png")
fig2_path <- file.path(fig_dir, "02_sen_tmax_vs_tmin_1to1.png")
fig3_path <- file.path(fig_dir, "03_asymmetry_bootstrap_distributions.png")

ggsave(fig1_path, p_forest,  width = 9.8,  height = 5.8, dpi = 300)
ggsave(fig2_path, p_scatter, width = 7.8,  height = 7.2, dpi = 300)
ggsave(fig3_path, p_boot,    width = 11.2, height = 8.0, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Open Outputs in Separate Windows
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_forest)
    dev.new(noRStudioGD = FALSE); print(p_scatter)
    dev.new(noRStudioGD = FALSE); print(p_boot)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage6_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 6 completed. Folder: ", stage6_dir)
message("Excel workbook: ", xlsx_path)