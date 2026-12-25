# =============================================================================
# run_all.R
# Reproducibility check: the cells of S3-S5 Table of the MePRAM-Cohort article
# computed from the REDCap export and from the OMOP-CDM v5.4 instance loaded from
# it by the ETL, compared with each other.
#
# Usage (see README.md):
#   Rscript run_all.R
# Sources are used when available:
#   MEPRAM_RAW_CSV            path to the REDCap export
#   OMOP_DB, OMOP_USER,       database and credentials of the OMOP instance
#   OMOP_PASSWORD             (OMOP_HOST, OMOP_PORT and OMOP_SCHEMA default to
#                             localhost, 5432 and cdm)
#   MEPRAM_OUTPUT             output folder (default: output/ next to this script)
# Every file written contains aggregates only (counts, statistics, p-values).
# =============================================================================
local({
  a <- commandArgs(trailingOnly = FALSE)
  f <- sub("^--file=", "", a[startsWith(a, "--file=")])
  PKG_ROOT <<- if (length(f)) normalizePath(dirname(f[1]), winslash = "/") else normalizePath(".", winslash = "/")
})
for (f in c("utils.R", "source_raw.R", "source_omop.R", "tables.R", "compare.R"))
  source(file.path(PKG_ROOT, "R", f))

OUT <- Sys.getenv("MEPRAM_OUTPUT", file.path(PKG_ROOT, "output"))
dir.create(OUT, showWarnings = FALSE, recursive = TRUE)
write_out <- function(x, name) fwrite(x, file.path(OUT, name))
unlink(Sys.glob(file.path(OUT, "differences_from_expected_*.csv")))   # left by an earlier run
ref <- read_reference()
expected_cells <- fread(pkg_file("expected", "cells.csv"), colClasses = list(character = c("printed", "shown_raw", "shown_omop")),
                        encoding = "UTF-8")
provenance <- fread(pkg_file("expected", "provenance.csv"), colClasses = "character")
KEY <- c("appendix", "section", "row", "column", "statistic")

# Same values as the verified run in expected/cells.csv?
check_expected <- function(cells, src_name) {
  # Every cell must print the same; exact values must also agree (relative difference of at most 1e-9).
  e <- expected_cells[, c(KEY, paste0(c("shown_", "value_"), src_name), paste0("value_", src_name, "_exact")), with = FALSE]
  setnames(e, c(KEY, "shown_exp", "value_exp", "exact"))
  x <- merge(cells, e, by = KEY)
  stopifnot(nrow(x) == nrow(cells))
  bad <- x[shown != shown_exp |
           (exact == TRUE & (is.na(value) | abs(value - value_exp) > 1e-9 * pmax(abs(value_exp), 1e-300)))]
  log_line("%s: %d of %d cells equal to expected/cells.csv", src_name, nrow(x) - nrow(bad), nrow(x))
  if (nrow(bad)) write_out(bad, sprintf("differences_from_expected_%s.csv", src_name))
  nrow(bad) == 0
}
results <- list(); verdict <- list()

# --- REDCap export ---------------------------------------------------------------------------------
raw_path <- Sys.getenv("MEPRAM_RAW_CSV")
if (nzchar(raw_path)) {
  log_line("Reading the REDCap export")
  raw <- load_raw(raw_path, ref$rules)
  exp_md5 <- provenance[item == "raw_csv_md5"]$value
  if (raw$md5 != exp_md5) log_line("WARNING: md5 of the export is %s; the verified run used %s", raw$md5, exp_md5)
  results$raw <- compute_tables(raw, ref)
  verdict$raw <- check_expected(results$raw, "raw")
} else log_line("MEPRAM_RAW_CSV is not set: the REDCap export is skipped")

# --- OMOP instance -----------------------------------------------------------------------------------
if (nzchar(Sys.getenv("OMOP_USER"))) {
  log_line("Reading the OMOP instance")
  omop <- load_omop(ref$rules)
  write_out(omop$metadata, "omop_metadata.csv")
  results$omop <- compute_tables(omop, ref)
  verdict$omop <- check_expected(results$omop, "omop")
} else log_line("OMOP_USER is not set: the OMOP instance is skipped")

if (!length(results)) stop("No source available: set MEPRAM_RAW_CSV and/or OMOP_USER and OMOP_PASSWORD")

# --- Comparisons -------------------------------------------------------------------------------------
cmp <- rbindlist(lapply(results, compare_reference, ref = ref))
write_out(cmp[, c("source", KEY, "row_order", "printed", "shown", "value", "status", "same_side_0.05"), with = FALSE],
          "cells_vs_tables.csv")
summ <- summarise_comparison(cmp)
write_out(summ, "summary_vs_tables.csv")
# Every cell as each source prints it, next to the value printed in the article.
tab2 <- ref$tables[, .(appendix, section, row, row_order, column, statistic, printed_article = printed)]
for (s in names(results)) {
  x <- results[[s]][, .(appendix, section, row, column, statistic, shown)]
  setnames(x, "shown", paste0("shown_", s))
  tab2 <- merge(tab2, x, by = KEY, all.x = TRUE, sort = FALSE)
}
setorder(tab2, appendix, row_order, column)
write_out(tab2, "tables.csv")
if (all(c("raw", "omop") %in% names(results))) {
  rvo <- compare_sources(results$raw, results$omop)
  write_out(rvo, "raw_vs_omop_cells.csv")
  rvo_s <- rvo[, .(cells = .N, same_value = sum(same_value), same_as_printed = sum(same_shown)), keyby = .(appendix, type)]
  write_out(rvo_s, "summary_raw_vs_omop.csv")
  conc <- concordance(raw, omop)
  write_out(conc$binary, "concordance_binary_rows.csv")
  write_out(conc$continuous, "concordance_continuous.csv")
  write_out(conc$isolates, "concordance_isolates.csv")
}
writeLines(c(capture.output(sessionInfo()), "", sprintf("Run: %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"))),
           file.path(OUT, "session_info.txt"))

# --- Report ------------------------------------------------------------------------------------------
options(width = 160)
cat("\nCells equal to the value printed in S3-S5 Table of the article (informative; appendix 0 = all):\n")
print(summ[, .(source, type, appendix, cells, match, no_match)])
if (exists("rvo_s")) {
  cat("\nRaw vs OMOP, cell by cell:\n"); print(rvo_s)
  cat("\nRaw vs OMOP, person by person (", conc$linked, " persons linked):\n", sep = "")
  cat("  binary rows with full agreement:", sum(conc$binary$raw_only + conc$binary$omop_only == 0), "of", nrow(conc$binary), "\n")
  print(conc$continuous); print(conc$isolates)
}
cat("\nSame results as the verified run (expected/cells.csv):",
    paste(sprintf("%s %s", names(verdict), ifelse(unlist(verdict), "yes", "NO")), collapse = "; "), "\n")
cat("Output written to", OUT, "\n")
if (!all(unlist(verdict))) quit(save = "no", status = 1)
