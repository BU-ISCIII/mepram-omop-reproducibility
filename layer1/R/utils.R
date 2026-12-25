# =============================================================================
# utils.R
# Constants, rounding, statistical tests, equivalence criteria and reading of
# the reference files. Loads no patient data.
# =============================================================================
suppressPackageStartupMessages(library(data.table))

GROUPS    <- c("Sepsis+/BC+", "Sepsis+/BC-", "Sepsis-/BC+", "Sepsis-/BC-")
BC_GROUPS <- GROUPS[c(1, 3)]
COLS3     <- c("Overall", GROUPS)
COLS45    <- c("Overall", BC_GROUPS)
P_COL     <- "P-value"

pkg_file <- function(...) file.path(PKG_ROOT, ...)
num <- function(x) suppressWarnings(as.numeric(x))

# Rounding half away from zero, as SPSS and Word do (R's round() rounds half to even).
rhu <- function(x, d = 1) { m <- 10^d; sign(x) * floor(abs(x) * m + 0.5 + 1e-9) / m }
fmt <- function(x, d = 1) formatC(rhu(x, d), format = "f", digits = d)

# --- Tests ------------------------------------------------------------------------------
chisq_p <- function(tab) suppressWarnings(chisq.test(tab, correct = FALSE)$p.value)
binary_table <- function(x, g) table(factor(x, levels = 0:1), g)

# --- Printed p-values -----------------------------------------------------------------------
# A printed p is either a value ("0.013": value and number of decimals) or a
# threshold ("<0.0001").
parse_printed_p <- function(s) {
  s <- trimws(gsub(" | ", "", s))
  if (s %in% c("", "-")) return(list(kind = "none"))
  if (startsWith(s, "<")) return(list(kind = "lt", value = as.numeric(sub("<", "", s))))
  list(kind = "eq", value = as.numeric(s), dec = nchar(sub("^[^.]*\\.?", "", s)))
}
# A computed p written the way the table writes it.
p_as_printed <- function(p, printed) {
  q <- parse_printed_p(printed)
  if (is.na(p)) return("-")
  if (q$kind == "lt") return(if (p < q$value) printed else formatC(p, format = "g", digits = 2))
  if (q$kind == "eq") return(fmt(p, q$dec))
  formatC(p, format = "g", digits = 4)
}

# --- Equivalence criteria (docs/method.md) ---------------------------------------------------
MATCH <- "match"; NO_MATCH <- "no match"

# Figure: counts identical; figures with decimals equal to the printed value when rounded
# half up to the printed decimals.
eq_figure <- function(value, printed) {
  pv <- num(trimws(printed))
  if (is.na(pv) || is.na(value)) return(NO_MATCH)
  d <- if (grepl(".", printed, fixed = TRUE)) nchar(sub("^[^.]*\\.", "", trimws(printed))) else 0L
  tol <- 0.5 / 10^d
  if (abs(rhu(value, d) - pv) < tol) MATCH else NO_MATCH
}
# Interquartile range printed as "59-82": both limits must match.
eq_iqr <- function(q, printed) {
  b <- strsplit(trimws(printed), "-", fixed = TRUE)[[1]]
  if (length(b) != 2 || length(q) != 2) return(NO_MATCH)
  st <- c(eq_figure(q[1], b[1]), eq_figure(q[2], b[2]))
  if (all(st == MATCH)) MATCH else NO_MATCH
}
# p printed as a value: equal when rounded half up to the printed decimals
# (one unit of difference in the last decimal is not a match); printed as a threshold:
# the computed p lies below it.
eq_p <- function(p, printed) {
  q <- parse_printed_p(printed)
  if (q$kind == "none") return("n/a")
  if (is.na(p)) return(NO_MATCH)
  if (q$kind == "lt") return(if (p < q$value) MATCH else NO_MATCH)
  if (abs(rhu(p, q$dec) - q$value) * 10^q$dec < 0.5) MATCH else NO_MATCH
}

# --- Reference files ---------------------------------------------------------------------------
read_reference <- function() {
  tab <- fread(pkg_file("reference", "appendix_tables.csv"), colClasses = "character", encoding = "UTF-8")
  tab[, `:=`(appendix = as.integer(appendix), row_order = as.integer(row_order))]
  rules <- fread(pkg_file("reference", "rules.csv"), colClasses = "character", encoding = "UTF-8")
  rules[, `:=`(appendix = as.integer(appendix), row_order = as.integer(row_order))]
  stopifnot(nrow(tab) == 1043, nrow(rules) == 105,
            nrow(unique(tab[, .(appendix, section, row)])) == nrow(rules))
  list(tables = tab, rules = rules)
}
row_key <- function(section, row) paste(section, row, sep = "|")

log_line <- function(...) cat(format(Sys.time(), "%H:%M:%S"), sprintf(...), "\n")
