# =============================================================================
# run_synthetic.R: runs the code of both layers on the synthetic dataset and compares the results with expected/
# -----------------------------------------------------------------------------
# 1. First layer: computes the 1043 cells of S3-S5 Table with the OMOP translation of the rules.
# 2. Second layer: runs each specification with ../layer2/engine/engine.R and MEPRAM_REFERENCE=omop.
# It ends with status 1 if any cell differs from expected/ or any query fails.
# Environment variables: OMOP_DB, OMOP_USER, OMOP_PASSWORD (OMOP_HOST, OMOP_PORT, OMOP_SCHEMA).
# Usage: Rscript synthetic/run_synthetic.R <output_folder> [all | specification ...]
#   Default: white_box. A specification is a folder of layer2/specifications/, such as cycle1/analyst1_black.
# =============================================================================
local({
  a <- commandArgs(FALSE); f <- sub("^--file=", "", a[startsWith(a, "--file=")])
  HERE <<- normalizePath(dirname(f), winslash = "/")
})
PKG_ROOT <- normalizePath(file.path(HERE, "..", "layer1"), winslash = "/", mustWork = TRUE)
LAYER2 <- normalizePath(file.path(HERE, "..", "layer2"), winslash = "/", mustWork = TRUE)
for (f in c("utils.R", "source_raw.R", "source_omop.R", "tables.R")) source(file.path(PKG_ROOT, "R", f))
args <- commandArgs(TRUE)
if (length(args) < 1) stop("Usage: run_synthetic.R <output_folder> [all | specification ...]")
dir.create(args[1], recursive = TRUE, showWarnings = FALSE)
OUT <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
KEY <- c("appendix", "section", "row", "column", "statistic")
e1 <- fread(file.path(HERE, "expected", "layer1_cells.csv"), colClasses = list(character = "shown"), encoding = "UTF-8")
e2 <- fread(file.path(HERE, "expected", "layer2_cells.csv"), colClasses = "character", encoding = "UTF-8")
specs <- if (length(args) == 1) "white_box" else if (identical(args[2], "all")) setdiff(names(e2), c("row_id", "column", "statistic")) else args[-1]
unknown <- setdiff(specs, names(e2))
if (length(unknown)) stop("Unknown specification: ", paste(unknown, collapse = ", "))

# --- First layer -----------------------------------------------------------------------------------------------------
ref <- read_reference()
omop <- load_omop(ref$rules)
if (!all(grepl("^SYN-", omop$persons$pid))) stop("The database does not hold the synthetic dataset (person_source_value SYN-...)")
x <- compute_tables(omop, ref)[, c(KEY, "value", "shown"), with = FALSE]
x[, shown := trimws(shown)]                                                 # a p of 1 is padded with spaces
fwrite(x, file.path(OUT, "layer1_cells.csv"))
m <- merge(x, e1, by = KEY, suffixes = c("", "_expected"))
stopifnot(nrow(m) == nrow(e1), nrow(m) == nrow(x))
# As in the first layer: every cell must print the same, and exact values agree within a relative difference of 1e-9.
# Interquartile ranges have no single exact value.
bad <- m[shown != shown_expected | is.na(value) != is.na(value_expected) |
           (!is.na(value) & abs(value - value_expected) > 1e-9 * pmax(abs(value_expected), 1e-300))]
if (nrow(bad)) fwrite(bad, file.path(OUT, "layer1_differences.csv"))
log_line("First layer: %d of %d cells as expected", nrow(m) - nrow(bad), nrow(m))
ok <- nrow(bad) == 0

# --- Second layer ----------------------------------------------------------------------------------------------------
Sys.setenv(MEPRAM_REFERENCE = "omop")
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
summ <- rbindlist(lapply(specs, function(s) {
  o <- file.path(OUT, s); dir.create(o, recursive = TRUE, showWarnings = FALSE)
  unlink(file.path(o, c("cells.csv", "execution.csv")))                     # left by an earlier run
  st <- system2(rscript, shQuote(c(file.path(LAYER2, "engine", "engine.R"), file.path(LAYER2, "specifications", s), o)),
                stdout = file.path(o, "engine.log"), stderr = file.path(o, "engine.log"))
  if (st != 0) { log_line("%s: the engine stopped, see engine.log", s); return(data.table(specification = s, as_expected = 0L)) }
  z <- fread(file.path(o, "cells.csv"), colClasses = list(character = "shown_omop"), encoding = "UTF-8")[mode == "end_to_end"]
  q <- merge(z[, .(row_id, column, statistic, shown_omop)], e2[, c("row_id", "column", "statistic", s), with = FALSE],
             by = c("row_id", "column", "statistic"))
  stopifnot(nrow(q) == nrow(e2), nrow(z) == nrow(e2))
  r <- data.table(specification = s, figures_as_first_layer = z[type == "figure", sum(same_printed)],
                  p_as_first_layer = z[type == "p", sum(same_printed)],
                  files_with_error = fread(file.path(o, "execution.csv"))[!is.na(error) & error != "", .N],
                  cells = nrow(q), as_expected = sum(trimws(q$shown_omop) == trimws(q[[s]])))
  log_line("%s: %d of %d cells as expected; %d figures and %d p-values as in the first layer", s, r$as_expected, r$cells,
           r$figures_as_first_layer, r$p_as_first_layer)
  r
}), fill = TRUE)
fwrite(summ, file.path(OUT, "layer2_summary.csv"))
ok <- ok && all(summ$as_expected == nrow(e2)) && all(summ$files_with_error == 0)
cat(if (ok) "RESULT: as expected\n" else "RESULT: there are differences from expected/\n")
quit(status = if (ok) 0 else 1)
