# =============================================================================
# make_white_box.R: writes the white-box specification with the common interface of the analysts
# -----------------------------------------------------------------------------
# Translates into one SQL query per row the OMOP rules of the first layer (layer1/R/source_omop.R), written with knowledge
# of the ETL. It is the positive control of the engine: run with engine.R it must give the 942 figures and the 101 p values.
# Usage (no database needed): Rscript layer2/engine/make_white_box.R [output_folder]
#   default: layer2/specifications/white_box
# =============================================================================
local({
  a <- commandArgs(FALSE); f <- sub("^--file=", "", a[startsWith(a, "--file=")])
  LAYER2 <<- normalizePath(file.path(dirname(f), ".."), winslash = "/")
})
suppressPackageStartupMessages(library(data.table))
arg <- commandArgs(TRUE)
out <- if (length(arg)) arg[1] else file.path(LAYER2, "specifications", "white_box")
dir.create(file.path(out, "rows"), recursive = TRUE, showWarnings = FALSE)
w <- function(file, ...) writeLines(c(...), file.path(out, file), useBytes = TRUE)
rows <- fread(file.path(LAYER2, "materials", "inputs", "rows.csv"), encoding = "UTF-8")

IDX <- "with idx as (select v.person_id, v.visit_start_date as index_date from @cdm.visit_occurrence v)"
w("cohort.sql",
  "-- White box: sepsis and positive blood culture groups",
  "with bc as (",
  "  select distinct m.person_id",
  "  from @cdm.measurement m",
  "  join @cdm.specimen s on s.specimen_id = m.measurement_event_id",
  "  where m.measurement_concept_id in (select concept_id from @cdm.concept where vocabulary_id = 'LOINC'",
  "    and concept_code in ('600-7', '601-5', '5883-4', '38401-6', '11475-1')) and m.meas_event_field_concept_id = 1147049",
  "    and s.specimen_concept_id = 4001225 and m.value_as_concept_id = 9191),",
  "sep as (select distinct person_id from @cdm.condition_occurrence where condition_concept_id = 132797)",
  "select p.person_id, v.visit_start_date as index_date,",
  "       case when sep.person_id is null then 0 else 1 end as sepsis,",
  "       case when bc.person_id is null then 0 else 1 end as bc_positive",
  "from @cdm.person p",
  "join @cdm.visit_occurrence v on v.person_id = p.person_id",
  "left join sep on sep.person_id = p.person_id",
  "left join bc on bc.person_id = p.person_id")
AGE <- "extract(year from age(v.visit_start_date, p.birth_datetime::date))"
w("age.sql", sprintf("select p.person_id, %s as age from @cdm.person p join @cdm.visit_occurrence v on v.person_id = p.person_id", AGE))
w("charlson.sql", "select person_id, value_as_number as value from @cdm.measurement where measurement_concept_id = 42538860")
w("sofa.sql", "select person_id, value_as_number as value from @cdm.measurement where measurement_concept_id = 1616852")

