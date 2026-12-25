# =============================================================================
# source_omop.R
# Reads the OMOP-CDM v5.4 instance with the queries in sql/ and builds, with the
# OMOP translation of the rules in reference/rules.csv, the same objects as
# source_raw.R. Only the instance is read: the REDCap export is not used here.
# The instance is the one loaded by the MePRAM-Cohort ETL from the REDCap export.
# Each culture carries the LOINC test that names its specimen and the kingdom of
# the organism found, and is linked to its specimen; event fields point to primary
# keys; phenotypes hang from the organism; the MDRO observation is kept with
# value Positive or Negative; all concepts are standard in the vocabulary of the
# instance.
# Credentials come from environment variables and are never written anywhere.
# Nothing at person level is printed or written.
# =============================================================================

# Standard concepts assigned by the ETL (reference/omop_concepts.csv).
CID <- list(sepsis = 132797L, blood_specimen = 4001225L, positive = 9191L, male = 8507L,
            admission_dx = 32890L, hist = 1340204L,
            immunosuppression = 4242843L, altered_mental = 436222L, carrier = 4280828L,
            mdr = 37017134L, charlson = 42538860L, qsofa = 1616732L, sofa = 1616852L,
            ev_specimen = 1147049L, ev_measurement = 1147138L, ev_observation = 1147165L,
            dom_condition = 19L, dom_observation = 27L)
OMOP_SYMPTOMS <- c("Fever" = 437663, "Cough" = 254761, "Shortness of breath" = 312437, "Rib pain" = 4182327,
                   "Dysuria" = 197684, "Pollakiuria" = 4012368, "Tenesmus" = 4149860,
                   "Pain in the renal fossa" = 4012551, "Nausea" = 31967, "Vomiting" = 441408,
                   "Abdominal pain" = 200219, "Diarrhoea" = 196523, "Skin lesions" = 4316083,
                   "Mucous membranes lesions" = 4077967, "Cephalalgia" = 378253, "Joint pain" = 77074)
OMOP_SIGNS <- c("Tachycardia" = 444070, "Hypoxaemia" = 437390, "Hypotension" = 317002, "Fever" = 4178904,
                "Tachypnoea" = 317376, "Hypothermia" = 435371)
OMOP_COMORBIDITIES <- list("Diabetes" = c(201820, 442793), "Neoplasia" = c(443392, 432851),
                           "Chronic kidney disease" = 46271022, "Congestive heart failure" = 319835,
                           "Chronic lung disease" = 255573, "Cerebrovascular disease" = 381316,
                           "Peripheral vascular disease" = 321052, "Dementia" = 4182210, "Liver disease" = 194984,
                           "Myocardial infarction" = 4329847, "Lymphoma" = 432571, "Leukaemia" = 317510,
                           "Collagenopathy" = 255334, "Peptic ulcer" = 4027663, "AIDS" = 4267414,
                           "Hemiplegia" = 374022)
# Risk factors: (observation concept, value_as_concept_id).
OMOP_RISK_FACTORS <- list("Hospital admission < last 12 months" = c(1340218, 8715),
                          "Hospital admission < last month" = c(1340216, 8715),
                          "Venous catheter" = c(1340204, 4214115), "Other indwelling devices" = c(1340204, 37204303),
                          "Ambulatory invasive procedures < last month" = c(1340216, 4004517),
                          "Urinary catheter" = c(1340204, 36715149),
                          "Prosthetic surgery < last 12 months" = c(1340218, 37204304),
                          "Non-prosthetic surgery < last 12 months" = c(1340218, 4301351),
                          "ICU admission < last 12 months" = c(1340218, 4138933),
                          "Prosthetic cardiac valve" = c(1340204, 4145884),
                          "Permanent haemodialysis" = c(1340204, 4120120),
                          "Peritoneal dialysis" = c(1340204, 4324124), "Nasogastric tube" = c(1340204, 4227418),
                          "Ventriculoperitoneal shunt" = c(1340204, 4188466))
