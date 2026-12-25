# =============================================================================
# source_raw.R
# Reads the REDCap export and builds, with the rules of
# reference/rules.csv, the objects from which the tables are computed:
#   persons     one row per patient: linkage key (record_id) and clinical group
#   binary      one 0/1 vector per binary row of S3 Table
#   continuous  age, Charlson index and SOFA
#   isolates    one row per blood-culture isolate: group, organism, aetiology,
#               MDRO flag and the 12 resistance phenotypes
# Everything stays in memory: nothing at patient level is printed or written.
# =============================================================================

# Field codes of the REDCap instrument (S1 Table).
RAW_SYMPTOMS <- c("Fever" = "1", "Cough" = "2", "Shortness of breath" = "3", "Rib pain" = "4",
                  "Dysuria" = "5", "Pollakiuria" = "6", "Tenesmus" = "7", "Pain in the renal fossa" = "8",
                  "Nausea" = "9", "Vomiting" = "10", "Abdominal pain" = "11", "Diarrhoea" = "12",
                  "Skin lesions" = "13", "Mucous membranes lesions" = "14", "Cephalalgia" = "15",
                  "Joint pain" = "16")
RAW_SIGNS <- list("Tachycardia" = c("taquicardia", "1"), "Hypoxaemia" = c("hipoxemia", "1"),
                  "Hypotension" = c("hipotension", "1"), "Fever" = c("hipotermia_hipertermia", "2"),
                  "Tachypnoea" = c("taquipnea", "1"), "Altered mental status" = c("estado_mental_alterado", "1"),
                  "Hypothermia" = c("hipotermia_hipertermia", "1"))
# Comorbidity fields store the Charlson weight (1, 2, 3 or 6): presence is "not 0".
RAW_COMORBIDITIES <- c("Diabetes" = "diabetes", "Immunosuppression" = "inmunosupresion",
                       "Neoplasia" = "neoplasia", "Chronic kidney disease" = "erc",
                       "Congestive heart failure" = "insuficiencia_cardiaca",
                       "Chronic lung disease" = "e_pulmonar_cronica", "Cerebrovascular disease" = "e_cerebrovascular",
                       "Peripheral vascular disease" = "evp", "Dementia" = "demencia", "Liver disease" = "hepatopatia",
                       "Myocardial infarction" = "infarto", "Lymphoma" = "linfoma", "Leukaemia" = "leucemia",
                       "Collagenopathy" = "colagenopatia", "Peptic ulcer" = "ulcera_peptica", "AIDS" = "sida",
                       "Hemiplegia" = "hemiplejia")
RAW_RISK_FACTORS <- c("Hospital admission < last 12 months" = "hospit_ano_previo",
                      "Hospital admission < last month" = "hospit_mes_previo",
                      "Venous catheter" = "cateter_venoso", "Other indwelling devices" = "portador_otros_disposit",
                      "Ambulatory invasive procedures < last month" = "asistencia_sanitaria_prev",
                      "Urinary catheter" = "sonda_urinaria",
                      "Prosthetic surgery < last 12 months" = "cirugia_previa_con_implant",
                      "Non-prosthetic surgery < last 12 months" = "cirugia_previa_sin_implant",
                      "ICU admission < last 12 months" = "hospit_ano_previo_uci",
                      "Prosthetic cardiac valve" = "valvula_prot_cardiaca",
                      "Permanent haemodialysis" = "hemodialisis_permanente",
                      "Peritoneal dialysis" = "dialisis_peritoneal", "Nasogastric tube" = "sonda_nasogastrica",
                      "Ventriculoperitoneal shunt" = "derivacion_ventriculoper")
RAW_SITES <- c("Pulmonary" = "1", "Intra-abdominal" = "2", "Biliary" = "3", "Urinary" = "4", "Cardiovascular" = "5",
               "Skin and soft tissue" = "6", "Central Nervous System" = "7", "Venous catheter" = "8",
               "Ear, nose and throath" = "9", "Osteoarticular" = "10", "Obstetrics-gynaecological" = "11",
               "Unknown" = "12")
NAMED_SPECIES <- c("Escherichia coli" = "112283007", "Klebsiella pneumoniae" = "56415008",
                   "Staphylococcus aureus" = "3092008", "Pseudomonas aeruginosa" = "52499004",
                   "Streptococcus pneumoniae" = "9861002")

