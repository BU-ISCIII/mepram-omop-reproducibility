# =============================================================================
# compare.R
# 1. A source against the reference tables (equivalence criteria in utils.R).
# 2. Raw against OMOP, cell by cell.
# 3. Raw against OMOP, person by person (linkage person_source_value = record_id).
#    Only counts leave this function.
# =============================================================================

compare_reference <- function(cells, ref) {
  key <- c("appendix", "section", "row", "column", "statistic")
  x <- merge(ref$tables, cells, by = key, sort = FALSE)
  x[, status := mapply(function(st, v, s, pr)
    if (st == "p") eq_p(v, pr) else if (st == "IQR") eq_iqr(num(strsplit(s, "-", fixed = TRUE)[[1]]), pr)
    else eq_figure(v, pr), statistic, value, shown, printed)]
  x[, type := fifelse(statistic == "p", "p", "figure")]
  x[, same_side_0.05 := fifelse(type == "p", (value < 0.05) == (startsWith(printed, "<") | num(printed) < 0.05), NA)]
  setorder(x, appendix, row_order, column)
  x[]
}

summarise_comparison <- function(cmp) {
  s <- cmp[, .(cells = .N, match = sum(status == MATCH),
               no_match = sum(status == NO_MATCH)), keyby = .(source, appendix, type)]
  tot <- cmp[, .(appendix = 0L, cells = .N, match = sum(status == MATCH),
                 no_match = sum(status == NO_MATCH)), keyby = .(source, type)]
  rbind(s, tot, use.names = TRUE)[order(source, type, appendix)]
}

compare_sources <- function(raw_cells, omop_cells) {
  key <- c("appendix", "section", "row", "column", "statistic")
  x <- merge(raw_cells[, c(key, "value", "shown"), with = FALSE], omop_cells[, c(key, "value", "shown"), with = FALSE],
             by = key, suffixes = c("_raw", "_omop"))
  stopifnot(nrow(x) == nrow(raw_cells))
  x[, type := fifelse(statistic == "p", "p", "figure")]
  # Figures: the same value as the table would print it. p: the same exact value (relative
  # difference of at most 1e-9) or, failing that, the same printed value.
  x[, same_shown := shown_raw == shown_omop]
  x[, same_value := fifelse(is.na(value_raw) & is.na(value_omop), TRUE,
                            abs(value_raw - value_omop) <= 1e-9 * pmax(abs(value_raw), 1e-300))]
  x[is.na(same_value), same_value := FALSE]
  x[]
}

# Person-level agreement of every binary row, the continuous variables and the isolates.
concordance <- function(raw, omop) {
  idx <- match(omop$persons$pid, raw$persons$pid)
  if (anyNA(idx) || anyDuplicated(idx) || length(idx) != nrow(raw$persons))
    stop("The persons of the two sources cannot be linked one to one")
  bin <- rbindlist(lapply(names(omop$binary), function(k) {
    r <- raw$binary[[k]][idx]; o <- omop$binary[[k]]
    data.table(variable = k, both = sum(r == 1 & o == 1), raw_only = sum(r == 1 & o == 0),
               omop_only = sum(r == 0 & o == 1), neither = sum(r == 0 & o == 0))
  }))
  bin[, c("section", "row") := tstrsplit(variable, "|", fixed = TRUE)][, variable := NULL]
  bin[, agree := both + neither]
  setcolorder(bin, c("section", "row"))
  cmpv <- function(name, r, o) data.table(variable = name, equal = sum(r == o, na.rm = TRUE),
                                          different = sum(r != o, na.rm = TRUE),
                                          missing_raw_only = sum(is.na(r) & !is.na(o)),
                                          missing_omop_only = sum(!is.na(r) & is.na(o)),
                                          missing_both = sum(is.na(r) & is.na(o)))
  cont <- rbind(
    cmpv("clinical group", as.character(raw$persons$group)[idx], as.character(omop$persons$group)),
    cmpv("age (raw field edad vs completed years in OMOP)", raw$continuous$age[idx], omop$continuous$age),
    cmpv("Charlson index", raw$continuous$charlson[idx], omop$continuous$charlson),
    cmpv("SOFA", raw$continuous$sofa[idx], omop$continuous$sofa))
  sig <- function(iso) iso[, .(organisms = paste(sort(organism_code), collapse = ";"), mdr = sum(mdr),
                               phen = paste(colSums(.SD), collapse = ",")), by = pid, .SDcols = sprintf("f%d", 1:12)]
  s <- merge(sig(raw$isolates), sig(omop$isolates), by = "pid", all = TRUE, suffixes = c("_raw", "_omop"))
  iso <- data.table(
    check = c("persons with isolates in raw", "persons with isolates in OMOP", "persons with isolates in only one source",
              "persons with the same organisms (source SNOMED codes, with multiplicity)",
              "persons with the same number of MDRO isolates", "persons with the same counts of phenotypes 1 to 12"),
    persons = c(nrow(sig(raw$isolates)), nrow(sig(omop$isolates)), s[is.na(organisms_raw) | is.na(organisms_omop), .N],
                s[organisms_raw == organisms_omop, .N], s[mdr_raw == mdr_omop, .N], s[phen_raw == phen_omop, .N]))
  list(binary = bin, continuous = cont, isolates = iso, linked = length(idx))
}