OMOP_SITES <- c("Pulmonary" = 4028389, "Intra-abdominal" = 4028062, "Biliary" = 3655135, "Urinary" = 81902,
                "Cardiovascular" = 4028265, "Skin and soft tissue" = 4029043, "Central Nervous System" = 4028070,
                "Venous catheter" = 4181811, "Ear, nose and throath" = 4181583, "Osteoarticular" = 4193176,
                "Obstetrics-gynaecological" = 4193182, "Unknown" = 432250)
# Infectious syndromes of prior infections (sindrome_infeccioso 1 to 14).
OMOP_PRIOR_INFECTION <- c(4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811,
                          4193176, 4028265, 4193988, 4028070, 4327875, 4328373)
# Susceptibility measurement -> phenotype code; code 1 arrives as penicillin or ampicillin.
OMOP_PHENOTYPES <- c("3025242" = 1, "3009403" = 1, "3009016" = 2, "3014271" = 3, "3035366" = 4, "3022324" = 5,
                     "3025361" = 6, "3006072" = 7, "3024521" = 8, "3023143" = 9, "3009196" = 10,
                     "43533627" = 11, "43533628" = 12)
TAXONOMY_ROOTS <- c(enterobacterales = "417937002", bacteria = "409822003", fungi = "414561005")

omop_connect <- function() {
  user <- Sys.getenv("OMOP_USER"); pwd <- Sys.getenv("OMOP_PASSWORD"); db <- Sys.getenv("OMOP_DB")
  if (!nzchar(user) || !nzchar(pwd) || !nzchar(db)) stop("Set OMOP_DB, OMOP_USER and OMOP_PASSWORD in the environment")
  suppressPackageStartupMessages({ library(DBI); library(RPostgres) })
  DBI::dbConnect(RPostgres::Postgres(),
                 host = Sys.getenv("OMOP_HOST", "localhost"), port = as.integer(Sys.getenv("OMOP_PORT", "5432")),
                 dbname = db, user = user, password = pwd, bigint = "numeric")
}
run_sql <- function(con, file) {
  sql <- paste(readLines(pkg_file("sql", file), encoding = "UTF-8", warn = FALSE), collapse = "\n")
  sql <- gsub("@cdm", Sys.getenv("OMOP_SCHEMA", "cdm"), sql, fixed = TRUE)
  as.data.table(DBI::dbGetQuery(con, sql))
}