cond <- function(x) sprintf("select person_id from @cdm.condition_occurrence where condition_concept_id = %s", x)
sym <- function(x) sprintf("select person_id from @cdm.condition_occurrence where condition_concept_id = %1$s or (condition_concept_id = 0 and condition_source_concept_id = %1$s)", x)
obs <- function(c, v) sprintf("select person_id from @cdm.observation where observation_concept_id = %s and value_as_concept_id in (%s)", c, paste(v, collapse = ", "))
site <- function(x) sprintf("select person_id from @cdm.condition_occurrence where condition_status_concept_id = 32890 and condition_concept_id = %s", x)
PRIOR_INF <- "4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811, 4193176, 4028265, 4193988, 4028070, 4327875, 4328373"
q <- list(
  s3_06 = sprintf("select p.person_id from @cdm.person p join @cdm.visit_occurrence v on v.person_id = p.person_id where %s > 65", AGE),
  s3_07 = "select person_id from @cdm.person where gender_concept_id = 8507",
  s3_09 = sym(437663), s3_10 = sym(312437), s3_11 = sym(254761), s3_12 = sym(200219), s3_13 = sym(441408),
  s3_14 = sym(197684), s3_15 = sym(196523), s3_16 = sym(4012551), s3_17 = sym(77074), s3_18 = sym(31967),
  s3_19 = sym(4316083), s3_20 = sym(378253), s3_21 = sym(4182327), s3_22 = "select person_id from @cdm.observation where observation_concept_id = 4012368 and value_as_concept_id is null", s3_23 = sym(4077967),
  s3_24 = sym(4149860),
  s3_26 = cond(444070), s3_27 = cond(437390), s3_28 = cond(317002), s3_29 = cond(4178904), s3_30 = cond(317376),
  s3_31 = "select person_id from @cdm.observation where observation_concept_id = 436222",
  s3_32 = cond(435371),
  s3_34 = obs(1340204, c(201820, 442793)), s3_35 = obs(1340204, 4242843), s3_36 = obs(1340204, c(443392, 432851)),
  s3_37 = obs(1340204, 46271022), s3_38 = obs(1340204, 319835), s3_39 = obs(1340204, 255573),
  s3_40 = obs(1340204, 381316), s3_41 = obs(1340204, 321052), s3_42 = obs(1340204, 4182210),
  s3_43 = obs(1340204, 194984), s3_44 = obs(1340204, 4329847), s3_45 = obs(1340204, 432571),
  s3_46 = obs(1340204, 317510), s3_47 = obs(1340204, 255334), s3_48 = obs(1340204, 4027663),
  s3_49 = obs(1340204, 4267414), s3_50 = obs(1340204, 374022),
  s3_54 = "select person_id from @cdm.measurement where measurement_concept_id = 1616732 and value_as_number = 0",
  s3_55 = "select person_id from @cdm.measurement where measurement_concept_id = 1616732 and value_as_number = 1",
  s3_56 = "select person_id from @cdm.measurement where measurement_concept_id = 1616732 and value_as_number = 2",
  s3_57 = "select person_id from @cdm.measurement where measurement_concept_id = 1616732 and value_as_number = 3",
  s3_59 = obs(1340218, 8715),
  s3_60 = c(IDX, "select d.person_id from @cdm.drug_exposure d join idx on idx.person_id = d.person_id",
            "where d.visit_occurrence_id is null and d.drug_exposure_start_date <= idx.index_date + 365"),
  s3_61 = c("select person_id from @cdm.condition_occurrence",
            sprintf("where condition_concept_id in (%s) and condition_status_concept_id is null", PRIOR_INF),
            "  and condition_source_value is not null and trim(condition_source_value) not in ('', 'NaN', 'nan', 'NA')"),
  s3_62 = obs(1340216, 8715), s3_63 = obs(1340204, 4214115), s3_64 = obs(1340204, 37204303), s3_65 = obs(1340216, 4004517),
  s3_66 = c(IDX,
            "select c.person_id",
            "from @cdm.condition_occurrence c",
            "join idx on idx.person_id = c.person_id",
            "join @cdm.fact_relationship fr on fr.domain_concept_id_1 = 19 and fr.fact_id_1 = c.condition_occurrence_id",
            "  and fr.domain_concept_id_2 = 27 and fr.relationship_concept_id = 44818768",
            "join @cdm.observation m on m.observation_event_id = fr.fact_id_2 and m.obs_event_field_concept_id = 1147165",
            "  and m.observation_concept_id = 37017134 and m.value_as_concept_id = 9191",
            sprintf("where c.condition_concept_id in (%s) and c.condition_status_concept_id is null", PRIOR_INF),
            "  and c.condition_start_date < idx.index_date"),
  s3_67 = obs(1340204, 36715149), s3_68 = obs(1340218, 37204304),
  s3_69 = "select person_id from @cdm.observation where observation_concept_id = 4280828",
  s3_70 = obs(1340218, 4301351), s3_71 = obs(1340218, 4138933),
  s3_72 = c(IDX,
            "select o.person_id",
            "from @cdm.observation o",
            "join idx on idx.person_id = o.person_id",
            "where o.observation_concept_id = 4280828",
            "  and o.observation_date between idx.index_date - 365 and idx.index_date",
            "  and exists (select 1 from @cdm.fact_relationship fr where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27",
            "              and fr.relationship_concept_id = 44818768 and fr.fact_id_1 = o.observation_id)"),
  s3_73 = obs(1340204, 4145884), s3_74 = obs(1340204, 4120120), s3_75 = obs(1340204, 4324124),
  s3_76 = obs(1340204, 4227418), s3_77 = obs(1340204, 4188466),
  s3_79 = site(81902), s3_80 = site(4028389), s3_81 = site(432250), s3_82 = site(4028062), s3_83 = site(3655135),
  s3_84 = site(4029043), s3_85 = site(4181811), s3_86 = site(4181583), s3_87 = site(4028265), s3_88 = site(4193176),
  s3_89 = site(4028070), s3_90 = site(4193182))
