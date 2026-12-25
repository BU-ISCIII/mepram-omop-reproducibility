# =============================================================================
# engine.R: runs a specification (black, grey or white box, or vote) on the OMOP instance and evaluates it against the
# figures of S3-S5 Table computed from the REDCap export
# -----------------------------------------------------------------------------
# A specification is a folder with the common interface (../materials/BRIEF.md, section 5):
#   cohort.sql (person_id, index_date, sepsis, bc_positive), age.sql, rows/<row_id>.sql (person_id),
#   charlson.sql, sofa.sql (person_id, value), isolates.sql (isolate_id, person_id, organism_concept_id, aetiology,
#   mdro) and phenotypes.sql (isolate_id, phenotype).
# The cells are computed with the code of the first layer (../../layer1/R/tables.R), the same for both sources, and
# compared with its equivalence criteria. There are two modes of evaluation:
#   end_to_end      groups and rows come from the specification;
#   source_groups   groups come from the REDCap export (person_source_value = record_id), which separates the errors of
#                   the rows from the errors in the definition of the groups.
# The comparison patient by patient uses the same link. Only aggregates (counts and statistics) are written.
# Each statement runs in a read-only transaction with a limit of 43200 s, 1 GB of work_mem and no parallel workers
# within the query. These settings change the execution plan, not what a query returns.
# The reference is the REDCap export. With MEPRAM_REFERENCE=omop, the reference is the OMOP translation of the first layer on
# the same instance, for databases without an export, such as the synthetic dataset (../../synthetic/README.md). In that case
# "export" and "raw" in the output stand for that reference.
# Environment variables: MEPRAM_RAW_CSV (or MEPRAM_REFERENCE=omop), OMOP_DB, OMOP_SCHEMA, OMOP_USER, OMOP_PASSWORD (OMOP_HOST, OMOP_PORT).
# Usage: Rscript layer2/engine/engine.R <specification_folder> <output_folder>   (the label is the name of the output folder)
# =============================================================================
local({
  a <- commandArgs(FALSE); f <- sub("^--file=", "", a[startsWith(a, "--file=")])
  LAYER2 <<- normalizePath(file.path(dirname(f), ".."), winslash = "/")
})
PKG_ROOT <- normalizePath(file.path(LAYER2, "..", "layer1"), winslash = "/", mustWork = TRUE)
for (f in c("utils.R", "source_raw.R", "source_omop.R", "tables.R", "compare.R")) source(file.path(PKG_ROOT, "R", f))

# A specification may return empty rows: tests without data give p = NA instead of stopping the run.
chisq.test <- function(...) tryCatch(stats::chisq.test(...), error = function(e) list(p.value = NA_real_))
kruskal.test <- function(...) tryCatch(stats::kruskal.test(...), error = function(e) list(p.value = NA_real_))
quantile <- function(x, ...) if (all(is.na(x)) || !length(x)) c(NA_real_, NA_real_) else stats::quantile(x, ..., na.rm = TRUE)

args <- commandArgs(TRUE)
SPEC <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
OUT <- args[2]
LABEL <- basename(OUT)
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)
wr <- function(x, name) fwrite(x, file.path(OUT, name))
SCHEMA <- Sys.getenv("OMOP_SCHEMA", "cdm")
KEY <- c("appendix", "section", "row", "column", "statistic")
AET <- c("Escherichia coli", "Klebsiella pneumoniae", "Staphylococcus aureus", "Pseudomonas aeruginosa",
         "Streptococcus pneumoniae", "Other Enterobacterales", "Other bacteria")

ref <- read_reference()
ROWS <- fread(file.path(LAYER2, "materials", "inputs", "rows.csv"), encoding = "UTF-8")
ROWS[, `:=`(appendix = as.integer(substr(row_id, 2, 2)), row_order = as.integer(sub("^s[0-9]_", "", row_id)))]
ROWS <- merge(ROWS, ref$rules[, .(appendix, row_order, rsection = section, rrow = row, kind_ref = kind)],
              by = c("appendix", "row_order"))