load_omop <- function(rules) {
  con <- omop_connect()
  on.exit(DBI::dbDisconnect(con))
  DBI::dbExecute(con, "set session characteristics as transaction read only")
  META <- run_sql(con, "metadata.sql")
  PAT  <- run_sql(con, "persons.sql")
  CO   <- run_sql(con, "conditions.sql")
  OBS  <- run_sql(con, "observations.sql")
  MEAS <- run_sql(con, "measurements.sql")
  SPEC <- run_sql(con, "specimens.sql")
  DRUG <- run_sql(con, "drug_exposures.sql")
  FR   <- run_sql(con, "fact_relationships.sql")
  ORG  <- run_sql(con, "organism_concepts.sql")
  TAXQ <- run_sql(con, "taxonomy.sql")
  TESTS <- run_sql(con, "culture_tests.sql")
  stopifnot(nrow(TESTS) == 5)
  setnames(CO, c("id", "person_id", "cid", "status", "d", "sv", "scid"))
  setnames(OBS, c("id", "person_id", "cid", "vc", "d", "ev", "evf", "vsv"))
  setnames(MEAS, c("id", "person_id", "cid", "vn", "vc", "ev", "evf"))
  setnames(SPEC, c("id", "person_id", "cid"))
  setnames(DRUG, c("person_id", "d", "prior"))
  setnames(FR, c("d1", "f1", "d2", "f2"))
  stopifnot(nrow(PAT) == uniqueN(PAT$person_id))

  # Age: completed years between birth_datetime and the start of the visit.
  PAT[, adm := as.IDate(visit_start_date)][, birth := as.IDate(birth_date)]
  PAT[, age := as.integer(format(adm, "%Y")) - as.integer(format(birth, "%Y")) -
               as.integer(format(adm, "%m%d") < format(birth, "%m%d"))]
  # Blood cultures: culture measurements (the tests of sql/culture_tests.sql) whose event (field 1147049) is a
  # blood specimen (4001225).
  CULT <- MEAS[cid %in% TESTS$concept_id & evf == CID$ev_specimen & ev %in% SPEC[cid == CID$blood_specimen]$id]
  # Groups: condition Sepsis (132797) and a blood culture with value Positive (9191).
  sep_ids <- unique(CO[cid == CID$sepsis]$person_id)
  bc_ids  <- unique(CULT[vc == CID$positive]$person_id)
  PAT[, group := factor(fifelse(person_id %in% sep_ids,
                                fifelse(person_id %in% bc_ids, GROUPS[1], GROUPS[2]),
                                fifelse(person_id %in% bc_ids, GROUPS[3], GROUPS[4])), levels = GROUPS)]
  setorder(PAT, person_id)
  pid <- PAT$person_id
  has <- function(x) as.integer(pid %in% x)
  obs_persons <- function(concept, value = NULL) unique(OBS[cid == concept & (is.null(value) | vc %in% value)]$person_id)
  meas_value <- function(concept) {
    m <- MEAS[cid == concept, .(person_id, vn)]
    stopifnot(!anyDuplicated(m$person_id))
    m$vn[match(pid, m$person_id)]
  }

  # Prior infections: infectious-syndrome conditions without status; their organisms through
  # fact_relationship; MDRO observations whose event is an organism observation.
  PRIOR_INF <- CO[cid %in% OMOP_PRIOR_INFECTION & is.na(status)]
  PRIOR_INF[PAT, on = "person_id", days_before := as.integer(i.adm - as.IDate(d))]
  PRIOR_INF[, sv_filled := !is.na(sv) & !(trimws(sv) %in% c("", "NaN", "nan", "NA"))]
  # MDRO: observation 37017134 with value Positive (9191) whose event is an organism observation;
  # the ETL also keeps the negative answer (value 9189), which is not MDRO.
  MDR_OBS <- OBS[cid == CID$mdr & evf == CID$ev_observation & vc %in% CID$positive]
  mdr_on <- function(org_ids) unique(MDR_OBS[ev %in% org_ids]$person_id)
  CARR <- OBS[cid == CID$carrier]
  CARR[PAT, on = "person_id", days_before := as.integer(i.adm - as.IDate(d))]
  DRUG[PAT, on = "person_id", days_before := as.integer(i.adm - as.IDate(d))]
  FOCUS <- CO[status == CID$admission_dx]
  stopifnot(!anyDuplicated(FOCUS$person_id))
  focus <- FOCUS$cid[match(pid, FOCUS$person_id)]
  qsofa <- meas_value(CID$qsofa)

  # --- Binary rows of S3 Table --------------------------------------------------------
  B <- list()
  put <- function(section, row, x) B[[row_key(section, row)]] <<- as.integer(x)
  put("Sociodemographic data", "Over 65", PAT$age > 65)
  put("Sociodemographic data", "Men", PAT$gender_concept_id == CID$male)
  # Symptoms: any condition with the symptom concept, whatever its position. A symptom whose concept has
  # no standard equivalent in the vocabulary (Tenesmus, 4149860) is loaded with concept 0 and keeps it as
  # condition_source_concept_id. Pollakiuria (4012368 Increased frequency of urination) is in the Observation
  # domain, so the ETL loads it as an observation with no value.
  sym <- function(x) unique(c(CO[cid == x | (cid == 0 & scid %in% x)]$person_id, OBS[cid == x & is.na(vc)]$person_id))
  for (k in names(OMOP_SYMPTOMS)) put("Symptoms", k, has(sym(OMOP_SYMPTOMS[[k]])))
  for (k in names(OMOP_SIGNS)) put("Signs", k, has(CO[cid == OMOP_SIGNS[[k]]]$person_id))
  put("Signs", "Altered mental status", has(obs_persons(CID$altered_mental)))
  for (k in names(OMOP_COMORBIDITIES)) put("Comorbidities", k, has(obs_persons(CID$hist, OMOP_COMORBIDITIES[[k]])))
  put("Comorbidities", "Immunosuppression", has(obs_persons(CID$hist, CID$immunosuppression)))
  for (q in 0:3) put("Severity", sprintf("qSOFA %d", q), !is.na(qsofa) & qsofa == q)
  RF <- "Previous risk factors for MDRO"
  for (k in names(OMOP_RISK_FACTORS))
    put(RF, k, has(obs_persons(OMOP_RISK_FACTORS[[k]][1], OMOP_RISK_FACTORS[[k]][2])))
  # Prior treatment (no visit) starting not more than 365 days after admission.
  put(RF, "Antibiotics < last 3 months", has(DRUG[prior == TRUE & days_before >= -365]$person_id))
  # The syndrome was filled in only if condition_source_value is.
  put(RF, "Infection < last 12 months", has(PRIOR_INF[sv_filled == TRUE]$person_id))
  # MDRO organism linked to a prior infection that started at least one day before admission.
  inf_org <- FR[d1 == CID$dom_condition & d2 == CID$dom_observation &
                f1 %in% PRIOR_INF[!is.na(days_before) & days_before > 0]$id]
  put(RF, "MDRO infection < last 12 months", has(mdr_on(inf_org$f2)))
  put(RF, "Colonisation < last 12 months", has(CARR$person_id))
  # Carrier observation 0 to 365 days before admission with a linked organism.
  col_org <- FR[d1 == CID$dom_observation & d2 == CID$dom_observation & f1 %in% CARR$id]
  put(RF, "MDRO colonisation < last 12 months",
      has(CARR[!is.na(days_before) & days_before >= 0 & days_before <= 365 & id %in% col_org$f1]$person_id))
  for (k in names(OMOP_SITES)) put("Site of infection", k, !is.na(focus) & focus == OMOP_SITES[[k]])

  # --- Isolates: organism observations attached to a blood-culture measurement ------------------------
  ISO <- OBS[evf == CID$ev_measurement & ev %in% CULT$id,
             .(iso_id = id, person_id, org = cid, organism_code = vsv)]
  ISO[, mdr := as.integer(iso_id %in% MDR_OBS$ev)]
  # Resistance phenotypes: susceptibility measurements whose event (field 1147165) is the organism observation.
  PHEN <- MEAS[evf == CID$ev_observation & ev %in% ISO$iso_id & as.character(cid) %in% names(OMOP_PHENOTYPES)]
  PHEN[, iso_id := ev]
  PHEN[, k := OMOP_PHENOTYPES[as.character(cid)]]
  for (k in 1:12) ISO[, (sprintf("f%d", k)) := as.integer(iso_id %in% PHEN[k == ..k]$iso_id)]
  ISO[PAT, on = "person_id", `:=`(group = i.group, pid = i.person_source_value)]
  ISO[, grp := factor(as.character(group), levels = BC_GROUPS)]
  stopifnot(!anyNA(ISO$grp))
  # Taxonomy from the instance's own CONCEPT_ANCESTOR.
  roots <- TAXQ[kind == "concept"]
  enterob_root <- roots[concept_code == TAXONOMY_ROOTS[["enterobacterales"]]]$id_1
  stopifnot(length(enterob_root) == 1)
  enterob <- TAXQ[kind == "ancestor" & id_1 == enterob_root]$id_2
  named <- setNames(roots[match(NAMED_SPECIES, concept_code)]$id_1, names(NAMED_SPECIES))
  stopifnot(!anyNA(named), all(ISO$org %in% ORG$concept_id))
  ISO[, aet := fcase(org %in% named, names(named)[match(org, named)],
                     org %in% enterob, "Other Enterobacterales", default = "Other bacteria")]
  iso <- ISO[, c("pid", "iso_id", "grp", "organism_code", "aet", "mdr", sprintf("f%d", 1:12)), with = FALSE]

  src <- list(
    name = "omop", metadata = META,
    persons = data.table(pid = PAT$person_source_value, group = PAT$group),
    binary = B,
    continuous = list(age = as.numeric(PAT$age), charlson = meas_value(CID$charlson), sofa = meas_value(CID$sofa)),
    isolates = iso)
  check_source(src, rules)
  src
}
