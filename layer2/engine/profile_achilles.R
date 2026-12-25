# =============================================================================
# profile_achilles.R: aggregated profile of the OMOP instance (Achilles and extension)
# -----------------------------------------------------------------------------
# Material of grey boxes 2 (P) and 3 (B).
# 1. Achilles 1.8, default analyses, results in the schema "achilles" of the same database (outside the CDM schema; it is
#    created if missing and rewritten in each run), smallCellCount = 5 (Achilles removes cells of 5 or fewer).
# 2. Aggregated extension for what Achilles does not cover (SPECIMEN, event fields, FACT_RELATIONSHIP, EPISODE and the
#    presence of a visit by concept), with the same rule: only rows with more than 5 persons and more than 5 records.
# 3. Everything is exported to CSV with the name of each concept. No file holds a person_id or rows of patients.
# This script gives the profile as the analysts received it. ../materials/profile_reduced/ holds a reduced version.
# Environment variables: OMOP_DB, OMOP_SCHEMA, OMOP_USER, OMOP_PASSWORD (OMOP_HOST, OMOP_PORT) and, for DatabaseConnector,
# DATABASECONNECTOR_JAR_FOLDER.
# Usage: Rscript layer2/engine/profile_achilles.R <output_folder>
# =============================================================================
log_msg <- function(...) cat(format(Sys.time(), "%H:%M:%S"), " ", ..., "\n", sep = "")
options(java.parameters = c("-Xms512m", "-Xmx8g"))
suppressPackageStartupMessages({ library(DatabaseConnector); library(data.table) })
stopifnot(as.character(packageVersion("Achilles")) == "1.8")
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1) stop("Usage: profile_achilles.R <output_folder>")
sal <- normalizePath(args[1], mustWork = FALSE); dir.create(sal, showWarnings = FALSE, recursive = TRUE)
user <- Sys.getenv("OMOP_USER"); pwd <- Sys.getenv("OMOP_PASSWORD"); db <- Sys.getenv("OMOP_DB")
if (!nzchar(user) || !nzchar(pwd) || !nzchar(db)) stop("Set OMOP_DB, OMOP_USER and OMOP_PASSWORD in the environment")
cdm <- Sys.getenv("OMOP_SCHEMA", "cdm"); res <- "achilles"; MIN <- 5
log_msg("Instance: ", db, ".", cdm, " | results in ", res)

cd <- createConnectionDetails(dbms = "postgresql", server = paste0(Sys.getenv("OMOP_HOST", "localhost"), "/", db),
                              port = Sys.getenv("OMOP_PORT", "5432"), user = user, password = pwd)
con <- connect(cd)
executeSql(con, paste0("create schema if not exists ", res, ";"), progressBar = FALSE, reportOverallTime = FALSE)
disconnect(con)

# 1. Achilles -------------------------------------------------------------------------------------------------------
t0 <- Sys.time()
Achilles::achilles(connectionDetails = cd, cdmDatabaseSchema = cdm, resultsDatabaseSchema = res,
                   scratchDatabaseSchema = res, vocabDatabaseSchema = cdm, sourceName = "MePRAM-Cohort",
                   createTable = TRUE, smallCellCount = MIN, cdmVersion = "5.4", createIndices = FALSE,
                   numThreads = 1, defaultAnalysesOnly = TRUE, optimizeAtlasCache = FALSE,
                   outputFolder = file.path(sal, "achilles_log"), verboseMode = FALSE)
log_msg("Achilles finished in ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")

