# ==============================================================================
# Stage 2: Data Quality Control & Preprocessing (SE Turkiye, 1981-2025)
# Author : Ahmet Solmaz
# Input  : cache_raw/nasa_power_<Province>_1981_2025.csv (or interactive file)
# Output : QC workbook (.xlsx), flagged rows (.csv), clean daily series (.rds)
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(openxlsx)
})

# ------------------------------------------------------------------------------
# 1. Paths & Expected Provinces
# ------------------------------------------------------------------------------
base_out  <- file.path(getwd(), "SE_Turkiye_DTR_Asymmetry_1981_2025")
cache_dir <- file.path(base_out, "cache_raw")
qc_dir    <- file.path(base_out, "qc_stage2")
dir.create(qc_dir, recursive = TRUE, showWarnings = FALSE)

provinces_expected <- c(
  "Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
  "Mardin", "Siirt", "Sanliurfa", "Sirnak"
)

start_date <- as.Date("1981-01-01")
end_date   <- as.Date("2025-12-31")
full_dates <- seq.Date(start_date, end_date, by = "day")

# ------------------------------------------------------------------------------
# 2. Load Cached Province Files (Fallback: Interactive File Selection)
# ------------------------------------------------------------------------------
cache_files <- list.files(cache_dir, pattern = "^nasa_power_.*\\.csv$", full.names = TRUE)

if (length(cache_files) > 0) {
  message("Loading cached province CSV files from: ", cache_dir)
  raw_df <- dplyr::bind_rows(lapply(cache_files, function(f) {
    df <- read.csv(f, stringsAsFactors = FALSE)
    df$source_file <- basename(f)
    df
  }))
} else {
  message("No cache_raw files found. Select daily CSV/XLSX interactively...")
  chosen <- file.choose()
  raw_df <- if (grepl("\\.xlsx$", chosen, ignore.case = TRUE)) {
    openxlsx::read.xlsx(chosen)
  } else {
    read.csv(chosen, stringsAsFactors = FALSE)
  }
  raw_df$source_file <- basename(chosen)
}

raw_df <- raw_df %>%
  dplyr::mutate(
    province = trimws(as.character(province)),
    date     = as.Date(date),
    T2M_MAX  = suppressWarnings(as.numeric(T2M_MAX)),
    T2M_MIN  = suppressWarnings(as.numeric(T2M_MIN))
  )

# ------------------------------------------------------------------------------
# 3. Duplicate & Sentinel Checks
# ------------------------------------------------------------------------------
dup_rows <- raw_df %>%
  dplyr::count(province, date, name = "n_rows") %>%
  dplyr::filter(n_rows > 1)

sentinel_rows <- raw_df %>%
  dplyr::filter(
    is.na(T2M_MAX) | is.na(T2M_MIN) |
      T2M_MAX <= -900 | T2M_MIN <= -900 |
      T2M_MAX < -50   | T2M_MAX > 60 |
      T2M_MIN < -55   | T2M_MIN > 45
  )

# Clean sentinel values before calendar alignment
raw_clean_vals <- raw_df %>%
  dplyr::mutate(
    T2M_MAX = ifelse(!is.na(T2M_MAX) & T2M_MAX <= -900, NA_real_, T2M_MAX),
    T2M_MIN = ifelse(!is.na(T2M_MIN) & T2M_MIN <= -900, NA_real_, T2M_MIN)
  ) %>%
  dplyr::arrange(province, date) %>%
  dplyr::distinct(province, date, .keep_all = TRUE)

# ------------------------------------------------------------------------------
# 4. Full Calendar Grid Alignment & Missing Date Audit
# ------------------------------------------------------------------------------
prov_present <- sort(unique(na.omit(raw_clean_vals$province)))
missing_provs <- setdiff(provinces_expected, prov_present)
if (length(missing_provs) > 0) {
  warning("Missing provinces in input: ", paste(missing_provs, collapse = ", "))
}

grid_df <- tidyr::expand_grid(
  province = union(provinces_expected, prov_present),
  date     = full_dates
)

aligned_df <- grid_df %>%
  dplyr::left_join(
    raw_clean_vals %>% dplyr::select(province, date, T2M_MAX, T2M_MIN),
    by = c("province", "date")
  ) %>%
  dplyr::mutate(
    year = lubridate::year(date),
    inversion_flag = !is.na(T2M_MAX) & !is.na(T2M_MIN) & (T2M_MAX < T2M_MIN),
    missing_tmax   = is.na(T2M_MAX),
    missing_tmin   = is.na(T2M_MIN)
  )