stopifnot(nrow(ROWS) == 105, all(ROWS$kind == ROWS$kind_ref))

# --- Reference: REDCap export with the rules of the first layer ----------------------------------------------------
REFERENCE <- Sys.getenv("MEPRAM_REFERENCE", "export")
if (!REFERENCE %in% c("export", "omop")) stop("MEPRAM_REFERENCE must be export (the default) or omop")
if (REFERENCE == "omop") {
  log_line("Reference: OMOP translation of the first layer on this instance, not the REDCap export")
  raw <- load_omop(ref$rules); raw$md5 <- "none: the reference is the OMOP translation of the first layer"
} else {
  if (!nzchar(Sys.getenv("MEPRAM_RAW_CSV"))) stop("Set MEPRAM_RAW_CSV, or MEPRAM_REFERENCE=omop if there is no REDCap export")
  log_line("Reading the REDCap export")
  raw <- load_raw(Sys.getenv("MEPRAM_RAW_CSV"), ref$rules)
}
raw_cells <- compute_tables(raw, ref)

# --- Execution of the specification ----------------------------------------------------------------------------------
con <- omop_connect()
on.exit(DBI::dbDisconnect(con), add = TRUE)
runs <- list()
run_spec <- function(rel) {
  f <- file.path(SPEC, rel)
  if (!file.exists(f)) { runs[[rel]] <<- data.table(file = rel, rows = NA_integer_, seconds = NA_real_, error = "missing file", md5 = NA); return(NULL) }
  sql <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  sql <- sub(";\\s*$", "", sql)
  sql <- gsub("@cdm", SCHEMA, sql, fixed = TRUE)
  t0 <- Sys.time()
  r <- tryCatch({
    DBI::dbBegin(con)
    DBI::dbExecute(con, "set transaction read only")
    DBI::dbExecute(con, "set local statement_timeout = '43200s'")
    DBI::dbExecute(con, "set local work_mem = '1GB'")
    DBI::dbExecute(con, "set local max_parallel_workers_per_gather = 0")
    x <- as.data.table(DBI::dbGetQuery(con, sql))
    DBI::dbRollback(con)
    x
  }, error = function(e) { try(DBI::dbRollback(con), silent = TRUE); e })
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  err <- if (inherits(r, "error")) conditionMessage(r) else NA_character_
  runs[[rel]] <<- data.table(file = rel, rows = if (is.na(err)) nrow(r) else NA_integer_, seconds = round(secs, 2),
                             error = err, md5 = unname(tools::md5sum(f)))
  if (is.na(err)) { setnames(r, tolower(names(r))); r } else NULL
}

log_line("Running specification %s (%s)", LABEL, SPEC)
link <- as.data.table(DBI::dbGetQuery(con, sprintf("select person_id, person_source_value from %s.person", SCHEMA)))
coh <- run_spec("cohort.sql")
if (is.null(coh)) stop("cohort.sql could not be run: ", runs[["cohort.sql"]]$error)
coh <- unique(coh[, .(person_id = as.numeric(person_id), sepsis = as.integer(sepsis), bc_positive = as.integer(bc_positive))])
dups_coh <- coh[, .N, by = person_id][N > 1, .N]
coh <- coh[, .(sepsis = max(sepsis, na.rm = TRUE), bc_positive = max(bc_positive, na.rm = TRUE)), by = person_id]
coh[is.infinite(sepsis), sepsis := 0L][is.infinite(bc_positive), bc_positive := 0L]
coh[link, on = "person_id", pid := i.person_source_value]
setorder(coh, person_id)
clin_group <- function(s, b) factor(fifelse(s == 1, fifelse(b == 1, GROUPS[1], GROUPS[2]), fifelse(b == 1, GROUPS[3], GROUPS[4])), levels = GROUPS)
coh[, group := clin_group(sepsis, bc_positive)]