load_raw <- function(path, rules) {
  RAW <- fread(path, colClasses = "character", showProgress = FALSE, na.strings = NULL)
  RAW[, inst := suppressWarnings(as.integer(redcap_repeat_instance))]
  form <- function(name) RAW[redcap_repeat_instrument == name]

  # Patients: the row without a repeating instrument.
  P <- RAW[redcap_repeat_instrument == ""]
  stopifnot(nrow(P) == uniqueN(P$record_id))
  # Clinical groups: sepsis field (not joined with septic shock) and any positive blood culture.
  HEMO <- form("hemocultivo_de_urgencias")
  bc <- HEMO[, .(bc_pos = as.integer(any(hemo_positivo_si_no == "1"))), by = record_id]
  P <- merge(P, bc, by = "record_id", all.x = TRUE)
  P[is.na(bc_pos), bc_pos := 0L]
  P[, group := factor(fifelse(sepsis == "1", fifelse(bc_pos == 1L, GROUPS[1], GROUPS[2]),
                                             fifelse(bc_pos == 1L, GROUPS[3], GROUPS[4])), levels = GROUPS)]
  P[, adm := as.IDate(fecha_ingreso_urgencias)]
  ids <- P$record_id
  has <- function(x) as.integer(ids %in% x)
  with_adm <- function(dt) merge(dt, P[, .(record_id, adm)], by = "record_id")

  # Repeating forms, with days from the record date to admission (positive = before admission).
  SYM <- form("sintomas")[sintoma != ""]
  ATB <- with_adm(form("tratamiento_antibiotico_previo"))
  ATB[, days_before := as.integer(adm - as.IDate(fecha_administracion_antib))]
  INF <- with_adm(form("infecciones_previas"))
  INF[, days_before := as.integer(adm - as.IDate(fecha_infeccion))]
  COL <- with_adm(form("colonizaciones_previas"))
  COL[, days_before := as.integer(adm - as.IDate(fecha_colonizacion))]

  # --- Binary rows of S3 Table --------------------------------------------------------
  B <- list()
  put <- function(section, row, x) B[[row_key(section, row)]] <<- as.integer(x)
  eq <- function(field, value) P[[field]] %in% value
  put("Sociodemographic data", "Over 65", eq("mayor_65", "1"))
  put("Sociodemographic data", "Men", eq("sexo", "0"))
  # Symptoms: the symptom in any record of the form.
  for (k in names(RAW_SYMPTOMS)) put("Symptoms", k, has(SYM[sintoma == RAW_SYMPTOMS[[k]]]$record_id))
  for (k in names(RAW_SIGNS)) put("Signs", k, eq(RAW_SIGNS[[k]][1], RAW_SIGNS[[k]][2]))
  for (k in names(RAW_COMORBIDITIES)) {
    v <- P[[RAW_COMORBIDITIES[[k]]]]
    stopifnot(!any(v == ""))
    put("Comorbidities", k, v != "0")
  }
  for (q in 0:3) put("Severity", sprintf("qSOFA %d", q), eq("qsofa", as.character(q)))
  RF <- "Previous risk factors for MDRO"
  for (k in names(RAW_RISK_FACTORS)) put(RF, k, eq(RAW_RISK_FACTORS[[k]], "1"))
  # Prior antibiotic with the drug filled in, excluding records dated more than 365 days after admission.
  put(RF, "Antibiotics < last 3 months",
      has(ATB[antimicrobiano_previo != "" & (is.na(days_before) | days_before >= -365)]$record_id))
  put(RF, "Infection < last 12 months", has(INF[sindrome_infeccioso != ""]$record_id))
  # An MDRO prior infection dated at least one day before admission.
  put(RF, "MDRO infection < last 12 months",
      has(INF[bmr_infec_previa == "1" & !is.na(days_before) & days_before > 0]$record_id))
  put(RF, "Colonisation < last 12 months", has(COL[microorganismo_colonizador != ""]$record_id))
  # A colonisation dated 0 to 365 days before admission (the MDRO flag is not used).
  put(RF, "MDRO colonisation < last 12 months",
      has(COL[!is.na(days_before) & days_before >= 0 & days_before <= 365]$record_id))
  for (k in names(RAW_SITES)) put("Site of infection", k, eq("foco", RAW_SITES[[k]]))

  # --- Isolates: positive instances of the blood-culture form ----------------------------------------
  TAX <- fread(pkg_file("reference", "organism_taxonomy_snomed.csv"), colClasses = "character")
  TAX[, enterobacterales := enterobacterales == "TRUE"]
  H <- merge(HEMO, P[, .(record_id, group)], by = "record_id")
  stopifnot(nrow(H[hemo_positivo_si_no == "1" & microorganismo == ""]) == 0,
            nrow(H[hemo_positivo_si_no != "1" & microorganismo != ""]) == 0)
  ISO <- H[hemo_positivo_si_no == "1"]
  ISO <- merge(ISO, TAX[, .(snomed_code, enterobacterales)], by.x = "microorganismo", by.y = "snomed_code", all.x = TRUE)
  stopifnot(!anyNA(ISO$enterobacterales))
  ISO[, aet := fcase(microorganismo %in% NAMED_SPECIES, names(NAMED_SPECIES)[match(microorganismo, NAMED_SPECIES)],
                     enterobacterales, "Other Enterobacterales", default = "Other bacteria")]
  ISO[, grp := factor(as.character(group), levels = BC_GROUPS)]
  stopifnot(!anyNA(ISO$grp))
  ISO[, mdr := as.integer(bmr_etiologia == "1")]
  for (k in 1:12) ISO[, (sprintf("f%d", k)) := as.integer(get(sprintf("fenotipo_resistencia___%d", k)) == "1")]
  iso <- ISO[, c("record_id", "inst", "grp", "microorganismo", "aet", "mdr", sprintf("f%d", 1:12)), with = FALSE]
  setnames(iso, c("record_id", "microorganismo"), c("pid", "organism_code"))

  src <- list(
    name = "raw", md5 = unname(tools::md5sum(path)),
    persons = data.table(pid = P$record_id, group = P$group),
    binary = B,
    continuous = list(age = num(P$edad), charlson = num(P$indice_de_charlson), sofa = num(P$sofa)),
    isolates = iso)
  check_source(src, rules)
  src
}

# Every binary row of the rules has a vector, aligned with the persons, in the source.
check_source <- function(src, rules) {
  need <- rules[kind == "binary", row_key(section, row)]
  miss <- setdiff(need, names(src$binary))
  if (length(miss)) stop(src$name, ": no rule implemented for ", paste(miss, collapse = "; "))
  extra <- setdiff(names(src$binary), need)
  if (length(extra)) stop(src$name, ": rows not in reference/rules.csv: ", paste(extra, collapse = "; "))
  n <- nrow(src$persons)
  stopifnot(all(vapply(src$binary, length, 0L) == n),
            all(vapply(src$continuous, length, 0L) == n),
            !anyNA(src$persons$group), !anyDuplicated(src$persons$pid))
  invisible(TRUE)
}