inversion_rows <- aligned_df %>%
  dplyr::filter(inversion_flag) %>%
  dplyr::select(province, date, T2M_MAX, T2M_MIN)

# Swap inverted pairs ONLY if both are present and clearly inverted (logged in QC)
preprocessed_df <- aligned_df %>%
  dplyr::mutate(
    T2M_MAX_qc = ifelse(inversion_flag, T2M_MIN, T2M_MAX),
    T2M_MIN_qc = ifelse(inversion_flag, T2M_MAX, T2M_MIN),
    DTR        = T2M_MAX_qc - T2M_MIN_qc,
    Tmean_est  = (T2M_MAX_qc + T2M_MIN_qc) / 2,
    month      = lubridate::month(date),
    doy        = lubridate::yday(date),
    season     = dplyr::case_when(
      month %in% c(12, 1, 2) ~ "DJF",
      month %in% c(3, 4, 5)  ~ "MAM",
      month %in% c(6, 7, 8)  ~ "JJA",
      TRUE                   ~ "SON"
    )
  )

# ------------------------------------------------------------------------------
# 5. Province & Annual Completeness Summaries
# ------------------------------------------------------------------------------
prov_qc_summary <- preprocessed_df %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    total_expected_days = dplyr::n(),
    valid_tmax_days     = sum(!is.na(T2M_MAX_qc)),
    valid_tmin_days     = sum(!is.na(T2M_MIN_qc)),
    valid_both_days     = sum(!is.na(T2M_MAX_qc) & !is.na(T2M_MIN_qc)),
    pct_complete_both   = round((valid_both_days / total_expected_days) * 100, 3),
    inversion_count     = sum(inversion_flag),
    min_date_obs        = min(date[!is.na(T2M_MAX_qc) | !is.na(T2M_MIN_qc)], na.rm = TRUE),
    max_date_obs        = max(date[!is.na(T2M_MAX_qc) | !is.na(T2M_MIN_qc)], na.rm = TRUE),
    tmax_min_val        = suppressWarnings(min(T2M_MAX_qc, na.rm = TRUE)),
    tmax_max_val        = suppressWarnings(max(T2M_MAX_qc, na.rm = TRUE)),
    tmin_min_val        = suppressWarnings(min(T2M_MIN_qc, na.rm = TRUE)),
    tmin_max_val        = suppressWarnings(max(T2M_MIN_qc, na.rm = TRUE)),
    dtr_mean_qc         = round(mean(DTR, na.rm = TRUE), 3),
    .groups = "drop"
  )

annual_completeness <- preprocessed_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    n_days          = dplyr::n(),
    n_valid_both    = sum(!is.na(T2M_MAX_qc) & !is.na(T2M_MIN_qc)),
    pct_valid       = round((n_valid_both / n_days) * 100, 2),
    .groups = "drop"
  ) %>%
  dplyr::filter(pct_valid < 100)

# ------------------------------------------------------------------------------
# 6. Export QC Reports & Preprocessed Dataset
# ------------------------------------------------------------------------------
clean_daily_out <- preprocessed_df %>%
  dplyr::select(
    province, date, year, month, doy, season,
    T2M_MAX = T2M_MAX_qc,
    T2M_MIN = T2M_MIN_qc,
    DTR, Tmean_est, inversion_flag
  )

saveRDS(clean_daily_out, file.path(qc_dir, "clean_daily_SE_Turkiye_1981_2025.rds"))
write.csv(
  inversion_rows,
  file.path(qc_dir, "qc_inverted_tmax_tmin_rows.csv"),
  row.names = FALSE
)

wb_qc <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb_qc, "Province_QC_Summary")
openxlsx::writeData(wb_qc, "Province_QC_Summary", prov_qc_summary)

openxlsx::addWorksheet(wb_qc, "Duplicates_Check")
openxlsx::writeData(wb_qc, "Duplicates_Check", dup_rows)

openxlsx::addWorksheet(wb_qc, "Incomplete_Years")
openxlsx::writeData(wb_qc, "Incomplete_Years", annual_completeness)

openxlsx::addWorksheet(wb_qc, "Inverted_Pairs")
openxlsx::writeData(wb_qc, "Inverted_Pairs", inversion_rows)

openxlsx::saveWorkbook(
  wb_qc,
  file.path(qc_dir, "Stage2_QC_Report_1981_2025.xlsx"),
  overwrite = TRUE
)

print(prov_qc_summary)
message("Stage 2 complete. QC workbook saved in: ", qc_dir)