B <- list(); failed_rows <- character()
for (i in which(ROWS$kind == "binary")) {
  r <- ROWS[i]
  x <- run_spec(file.path("rows", paste0(r$row_id, ".sql")))
  if (is.null(x) || !"person_id" %in% names(x)) { failed_rows <- c(failed_rows, r$row_id); ids <- numeric() }
  else ids <- as.numeric(x$person_id)
  B[[row_key(r$rsection, r$rrow)]] <- as.integer(coh$person_id %in% ids)
}
person_value <- function(rel, value_col) {
  x <- run_spec(rel)
  res <- list(v = rep(NA_real_, nrow(coh)), multiple = NA_integer_)
  if (is.null(x)) return(res)
  x <- unique(x[, .(person_id = as.numeric(person_id), v = as.numeric(get(value_col)))])
  x <- x[!is.na(v)]
  res$multiple <- x[, .N, by = person_id][N > 1, .N]
  x <- x[, .(v = mean(v)), by = person_id]           # if a person has several distinct values, their mean (reported)
  res$v <- x$v[match(coh$person_id, x$person_id)]
  res
}
age <- person_value("age.sql", "age"); cha <- person_value("charlson.sql", "value"); sof <- person_value("sofa.sql", "value")

iso <- run_spec("isolates.sql"); phe <- run_spec("phenotypes.sql")
iso_info <- list()
if (is.null(iso)) iso <- data.table(isolate_id = character(), person_id = numeric(), organism_concept_id = numeric(),
                                     aetiology = character(), mdro = integer())
iso <- iso[, .(iso_id = as.character(isolate_id), person_id = as.numeric(person_id), org = as.numeric(organism_concept_id),
               aet = as.character(aetiology), mdr = as.integer(as.integer(mdro) == 1))]
iso_info$rows_returned <- nrow(iso)
iso_info$repeated_isolate_id <- nrow(iso) - uniqueN(iso$iso_id)
iso <- unique(iso, by = "iso_id")
iso_info$invalid_aetiology <- iso[!aet %in% AET, .N]
iso[!aet %in% AET, aet := "Other bacteria"]
iso[is.na(mdr), mdr := 0L]
orgs <- unique(iso$org[!is.na(iso$org)])
cod <- data.table(concept_id = numeric(), concept_code = character())
if (length(orgs)) cod <- as.data.table(DBI::dbGetQuery(con, sprintf(
  "select concept_id, concept_code from %s.concept where concept_id in (%s)", SCHEMA, paste(orgs, collapse = ","))))
iso[, organism_code := NA_character_]
iso[cod, on = c(org = "concept_id"), organism_code := i.concept_code]
iso[is.na(organism_code), organism_code := paste0("concept:", org)]
phe <- if (is.null(phe)) data.table(iso_id = character(), k = integer()) else
  phe[, .(iso_id = as.character(isolate_id), k = as.integer(phenotype))]
iso_info$phenotypes_of_other_isolates <- phe[!iso_id %in% iso$iso_id, .N]
for (k in 1:12) iso[, (sprintf("f%d", k)) := as.integer(iso_id %in% phe[k == ..k]$iso_id)]

# Source object with the groups of the specification (end to end) or with those of the export (source groups)
build_source <- function(groups, label) {
  i2 <- copy(iso)
  i2[, group := groups[match(person_id, coh$person_id)]]
  i2[, pid := coh$pid[match(person_id, coh$person_id)]]
  outside <- i2[is.na(group) | !as.character(group) %in% BC_GROUPS, .N]
  i2 <- i2[!is.na(group) & as.character(group) %in% BC_GROUPS]
  i2[, grp := factor(as.character(group), levels = BC_GROUPS)]
  src <- list(name = label, persons = data.table(pid = coh$pid, group = groups), binary = B,
              continuous = list(age = age$v, charlson = cha$v, sofa = sof$v),
              isolates = i2[, c("pid", "iso_id", "grp", "organism_code", "aet", "mdr", sprintf("f%d", 1:12)), with = FALSE])
  attr(src, "isolates_outside") <- outside
  src
}
fwrite(rbindlist(runs), file.path(OUT, "execution.csv"))
log_line("%d files run (%d with errors); cohort of %d persons; %d isolates", length(runs),
         sum(!is.na(rbindlist(runs)$error)), nrow(coh), nrow(iso))
