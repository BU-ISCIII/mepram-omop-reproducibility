# =============================================================================
# extract_vocabulary.R: copies the vocabulary tables of the OMOP instance to tab-separated text files that can be searched
# with Grep (the vocabulary extract given to the analysts)
# -----------------------------------------------------------------------------
# It is the local equivalent of ATHENA for the vocabulary version of the instance, and reads no clinical table. The
# extract is not distributed because its vocabularies have their own licences; its md5 is in
# ../materials/vocabulary_md5.txt.
#   concept.tsv               concepts of all vocabularies except drug products of other countries, genomics and molecular
#                             oncology (list in NO_VOCAB)
#   concept_synonym.tsv       English synonyms of those concepts
#   concept_ancestor_direct.tsv  direct parent-child pairs (min_levels_of_separation = 1) between standard concepts
#   concept_relationship.tsv  valid relationships other than 'Is a' and 'Subsumes' (already in concept_ancestor_direct)
#   vocabulary.tsv, domain.tsv, concept_class.tsv, relationship.tsv
# Environment variables: OMOP_DB, OMOP_SCHEMA, OMOP_USER, OMOP_PASSWORD (OMOP_HOST, OMOP_PORT).
# Usage: Rscript layer2/engine/extract_vocabulary.R <output_folder>
# =============================================================================
local({
  a <- commandArgs(FALSE); f <- sub("^--file=", "", a[startsWith(a, "--file=")])
  PKG_ROOT <<- normalizePath(file.path(dirname(f), "..", "..", "layer1"), winslash = "/", mustWork = TRUE)
})
for (f in c("utils.R", "source_omop.R")) source(file.path(PKG_ROOT, "R", f))
a <- commandArgs(TRUE)
if (length(a) < 1) stop("Usage: extract_vocabulary.R <output_folder>")
target <- normalizePath(a[1], winslash = "/", mustWork = FALSE)
dir.create(target, showWarnings = FALSE, recursive = TRUE)
con <- omop_connect(); on.exit(DBI::dbDisconnect(con))
s <- Sys.getenv("OMOP_SCHEMA", "cdm")
query <- function(con, sql) as.data.table(DBI::dbGetQuery(con, sql))
NO_VOCAB <- c("RxNorm Extension", "NDC", "SPL", "dm+d", "BDPM", "GGR", "AMT", "JMDC", "Multum", "KDC", "DPD", "LPD_Australia",
              "LPD_Belgium", "Gemscript", "AMIS", "BDPM", "OMOP Genomic", "CIViC", "ClinVar", "NCIt", "HemOnc", "CGI",
              "JAX", "NAACCR", "OncoTree", "dm+d", "SNOMED Veterinary", "VANDF", "VA Class", "ATC", "Cohort")
NO_VOCAB <- setdiff(NO_VOCAB, "ATC")
vocs <- query(con, sprintf("select vocabulary_id, count(*) as n from %s.concept group by 1 order by 2 desc", s))
incl <- setdiff(vocs$vocabulary_id, NO_VOCAB)
log_line("Vocabularies included: %d of %d; concepts: %.0f", length(incl), nrow(vocs), sum(vocs[vocabulary_id %in% incl]$n))
id_list <- paste0("'", gsub("'", "''", incl), "'", collapse = ", ")
export_table <- function(name, sql) {
  x <- query(con, sql)
  fwrite(x, file.path(target, paste0(name, ".tsv")), sep = "\t", quote = FALSE)
  log_line("%s: %d rows", name, nrow(x))
}
export_table("concept", sprintf("select concept_id, concept_name, domain_id, vocabulary_id, concept_class_id, standard_concept,
  concept_code, invalid_reason from %s.concept where vocabulary_id in (%s)", s, id_list))
export_table("concept_synonym", sprintf("select cs.concept_id, cs.concept_synonym_name from %s.concept_synonym cs
  join %s.concept c on c.concept_id = cs.concept_id where c.vocabulary_id in (%s) and cs.language_concept_id = 4180186", s, s, id_list))
export_table("concept_ancestor_direct", sprintf("select ca.ancestor_concept_id, ca.descendant_concept_id from %s.concept_ancestor ca
  join %s.concept c on c.concept_id = ca.ancestor_concept_id where ca.min_levels_of_separation = 1 and c.vocabulary_id in (%s)", s, s, id_list))
export_table("concept_relationship", sprintf("select cr.concept_id_1, cr.relationship_id, cr.concept_id_2 from %s.concept_relationship cr
  join %s.concept c on c.concept_id = cr.concept_id_1 where cr.invalid_reason is null and cr.relationship_id not in ('Is a', 'Subsumes')
  and c.vocabulary_id in (%s)", s, s, id_list))
for (t in c("vocabulary", "domain", "concept_class", "relationship")) export_table(t, sprintf("select * from %s.%s", s, t))
writeLines(c("Vocabulary tables of the OMOP instance (release v5.0 27-AUG-25), tab-separated, for searching with Grep.",
             "concept.tsv: all concepts of the vocabularies listed in vocabulary.tsv except foreign drug-product, genomic and molecular-oncology vocabularies.",
             "concept_synonym.tsv: English synonyms.",
             "concept_ancestor_direct.tsv: direct parent-child pairs (one level of separation) of concept_ancestor; climb or descend level by level.",
             "concept_relationship.tsv: valid relationships other than 'Is a' and 'Subsumes'.",
             sprintf("Excluded vocabularies: %s.", paste(intersect(NO_VOCAB, vocs$vocabulary_id), collapse = ", "))),
           file.path(target, "README.txt"))
