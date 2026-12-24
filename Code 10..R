# ==============================================================================
# Stage 10: Interprovincial Comparison Matrix (9 Provinces, 1981-2025)
# Author : Ahmet Solmaz
# Scope  : Consolidates Tmax, Tmin, DTR, Asymmetry, TX90p/TN90p, TR20-25, Pettitt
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
N_BOOT_S10        <- 1000L
BLOCK_LEN_S10     <- 3L

# ------------------------------------------------------------------------------
# 1. Create a Brand-New Output Folder on Every Run
# ------------------------------------------------------------------------------
base_out    <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
qc_rds      <- file.path(base_out, "qc_stage2", "clean_daily_SE_Turkiye_1981_2025.rds")
cache_dir   <- file.path(base_out, "cache_raw")

run_stamp   <- format(Sys.time(), "%Y%m%d_%H%M%S")
stage10_dir <- file.path(base_out, paste0("stage10_interprovincial_comparison_", run_stamp))
fig_dir     <- file.path(stage10_dir, "figures")
tab_dir     <- file.path(stage10_dir, "tables")

dir.create(stage10_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir,     recursive = TRUE, showWarnings = FALSE)
dir.create(tab_dir,     recursive = TRUE, showWarnings = FALSE)

province_levels <- c(
  "Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
  "Mardin", "Siirt", "Sanliurfa", "Sirnak"
)

# Helper: find latest stage table file if present
find_latest_table <- function(stage_prefix, file_name) {
  dirs <- list.dirs(base_out, full.names = TRUE, recursive = FALSE)
  hits <- dirs[grepl(paste0("^", stage_prefix), basename(dirs))]
  if (length(hits) == 0) return(NULL)
  latest_dir <- sort(hits, decreasing = TRUE)[1]
  fp <- file.path(latest_dir, "tables", file_name)
  if (file.exists(fp)) fp else NULL
}

# ------------------------------------------------------------------------------
# 2. Load Preprocessed Daily Data (Master Computation for Full Consistency)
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
    doy      = lubridate::yday(date),
    DTR      = ifelse(is.na(DTR), T2M_MAX - T2M_MIN, DTR),
    TR20     = as.integer(!is.na(T2M_MIN) & T2M_MIN > 20),
    TR23     = as.integer(!is.na(T2M_MIN) & T2M_MIN > 23),
    TR25     = as.integer(!is.na(T2M_MIN) & T2M_MIN > 25)
  )

# 1991-2020 windowed q90 thresholds for TX90p / TN90p
ref_df <- daily_df %>% dplyr::filter(year >= 1991, year <= 2020)
doys   <- 1:366