spec_src <- build_source(coh$group, LABEL)
groups_raw <- raw$persons$group[match(coh$pid, raw$persons$pid)]
if (anyNA(groups_raw)) log_line("WARNING: %d persons of the cohort of the specification are not in the export", sum(is.na(groups_raw)))
groups_raw2 <- groups_raw; groups_raw2[is.na(groups_raw2)] <- GROUPS[4]
iso_src <- build_source(groups_raw2, paste0(LABEL, "_source_groups"))
spec_cells <- compute_tables(spec_src, ref)
iso_cells <- compute_tables(iso_src, ref)

# --- Comparison cell by cell ---------------------------------------------------------------------------------------
compare_cells <- function(sc, mode) {
  x <- compare_sources(raw_cells, sc)
  x[is.na(same_shown), same_shown := FALSE]
  x[, mode := mode]
  x
}
cmp <- rbind(compare_cells(spec_cells, "end_to_end"), compare_cells(iso_cells, "source_groups"))
cmp <- merge(cmp, ref$rules[, .(appendix, section, row, row_order, kind)], by = c("appendix", "section", "row"))
cmp[, row_id := sprintf("s%d_%02d", appendix, row_order)]
setorder(cmp, mode, appendix, row_order, column, statistic)
wr(cmp[, .(mode, row_id, appendix, section, row, column, statistic, type, shown_raw, shown_omop, value_raw, value_omop,
           same_printed = same_shown, same_exact = same_value)], "cells.csv")
res <- cmp[, .(cells = .N, same_printed = sum(same_shown), same_exact = sum(same_value)), keyby = .(mode, appendix, type)]
res <- rbind(res, cmp[, .(appendix = 0L, cells = .N, same_printed = sum(same_shown), same_exact = sum(same_value)),
                      keyby = .(mode, type)], use.names = TRUE)
setorder(res, mode, type, appendix)
wr(res, "cell_summary.csv")
by_row <- cmp[, .(cells = .N, same_printed = sum(same_shown), figures = sum(type == "figure"),
                   same_figures = sum(same_shown & type == "figure"), same_p = all(same_shown[type == "p"])),
               keyby = .(mode, row_id, appendix, section, row, kind)]
by_row[, reproduced := same_printed == cells]

# --- Comparison patient by patient (person_source_value = record_id) -----------------------------------------------
idx <- match(raw$persons$pid, coh$pid)                     # position in the specification of each patient of the export
pat <- rbindlist(lapply(which(ROWS$kind == "binary"), function(i) {
  r <- ROWS[i]; k <- row_key(r$rsection, r$rrow)
  rv <- raw$binary[[k]]; sv <- B[[k]][idx]; sv[is.na(sv)] <- 0L
  a <- sum(rv == 1 & sv == 1); b <- sum(rv == 1 & sv == 0); c <- sum(rv == 0 & sv == 1); d <- sum(rv == 0 & sv == 0)
  n <- a + b + c + d; po <- (a + d) / n; pe <- ((a + b) * (a + c) + (c + d) * (b + d)) / n^2
  data.table(row_id = r$row_id, section = r$rsection, row = r$rrow, both = a, raw_only = b, omop_only = c, neither = d,
             sensitivity = if (a + b) a / (a + b) else NA_real_, ppv = if (a + c) a / (a + c) else NA_real_,
             kappa = if (pe < 1) (po - pe) / (1 - pe) else NA_real_,
             file_ok = !r$row_id %in% failed_rows)
}))
wr(pat, "patients_binary_rows.csv")
by_row <- merge(by_row, pat[, .(row_id, both, raw_only, omop_only, kappa)], by = "row_id", all.x = TRUE)
setorder(by_row, mode, appendix, row_id)
wr(by_row, "rows.csv")