con <- connect(cd)
q <- function(sql) { x <- as.data.table(querySql(con, gsub("@cdm", cdm, gsub("@res", res, sql, fixed = TRUE), fixed = TRUE))); setnames(x, tolower(names(x))); x }
cc <- data.table(concept_id = numeric(0))
fetch_concepts <- function(ids) {   # fetches from the vocabulary only the concepts needed, in batches
  ids <- setdiff(unique(na.omit(suppressWarnings(as.numeric(ids)))), cc$concept_id)
  for (t in split(ids, ceiling(seq_along(ids) / 5000))) if (length(t))
    cc <<- rbind(cc, q(paste0("select concept_id, concept_name, domain_id, vocabulary_id, concept_code, standard_concept
                              from @cdm.concept where concept_id in (", paste(format(t, scientific = FALSE), collapse = ","), ")")), fill = TRUE)
  cc[, concept_id := as.numeric(concept_id)]
}
add_names <- function(x) {   # adds name, vocabulary, code and standard flag to each *_concept_id column
  for (v in grep("concept_id(_[12])?$", names(x), value = TRUE)) {
    fetch_concepts(x[[v]])
    m <- cc[match(suppressWarnings(as.numeric(x[[v]])), cc$concept_id)]
    p <- sub("_id(_[12])?$", "\\1", v)
    x[, (paste0(p, "_name")) := m$concept_name]; x[, (paste0(p, "_vocabulary")) := m$vocabulary_id]
    x[, (paste0(p, "_code")) := m$concept_code]; x[, (paste0(p, "_standard")) := m$standard_concept]
  }
  x
}
write_table <- function(x, nom) {
  stopifnot(!any(grepl("person_id|record_id", names(x))))
  fwrite(x, file.path(sal, nom)); log_msg(nom, ": ", nrow(x), " rows")
}

# 3a. Export of Achilles with names -----------------------------------------------------------------------------
det <- as.data.table(read.csv(system.file("csv", "achilles", "achilles_analysis_details.csv", package = "Achilles")))
for (tab in c("achilles_results", "achilles_results_dist")) {
  r <- q(paste0("select * from @res.", tab))
  r <- merge(det[, .(analysis_id, analysis_name, category, stratum_1_name, stratum_2_name, stratum_3_name,
                     stratum_4_name, stratum_5_name)], r, by = "analysis_id", all.y = TRUE)
  for (k in 1:5) {   # concept name when the stratum is a concept_id
    sv <- paste0("stratum_", k); sn <- paste0("stratum_", k, "_name")
    es <- grepl("concept_id", r[[sn]], ignore.case = TRUE)
    fetch_concepts(r[[sv]][es])
    m <- cc[match(ifelse(es, suppressWarnings(as.numeric(r[[sv]])), NA), cc$concept_id)]
    r[, (paste0(sv, "_concept_name")) := m$concept_name]
  }
  setorder(r, analysis_id)
  write_table(r, paste0(tab, ".csv"))
}

# 2. Aggregated extension ------------------------------------------------------------------------------------------------
sup <- sprintf("having count(distinct person_id) > %d and count(*) > %d", MIN, MIN)
target_records <- "
  select 1147049 as field_concept_id, 'specimen' as target_table, specimen_id as id, specimen_concept_id as concept_id from @cdm.specimen
  union all select 1147138, 'measurement', measurement_id, measurement_concept_id from @cdm.measurement
  union all select 1147165, 'observation', observation_id, observation_concept_id from @cdm.observation
  union all select 1147127, 'condition_occurrence', condition_occurrence_id, condition_concept_id from @cdm.condition_occurrence
  union all select 1147094, 'drug_exposure', drug_exposure_id, drug_concept_id from @cdm.drug_exposure
  union all select 1147082, 'procedure_occurrence', procedure_occurrence_id, procedure_concept_id from @cdm.procedure_occurrence
  union all select 1147070, 'visit_occurrence', visit_occurrence_id, visit_concept_id from @cdm.visit_occurrence
  union all select 1147115, 'device_exposure', device_exposure_id, device_concept_id from @cdm.device_exposure"
facts <- "
  select 19 as domain_concept_id, condition_occurrence_id as id, person_id, condition_concept_id as concept_id from @cdm.condition_occurrence
  union all select 27, observation_id, person_id, observation_concept_id from @cdm.observation
  union all select 13, drug_exposure_id, person_id, drug_concept_id from @cdm.drug_exposure
  union all select 21, measurement_id, person_id, measurement_concept_id from @cdm.measurement
  union all select 36, specimen_id, person_id, specimen_concept_id from @cdm.specimen
  union all select 10, procedure_occurrence_id, person_id, procedure_concept_id from @cdm.procedure_occurrence
  union all select 8, visit_occurrence_id, person_id, visit_concept_id from @cdm.visit_occurrence
  union all select 17, device_exposure_id, person_id, device_concept_id from @cdm.device_exposure"
ext <- list(
  ext01_specimen = paste("select specimen_concept_id, specimen_type_concept_id, anatomic_site_concept_id,
      count(*) as n_records, count(distinct person_id) as n_persons from @cdm.specimen group by 1, 2, 3", sup, "order by 4 desc"),
  ext02_event_links = paste("select e.source_table, e.source_concept_id, e.source_value_as_concept_id, e.event_field_concept_id,
      t.target_table, t.concept_id as target_concept_id, count(*) as n_records, count(distinct e.person_id) as n_persons
    from (select 'measurement' as source_table, measurement_concept_id as source_concept_id, value_as_concept_id as source_value_as_concept_id,
                 meas_event_field_concept_id as event_field_concept_id, measurement_event_id as event_id, person_id
            from @cdm.measurement where meas_event_field_concept_id is not null or measurement_event_id is not null
          union all
          select 'observation', observation_concept_id, value_as_concept_id, obs_event_field_concept_id, observation_event_id, person_id
            from @cdm.observation where obs_event_field_concept_id is not null or observation_event_id is not null) e
    left join (", target_records, ") t on t.field_concept_id = e.event_field_concept_id and t.id = e.event_id
    group by 1, 2, 3, 4, 5, 6", sup, "order by 7 desc"),
  ext03_fact_relationship = paste("select f.domain_concept_id_1, a.concept_id as concept_id_1, f.relationship_concept_id,
      f.domain_concept_id_2, b.concept_id as concept_id_2, count(*) as n_records, count(distinct a.person_id) as n_persons
    from @cdm.fact_relationship f
    left join (", facts, ") a on a.domain_concept_id = f.domain_concept_id_1 and a.id = f.fact_id_1
    left join (", facts, ") b on b.domain_concept_id = f.domain_concept_id_2 and b.id = f.fact_id_2
    group by 1, 2, 3, 4, 5 having count(distinct a.person_id) > 5 and count(*) > 5 order by 6 desc"),
  ext04_episode_events = paste("select e.episode_concept_id, e.episode_object_concept_id, e.episode_type_concept_id,
      ee.episode_event_field_concept_id as event_field_concept_id, t.target_table, t.concept_id as event_concept_id,
      count(*) as n_records, count(distinct e.person_id) as n_persons
    from @cdm.episode e join @cdm.episode_event ee on ee.episode_id = e.episode_id
    left join (", target_records, ") t on t.field_concept_id = ee.episode_event_field_concept_id and t.id = ee.event_id
    group by 1, 2, 3, 4, 5, 6 having count(distinct e.person_id) > 5 and count(*) > 5 order by 7 desc"),
  ext05_visit_linkage = paste("select x.table_name, x.concept_id, x.status_concept_id, x.with_visit,
      count(*) as n_records, count(distinct x.person_id) as n_persons
    from (select 'condition_occurrence' as table_name, condition_concept_id as concept_id, condition_status_concept_id as status_concept_id,
                 (visit_occurrence_id is not null) as with_visit, person_id from @cdm.condition_occurrence
          union all select 'drug_exposure', drug_concept_id, null, (visit_occurrence_id is not null), person_id from @cdm.drug_exposure
          union all select 'measurement', measurement_concept_id, null, (visit_occurrence_id is not null), person_id from @cdm.measurement
          union all select 'observation', observation_concept_id, null, (visit_occurrence_id is not null), person_id from @cdm.observation
          union all select 'procedure_occurrence', procedure_concept_id, null, (visit_occurrence_id is not null), person_id from @cdm.procedure_occurrence
          union all select 'device_exposure', device_concept_id, null, (visit_occurrence_id is not null), person_id from @cdm.device_exposure) x
    group by 1, 2, 3, 4", sup, "order by 1, 5 desc"),
  ext06_source_to_standard = paste("select x.table_name, x.concept_id, x.source_concept_id, count(*) as n_records, count(distinct x.person_id) as n_persons
    from (select 'condition_occurrence' as table_name, condition_concept_id as concept_id, condition_source_concept_id as source_concept_id, person_id from @cdm.condition_occurrence
          union all select 'drug_exposure', drug_concept_id, drug_source_concept_id, person_id from @cdm.drug_exposure
          union all select 'measurement', measurement_concept_id, measurement_source_concept_id, person_id from @cdm.measurement
          union all select 'observation', observation_concept_id, observation_source_concept_id, person_id from @cdm.observation
          union all select 'procedure_occurrence', procedure_concept_id, procedure_source_concept_id, person_id from @cdm.procedure_occurrence) x
    group by 1, 2, 3", sup, "order by 1, 4 desc")
)
for (nom in names(ext)) write_table(add_names(q(ext[[nom]])), paste0(nom, ".csv"))
disconnect(con)
log_msg("Profile written to ", sal)