binary_ids <- rows[kind == "binary", row_id]
stopifnot(setequal(names(q), binary_ids))
for (k in names(q)) w(file.path("rows", paste0(k, ".sql")), sprintf("-- White box: %s", rows[row_id == k, label]), q[[k]])

BC <- c("bc as (",
        "  select m.measurement_id, m.person_id",
        "  from @cdm.measurement m",
        "  join @cdm.specimen s on s.specimen_id = m.measurement_event_id",
        "  where m.measurement_concept_id in (select concept_id from @cdm.concept where vocabulary_id = 'LOINC'",
        "    and concept_code in ('600-7', '601-5', '5883-4', '38401-6', '11475-1')) and m.meas_event_field_concept_id = 1147049",
        "    and s.specimen_concept_id = 4001225)")
w("isolates.sql",
  "-- White box: organisms attached (1147138) to a blood culture",
  "with", BC[-length(BC)], paste0(BC[length(BC)], ","),
  "named as (",
  "  select concept_id, case concept_code when '112283007' then 'Escherichia coli' when '56415008' then 'Klebsiella pneumoniae'",
  "    when '3092008' then 'Staphylococcus aureus' when '52499004' then 'Pseudomonas aeruginosa'",
  "    when '9861002' then 'Streptococcus pneumoniae' end as aetiology",
  "  from @cdm.concept where vocabulary_id = 'SNOMED' and concept_code in ('112283007', '56415008', '3092008', '52499004', '9861002')),",
  "enterobacterales as (",
  "  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca",
  "  join @cdm.concept c on c.concept_id = ca.ancestor_concept_id and c.vocabulary_id = 'SNOMED' and c.concept_code = '417937002')",
  "select o.observation_id as isolate_id, o.person_id, o.observation_concept_id as organism_concept_id,",
  "       coalesce(n.aetiology, case when o.observation_concept_id in (select concept_id from enterobacterales) then 'Other Enterobacterales'",
  "                                  else 'Other bacteria' end) as aetiology,",
  "       case when exists (select 1 from @cdm.observation x where x.observation_concept_id = 37017134 and x.value_as_concept_id = 9191",
  "                         and x.obs_event_field_concept_id = 1147165 and x.observation_event_id = o.observation_id) then 1 else 0 end as mdro",
  "from @cdm.observation o",
  "join bc on bc.measurement_id = o.observation_event_id",
  "left join named n on n.concept_id = o.observation_concept_id",
  "where o.obs_event_field_concept_id = 1147138")
w("phenotypes.sql",
  "-- White box: susceptibility measurements attached (1147165) to the organism",
  "select m.measurement_event_id as isolate_id,",
  "       case m.measurement_concept_id when 3025242 then 1 when 3009403 then 1 when 3009016 then 2 when 3014271 then 3",
  "         when 3035366 then 4 when 3022324 then 5 when 3025361 then 6 when 3006072 then 7 when 3024521 then 8",
  "         when 3023143 then 9 when 3009196 then 10 when 43533627 then 11 when 43533628 then 12 end as phenotype",
  "from @cdm.measurement m",
  "where m.meas_event_field_concept_id = 1147165",
  "  and m.measurement_concept_id in (3025242, 3009403, 3009016, 3014271, 3035366, 3022324, 3025361, 3006072, 3024521,",
  "                                   3023143, 3009196, 43533627, 43533628)")
cat("White-box specification written to", out, ":", length(q), "binary rows\n")