gr <- data.table(raw = as.character(raw$persons$group), omop = as.character(coh$group[idx]))
gr[is.na(omop), omop := "(outside the cohort)"]
wr(gr[, .N, keyby = .(raw, omop)], "groups.csv")
cmpv <- function(label, r, o) data.table(variable = label, equal = sum(r == o, na.rm = TRUE), different = sum(r != o, na.rm = TRUE),
                                          missing_omop_only = sum(!is.na(r) & is.na(o)), missing_raw_only = sum(is.na(r) & !is.na(o)),
                                          missing_both = sum(is.na(r) & is.na(o)))
wr(rbind(cmpv("age", raw$continuous$age, age$v[idx]), cmpv("Charlson", raw$continuous$charlson, cha$v[idx]),
         cmpv("SOFA", raw$continuous$sofa, sof$v[idx])), "continuous.csv")
signature_by_patient <- function(x) x[, .(n = .N, org = paste(sort(organism_code), collapse = ";"), aet = paste(sort(aet), collapse = ";"),
                          mdr = sum(mdr), phen = paste(colSums(.SD), collapse = ",")), by = pid, .SDcols = sprintf("f%d", 1:12)]
s <- merge(signature_by_patient(raw$isolates), signature_by_patient(spec_src$isolates), by = "pid", all = TRUE, suffixes = c("_raw", "_omop"))
wr(data.table(
  check = c("isolates in the export", "isolates in the specification (BC+ groups)", "isolates of the specification outside the BC+ groups",
                   "repeated isolate_id", "invalid aetiology", "phenotype rows whose isolate_id is not in isolates.sql (ignored)",
                   "patients with isolates in the export", "patients with isolates in the specification", "patients with isolates in one source only",
                   "patients with the same number of isolates", "patients with the same organisms (SNOMED codes, with multiplicity)",
                   "patients with the same aetiologies", "patients with the same number of MDRO isolates",
                   "patients with the same counts of phenotypes 1 to 12"),
  value = c(nrow(raw$isolates), nrow(spec_src$isolates), attr(spec_src, "isolates_outside"), iso_info$repeated_isolate_id,
            iso_info$invalid_aetiology, iso_info$phenotypes_of_other_isolates,
            uniqueN(raw$isolates$pid), uniqueN(spec_src$isolates$pid), s[is.na(n_raw) | is.na(n_omop), .N],
            s[n_raw == n_omop, .N], s[org_raw == org_omop, .N], s[aet_raw == aet_omop, .N], s[mdr_raw == mdr_omop, .N],
            s[phen_raw == phen_omop, .N])), "isolates.csv")
ej <- rbindlist(runs)
wr(ej, "execution.csv")
wr(data.table(item = c("label", "specification", "md5_export", "cohort_persons", "persons_duplicated_in_cohort",
                           "persons_with_several_ages", "persons_with_several_charlson", "persons_with_several_sofa",
                           "files_with_error", "time"),
              value = c(LABEL, SPEC, raw$md5, nrow(coh), dups_coh, age$multiple, cha$multiple, sof$multiple,
                        sum(!is.na(ej$error)), format(Sys.time(), "%Y-%m-%d %H:%M:%S"))), "provenance.csv")

options(width = 200)
cat("\nCells equal to the export (as printed):\n"); print(res)
cat("\nRows reproduced (all their cells):\n")
print(by_row[, .(rows = .N, reproduced = sum(reproduced)), keyby = .(mode, appendix)])
cat("\nFiles with errors:", sum(!is.na(ej$error)), "\n")
if (any(!is.na(ej$error))) print(ej[!is.na(error), .(file, error = substr(error, 1, 150))])
cat("Output in", OUT, "\n")
