# =============================================================================
# tables.R
# Computes every cell of S3-S5 Table from a source object
# (source_raw.R or source_omop.R). The same code serves both sources, so any
# difference between them comes from the data and the rules, not from the
# statistics. Output: one row per cell with the exact value and the value as the
# table would print it. Only aggregates.
# =============================================================================

# Resistance phenotype codes of the REDCap instrument (fenotipo_resistencia___k).
PHENOTYPE_CODES <- c("Ampicillin- or penicillin-resistant Gram-positive coccus" = 1,
                     "Meticillin-resistant Gram-positive coccus" = 2,
                     "Vancomycin-resistant Gram-positive coccus" = 3,
                     "Amoxicillin/clavulanic acid-resistant Gram-negative bacillus" = 4,
                     "Piperacillin/tazobactam-resistant Gram-negative bacillus" = 5,
                     "Ceftriaxone or cefotaxime-resistant Gram-negative bacillus" = 6,
                     "Cefepime-resistant Gram-negative bacillus" = 7,
                     "Ceftazidime-resistant Gram-negative bacillus" = 8,
                     "Ciprofloxacin-resistant Gram-negative bacillus" = 9,
                     "Meropenem-resistant Gram-negative bacillus" = 10,
                     "Ceftolozane/tazobactam-resistant Gram-negative bacillus" = 11,
                     "Ceftazidime/avibactam-resistant Gram-negative bacillus" = 12)

compute_tables <- function(src, ref) {
  g <- src$persons$group
  n_total <- length(g); n_group <- as.integer(table(g))
  iso <- src$isolates
  n_iso <- c(nrow(iso), as.integer(table(iso$grp)))
  n_mdr <- c(sum(iso$mdr), as.integer(tapply(iso$mdr, iso$grp, sum)))
  n_pat_iso <- c(uniqueN(iso$pid), as.integer(iso[, uniqueN(pid), keyby = grp]$V1))
  out <- list()
  cell <- function(r, column, statistic, value, shown)
    out[[length(out) + 1]] <<- data.table(appendix = r$appendix, section = r$section, row = r$row,
                                          column = column, statistic = statistic,
                                          value = as.numeric(value), shown = as.character(shown))
  counts_pct <- function(r, cols, n, den) for (j in seq_along(cols)) {
    cell(r, cols[j], "n", n[j], n[j])
    cell(r, cols[j], "%", 100 * n[j] / den[j], fmt(100 * n[j] / den[j], 1))
  }
  printed_p <- function(r) ref$tables[appendix == r$appendix & section == r$section & row == r$row & statistic == "p"]$p_format
  p_cell <- function(r, p) cell(r, P_COL, "p", p, p_as_printed(p, printed_p(r)))

  for (i in seq_len(nrow(ref$rules))) {
    r <- ref$rules[i]
    switch(r$kind,
      patients = {
        n <- c(n_total, n_group)
        for (j in 1:5) {
          cell(r, COLS3[j], "n", n[j], n[j])
          cell(r, COLS3[j], "%", 100 * n[j] / n_total, if (j == 1) "100" else fmt(100 * n[j] / n_total, 1))
        }
        p_cell(r, chisq.test(n_group)$p.value)
      },
      binary = {
        x <- src$binary[[row_key(r$section, r$row)]]
        counts_pct(r, COLS3, c(sum(x), as.integer(tapply(x, g, sum))), c(n_total, n_group))
        p_cell(r, chisq_p(binary_table(x, g)))
      },
      median_iqr = {
        v <- src$continuous$age
        vl <- c(list(v), split(v, g))
        for (j in 1:5) {
          q <- quantile(vl[[j]], c(.25, .75), type = 6)
          cell(r, COLS3[j], "median", median(vl[[j]]), formatC(median(vl[[j]]), format = "fg"))
          cell(r, COLS3[j], "IQR", NA, paste(rhu(q, 0), collapse = "-"))
        }
        p_cell(r, kruskal.test(v ~ g)$p.value)
      },
      mean_sd = {
        v <- if (startsWith(r$row, "Charlson")) src$continuous$charlson else src$continuous$sofa
        ok <- !is.na(v)
        vl <- c(list(v[ok]), split(v[ok], g[ok]))
        for (j in 1:5) {
          cell(r, COLS3[j], "mean", mean(vl[[j]]), fmt(mean(vl[[j]]), 2))
          cell(r, COLS3[j], "SD", sd(vl[[j]]), fmt(sd(vl[[j]]), 2))
        }
        p_cell(r, kruskal.test(v[ok] ~ g[ok])$p.value)
      },
      aetiology = {
        x <- as.integer(iso$aet == r$row)
        counts_pct(r, COLS45, c(sum(x), as.integer(tapply(x, iso$grp, sum))), n_iso)
        p_cell(r, chisq_p(binary_table(x, iso$grp)))
      },
      total_isolates = {
        for (j in 1:3) {
          cell(r, COLS45[j], "n", n_iso[j], n_iso[j])
          if (r$appendix == 4) cell(r, COLS45[j], "%", 100, "100.0")
        }
      },
      total_patients = {
        for (j in 1:3) cell(r, COLS45[j], "n", n_pat_iso[j], n_pat_iso[j])
      },
      phenotype = {
        x <- iso[[sprintf("f%d", PHENOTYPE_CODES[[r$row]])]]
        counts_pct(r, COLS45, c(sum(x), as.integer(tapply(x, iso$grp, sum))), n_mdr)
        sub_mdr <- iso$mdr == 1
        p_cell(r, chisq_p(binary_table(x[sub_mdr], iso$grp[sub_mdr])))
      },
      total_mdro = {
        for (j in 1:3) cell(r, COLS45[j], "n", n_mdr[j], n_mdr[j])
        p_cell(r, chisq_p(table(iso$mdr, iso$grp)))
      },
      stop("unknown kind of row: ", r$kind))
  }
  cells <- rbindlist(out)
  cells[, source := src$name]
  # Coverage: exactly the cells of the reference tables.
  key <- c("appendix", "section", "row", "column", "statistic")
  stopifnot(nrow(cells) == nrow(ref$tables), !anyDuplicated(cells[, ..key]),
            nrow(merge(cells[, ..key], ref$tables[, ..key], by = key)) == nrow(ref$tables))
  cells[]
}
