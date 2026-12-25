# =============================================================================
# compile_check.R: checks that every query of a specification compiles against the instance, without returning any row or
# count (the "compile channel" of the brief)
# -----------------------------------------------------------------------------
# Each .sql file is run as "select * from (<query>) q limit 0" in a read-only transaction. The output keeps the names and
# types of the returned columns, or the error message, and whether the columns are those of the interface.
# Environment variables: OMOP_DB, OMOP_SCHEMA, OMOP_USER, OMOP_PASSWORD (OMOP_HOST, OMOP_PORT).
# Usage: Rscript layer2/engine/compile_check.R <specification_folder> <output.csv>
# =============================================================================
local({
  a <- commandArgs(FALSE); f <- sub("^--file=", "", a[startsWith(a, "--file=")])
  PKG_ROOT <<- normalizePath(file.path(dirname(f), "..", "..", "layer1"), winslash = "/", mustWork = TRUE)
})
for (f in c("utils.R", "source_omop.R")) source(file.path(PKG_ROOT, "R", f))
a <- commandArgs(TRUE)
if (length(a) < 2) stop("Usage: compile_check.R <specification_folder> <output.csv>")
spec <- normalizePath(a[1], winslash = "/", mustWork = TRUE)
output <- a[2]
con <- omop_connect(); on.exit(DBI::dbDisconnect(con))
s <- Sys.getenv("OMOP_SCHEMA", "cdm")
interface <- list("cohort.sql" = c("person_id", "index_date", "sepsis", "bc_positive"), "age.sql" = c("person_id", "age"),
                 "charlson.sql" = c("person_id", "value"), "sofa.sql" = c("person_id", "value"),
                 "isolates.sql" = c("isolate_id", "person_id", "organism_concept_id", "aetiology", "mdro"),
                 "phenotypes.sql" = c("isolate_id", "phenotype"))
files <- list.files(spec, pattern = "\\.sql$", recursive = TRUE)
res <- rbindlist(lapply(files, function(rel) {
  sql <- paste(readLines(file.path(spec, rel), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  sql <- sub(";\\s*$", "", sql)
  sql <- gsub("@cdm", s, sql, fixed = TRUE)
  r <- tryCatch({
    DBI::dbBegin(con)
    DBI::dbExecute(con, "set transaction read only")
    DBI::dbExecute(con, "set local statement_timeout = '120s'")
    x <- DBI::dbGetQuery(con, paste0("select * from (\n", sql, "\n) q_compile limit 0"))
    DBI::dbRollback(con)
    x
  }, error = function(e) { try(DBI::dbRollback(con), silent = TRUE); e })
  if (inherits(r, "error")) return(data.table(file = rel, compiles = FALSE, columns = NA_character_, interface = NA,
                                              error = gsub("[\r\n]+", " | ", conditionMessage(r))))
  cols <- tolower(names(r))
  expected <- if (grepl("^rows/", rel)) "person_id" else interface[[basename(rel)]]
  data.table(file = rel, compiles = TRUE, columns = paste(sprintf("%s:%s", cols, vapply(r, function(v) class(v)[1], "")), collapse = ", "),
             interface = if (is.null(expected)) NA else identical(sort(cols), sort(expected)), error = NA_character_)
}))
dir.create(dirname(output), showWarnings = FALSE, recursive = TRUE)
fwrite(res, output)
log_line("Files: %d | compile: %d | with the interface: %d | output: %s", nrow(res), sum(res$compiles),
         sum(res$interface %in% TRUE), output)