thresh_tbl <- dplyr::bind_rows(lapply(province_levels, function(pv) {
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
    TX90 = as.integer(!is.na(T2M_MAX) & T2M_MAX > q90_tx),
    TN90 = as.integer(!is.na(T2M_MIN) & T2M_MIN > q90_tn)
  )

annual_df <- daily_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    Tmax_mean = mean(T2M_MAX, na.rm = TRUE),
    Tmin_mean = mean(T2M_MIN, na.rm = TRUE),
    DTR_mean  = mean(DTR, na.rm = TRUE),
    TX90p     = mean(TX90, na.rm = TRUE) * 100,
    TN90p     = mean(TN90, na.rm = TRUE) * 100,
    TR20_days = sum(TR20, na.rm = TRUE),
    TR23_days = sum(TR23, na.rm = TRUE),
    TR25_days = sum(TR25, na.rm = TRUE),
    .groups   = "drop"
  ) %>%
  dplyr::arrange(province, year)

# ------------------------------------------------------------------------------
# 3. Helper Functions: Sen, MK, Pettitt & Block Bootstrap CI for A
# ------------------------------------------------------------------------------
sen_pair <- function(x, y) {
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

get_trend_pt <- function(x, yrs) {
  mk <- trend::mk.test(x)
  ss <- trend::sens.slope(x)
  pt <- trend::pettitt.test(x)
  cp <- as.integer(pt$estimate[1])
  cp <- max(1L, min(length(x), cp))
  list(
    mean_val  = mean(x, na.rm = TRUE),
    mk_tau    = as.numeric(mk$estimates["tau"]),
    mk_p      = as.numeric(mk$p.value),
    sen_dec   = as.numeric(ss$estimates)[1] * 10,
    bp_year   = as.integer(yrs[cp]),
    bp_p      = as.numeric(pt$p.value[1]),
    pre_mean  = mean(x[seq_len(cp)], na.rm = TRUE),
    post_mean = if (cp < length(x)) mean(x[(cp + 1L):length(x)], na.rm = TRUE) else NA_real_
  )
}

boot_A_ci <- function(tmax, tmin, yrs, B = 1000L, L = 3L, seed = 2026L) {
  set.seed(seed)
  n <- length(yrs)
  n_blocks <- ceiling(n / L)
  max_start <- n - L + 1L
  boot_A <- numeric(B)
  for (b in seq_len(B)) {
    starts <- sample.int(max_start, size = n_blocks, replace = TRUE)
    idx <- unlist(lapply(starts, function(s) s:(s + L - 1L)))[seq_len(n)]
    boot_A[b] <- (sen_pair(tmin[idx], yrs) - sen_pair(tmax[idx], yrs)) * 10
  }
  c(
    ci_low = as.numeric(stats::quantile(boot_A, 0.025, na.rm = TRUE)),
    ci_hi  = as.numeric(stats::quantile(boot_A, 0.975, na.rm = TRUE))
  )
}

# ------------------------------------------------------------------------------
# 4. Build Master Comparison Matrix Across All 9 Provinces
# ------------------------------------------------------------------------------
master_rows <- vector("list", length(province_levels))

for (i in seq_along(province_levels)) {
  pv <- province_levels[i]
  sub_a <- annual_df %>% dplyr::filter(province == pv) %>% dplyr::arrange(year)
  yrs <- sub_a$year
  
  r_tmax <- get_trend_pt(sub_a$Tmax_mean, yrs)
  r_tmin <- get_trend_pt(sub_a$Tmin_mean, yrs)
  r_dtr  <- get_trend_pt(sub_a$DTR_mean,  yrs)
  r_tx90 <- get_trend_pt(sub_a$TX90p,     yrs)
  r_tn90 <- get_trend_pt(sub_a$TN90p,     yrs)
  r_tr20 <- get_trend_pt(sub_a$TR20_days, yrs)
  r_tr23 <- get_trend_pt(sub_a$TR23_days, yrs)
  r_tr25 <- get_trend_pt(sub_a$TR25_days, yrs)
  
  A_dec <- r_tmin$sen_dec - r_tmax$sen_dec
  ci_A  <- boot_A_ci(sub_a$Tmax_mean, sub_a$Tmin_mean, yrs, B = N_BOOT_S10, L = BLOCK_LEN_S10, seed = 2026L + i)
  
  master_rows[[i]] <- data.frame(
    province         = pv,
    Tmax_mean_C      = round(r_tmax$mean_val, 2),
    Tmin_mean_C      = round(r_tmin$mean_val, 2),
    DTR_mean_C       = round(r_dtr$mean_val,  2),
    Tmax_sen_dec     = round(r_tmax$sen_dec,  3),
    Tmax_mk_p        = round(r_tmax$mk_p,     4),
    Tmin_sen_dec     = round(r_tmin$sen_dec,  3),
    Tmin_mk_p        = round(r_tmin$mk_p,     4),
    DTR_sen_dec      = round(r_dtr$sen_dec,   3),
    DTR_mk_p         = round(r_dtr$mk_p,      4),
    A_sen_dec        = round(A_dec,           3),
    A_ci95_low       = round(ci_A["ci_low"],  3),
    A_ci95_high      = round(ci_A["ci_hi"],   3),
    TX90p_sen_dec    = round(r_tx90$sen_dec,  3),
    TN90p_sen_dec    = round(r_tn90$sen_dec,  3),
    TR20_sen_dec     = round(r_tr20$sen_dec,  2),
    TR23_sen_dec     = round(r_tr23$sen_dec,  2),
    TR25_sen_dec     = round(r_tr25$sen_dec,  2),
    bp_Tmax          = r_tmax$bp_year,
    bp_Tmin          = r_tmin$bp_year,
    bp_DTR           = r_dtr$bp_year,
    bp_gap_min_max   = abs(r_tmin$bp_year - r_tmax$bp_year),
    stringsAsFactors = FALSE
  )
}

master_tbl <- dplyr::bind_rows(master_rows) %>%
  dplyr::mutate(
    rank_fastest_Tmax    = rank(-Tmax_sen_dec, ties.method = "min"),
    rank_fastest_Tmin    = rank(-Tmin_sen_dec, ties.method = "min"),
    rank_steepest_DTR_dc = rank(DTR_sen_dec,  ties.method = "min"),  # 1 = most negative (largest decrease)
    rank_fastest_TN90p   = rank(-TN90p_sen_dec, ties.method = "min"),
    province             = factor(province, levels = province_levels)
  )

# Top rankings table
top_rankings <- data.frame(
  Category = c(
    "Fastest Daytime Warming (Tmax Sen)",
    "Fastest Nocturnal Warming (Tmin Sen)",
    "Strongest DTR Decrease (DTR Sen)",
    "Fastest Warm-Night Surge (TN90p Sen)",
    "Highest Nocturnal Asymmetry (A = Sen[Tmin] - Sen[Tmax])"
  ),
  Rank1_Province = c(
    as.character(master_tbl$province[which.max(master_tbl$Tmax_sen_dec)]),
    as.character(master_tbl$province[which.max(master_tbl$Tmin_sen_dec)]),
    as.character(master_tbl$province[which.min(master_tbl$DTR_sen_dec)]),
    as.character(master_tbl$province[which.max(master_tbl$TN90p_sen_dec)]),
    as.character(master_tbl$province[which.max(master_tbl$A_sen_dec)])
  ),
  Rank1_Value = c(
    sprintf("%.3f C/dec", max(master_tbl$Tmax_sen_dec)),
    sprintf("%.3f C/dec", max(master_tbl$Tmin_sen_dec)),
    sprintf("%.3f C/dec", min(master_tbl$DTR_sen_dec)),
    sprintf("%.3f %%d/dec", max(master_tbl$TN90p_sen_dec)),
    sprintf("%.3f C/dec", max(master_tbl$A_sen_dec))
  ),
  Rank2_Province = c(
    as.character(master_tbl$province[order(-master_tbl$Tmax_sen_dec)[2]]),
    as.character(master_tbl$province[order(-master_tbl$Tmin_sen_dec)[2]]),
    as.character(master_tbl$province[order(master_tbl$DTR_sen_dec)[2]]),
    as.character(master_tbl$province[order(-master_tbl$TN90p_sen_dec)[2]]),
    as.character(master_tbl$province[order(-master_tbl$A_sen_dec)[2]])
  ),
  stringsAsFactors = FALSE
)

bp_comp <- master_tbl %>%
  dplyr::select(province, bp_Tmax, bp_Tmin, bp_DTR, bp_gap_min_max, A_sen_dec, DTR_sen_dec)

# Z-score profiles for multi-metric heatmap
z_cols <- c("Tmax_sen_dec", "Tmin_sen_dec", "DTR_sen_dec", "A_sen_dec", "TX90p_sen_dec", "TN90p_sen_dec", "TR20_sen_dec", "TR25_sen_dec")
z_tbl <- master_tbl %>%
  dplyr::select(province, dplyr::all_of(z_cols)) %>%
  dplyr::mutate(dplyr::across(-province, ~ round(as.numeric(scale(.x)), 2)))

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook & CSV Tables
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
hdr <- openxlsx::createStyle(
  fontName = "Calibri", fontSize = 11, textDecoration = "bold",
  fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

sheets_s10 <- list(
  "Master_Comparison_Matrix" = master_tbl,
  "Top_Rankings_Summary"     = top_rankings,
  "Breakpoints_Comparison"   = bp_comp,
  "Z_Score_Profiles"         = z_tbl
)

for (nm in names(sheets_s10)) {
  openxlsx::addWorksheet(wb, nm)
  openxlsx::writeData(wb, nm, sheets_s10[[nm]], borders = "columns")
  openxlsx::addStyle(wb, nm, hdr, rows = 1, cols = seq_len(ncol(sheets_s10[[nm]])), gridExpand = TRUE)
  openxlsx::setColWidths(wb, nm, cols = seq_len(ncol(sheets_s10[[nm]])), widths = "auto")
  write.csv(sheets_s10[[nm]], file.path(tab_dir, paste0(nm, ".csv")), row.names = FALSE)
}

xlsx_path <- file.path(tab_dir, paste0("Stage10_Interprovincial_Comparison_", run_stamp, ".xlsx"))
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

# Figure 1: Z-score master heatmap
z_long <- z_tbl %>%
  tidyr::pivot_longer(-province, names_to = "metric", values_to = "z_val") %>%
  dplyr::mutate(
    metric = factor(
      metric,
      levels = z_cols,
      labels = c("Tmax Sen", "Tmin Sen", "DTR Sen", "Asym A", "TX90p Sen", "TN90p Sen", "TR20 Sen", "TR25 Sen")
    )
  )

p_heat <- ggplot(z_long, aes(x = metric, y = province, fill = z_val)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.1f", z_val)), size = 3.0, color = "grey10") +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", midpoint = 0) +
  labs(
    title    = "Standardized Interprovincial Comparison Matrix (1981-2025)",
    subtitle = "Z-scores across 9 provinces of Southeastern Turkiye (red = above regional mean, blue = below)",
    x = NULL, y = NULL, fill = "Z-score"
  ) +
  theme_pub(10.5) +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

# Figure 2: Multi-panel ranked comparison
rank_long <- master_tbl %>%
  dplyr::select(province, Tmax_sen_dec, Tmin_sen_dec, DTR_sen_dec, TN90p_sen_dec) %>%
  tidyr::pivot_longer(-province, names_to = "metric", values_to = "val") %>%
  dplyr::mutate(
    metric = factor(
      metric,
      levels = c("Tmax_sen_dec", "Tmin_sen_dec", "DTR_sen_dec", "TN90p_sen_dec"),
      labels = c("Tmax Sen (C/dec)", "Tmin Sen (C/dec)", "DTR Sen (C/dec)", "TN90p Sen (%d/dec)")
    )
  )

p_rank <- ggplot(rank_long, aes(x = reorder(province, val), y = val, fill = metric)) +
  geom_col(width = 0.68) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey35") +
  coord_flip() +
  facet_wrap(~metric, scales = "free_x", nrow = 2) +
  labs(
    title    = "Ranked Comparison of Warming Rates, DTR Shifts, and Warm Nights",
    subtitle = "9 provinces of Southeastern Turkiye (1981-2025)",
    x = NULL, y = "Trend Magnitude"
  ) +
  theme_pub(10) +
  guides(fill = "none")

# Figure 3: Breakpoint alignment matrix
bp_long <- bp_comp %>%
  dplyr::select(province, bp_Tmax, bp_Tmin, bp_DTR) %>%
  tidyr::pivot_longer(-province, names_to = "series", values_to = "bp_year") %>%
  dplyr::mutate(series = factor(series, levels = c("bp_Tmax", "bp_Tmin", "bp_DTR"),
                                labels = c("Tmax Break", "Tmin Break", "DTR Break")))

p_bp_cmp <- ggplot(bp_long, aes(x = bp_year, y = province, color = series)) +
  geom_point(size = 3.8, position = position_dodge(width = 0.45)) +
  scale_color_manual(values = c("Tmax Break" = "#E66101", "Tmin Break" = "#B2182B", "DTR Break" = "#2166AC")) +
  scale_x_continuous(breaks = seq(1985, 2025, by = 5), limits = c(1982, 2024)) +
  labs(
    title    = "Interprovincial Comparison of Pettitt Change-Point Years (1981-2025)",
    subtitle = "Alignment of daytime, nighttime, and DTR regime shifts across 9 provinces",
    x = "Breakpoint Year", y = NULL, color = NULL
  ) +
  theme_pub(11)

fig1_path <- file.path(fig_dir, "01_interprovincial_master_heatmap.png")
fig2_path <- file.path(fig_dir, "02_ranked_warming_and_dtr_panel.png")
fig3_path <- file.path(fig_dir, "03_breakpoint_alignment_matrix.png")

ggsave(fig1_path, p_heat,   width = 10.5, height = 6.2, dpi = 300)
ggsave(fig2_path, p_rank,   width = 11.5, height = 7.6, dpi = 300)
ggsave(fig3_path, p_bp_cmp, width = 10.2, height = 5.8, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Open Outputs in Separate Windows
# ------------------------------------------------------------------------------
if (isTRUE(AUTO_OPEN_WINDOWS)) {
  if (interactive()) {
    print(p_heat)
    dev.new(noRStudioGD = FALSE); print(p_rank)
    dev.new(noRStudioGD = FALSE); print(p_bp_cmp)
  }
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(stage10_dir, mustWork = FALSE))
    shell.exec(normalizePath(xlsx_path,   mustWork = FALSE))
    shell.exec(normalizePath(fig1_path,   mustWork = FALSE))
  }
}

message("Stage 10 completed. Folder: ", stage10_dir)
message("Excel workbook: ", xlsx_path)