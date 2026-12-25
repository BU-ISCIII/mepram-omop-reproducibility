# Global assumptions (analyst 1: no ETL rules, no profile, no earlier specification)

Sources: OMOP CDM v5.4 specification and conventions (cdm54.html, dataModelConventions.html), THEMIS, The Book of OHDSI, the expert practices E1-E11, the vocabulary of the instance (v5.0 27-AUG-25), the data dictionary (S1 Table), rows.csv and table_shells.md. No ETL rules and no profile were available. Every representation below is therefore inferred from the conventions and the vocabulary. That is the main global risk, and it is why some queries cover more than one justified representation (E7).

## G1. Population
Every person in PERSON is a study patient (brief, section 3). cohort.sql returns every person. Row queries return person_id only and are not restricted to the cohort (the engine ignores other persons and removes duplicates).

## G2. Index date and index visit
- The index episode is the earliest VISIT_OCCURRENCE whose visit_concept_id is Emergency Room Visit (9203), Emergency Room and Inpatient Visit (262) or a descendant of either. index_date = its visit_start_date (item 2).
- Fallbacks, used only for a person without such a visit: (1) the earliest visit of any kind; (2) the earliest observation_period_start_date.
- Basis: CDM VISIT_OCCURRENCE (the ED encounter is a visit); E10.
- Several queries repeat the same CTEs (ed_vc, v, op, ix), so the anchor is identical in every file.

## G3. Concept selection (E1, E2)
- Concepts are selected as standard concepts plus their descendants in CONCEPT_ANCESTOR.
- When a descendant subtree belongs to another eCRF item, it is removed explicitly. Examples: renal or loin pain under Abdominal pain; Pyrexia of unknown origin (previous-infection option 14) and the hyperthermia concepts (sign) under Fever; AIDS/HIV under Immunodeficiency; Septic shock is never used for Sepsis; urinary and biliary infections under Infectious disease of abdomen.
- Source concept fields are used only where the natural concept is non-standard and has no valid 'Maps to' (E2): Tenesmus 267053000 (4149860), and the non-standard SOFA/qSOFA score concepts.
- No text matching on names is used.

## G4. Which table
A concept is looked up in the table of its domain: CONDITION_OCCURRENCE for Condition, OBSERVATION for Observation, MEASUREMENT for Measurement, DEVICE_EXPOSURE for Device, PROCEDURE_OCCURRENCE for Procedure, DRUG_EXPOSURE for Drug. Findings are also looked up as OBSERVATION.observation_concept_id with a Yes/No answer (attribute plus value pattern, E3). Scores are read from MEASUREMENT and OBSERVATION.

## G5. Negations and "No" answers (E5)
An OBSERVATION or MEASUREMENT row is never counted when any of the following holds:
- value_as_concept_id or qualifier_concept_id is one of: No (4188540, 45878245), Absent (4132135, 45884086), Negative (9189, 45878583), Not detected (9190, 45880296), Known absent 4253629, Definitely not present 4253746, Absence findings 4157699, Not present 45878588, No growth (4139623, 42530718), Not isolated 4142856, Not seen 4165520, False (4272339, 45880729), Unknown (4129922, 45877986), Undetermined 4160775, Normal 4069590;
- value_as_number = 0 (the eCRF codes "No" as 0);
- value_as_string is '0', 'no', 'n', 'false', 'negative', 'absent' or 'unknown'.

CONDITION_OCCURRENCE has no negation field, so a condition record is read as presence. Pre-coordinated "No history of X" concepts are never descendants of X, so they are never selected.

## G6. History (E4)
- Past history may be stored in OBSERVATION with a history attribute in observation_concept_id and the past condition, procedure, drug or device in value_as_concept_id. This is the OMOP pattern: ICD-10 "Personal history"/"Presence of" codes map to 1340204 plus 'Maps to value'.
- History attributes accepted: History of event 1340204 and all its descendants (the "within"/"longer than" variants), the non-standard 417662000 (4214956), and Co-morbid conditions 4160039.
- Comorbidities (Charlson items) are searched in three places: CONDITION_OCCURRENCE, OBSERVATION as attribute (non-negated), and the history pattern. The history pattern excludes rows whose qualifier is negative.
- Items with a time window encode the window in the attribute:
  - "< last 12 months": History of event within 1 year 1340218, or the generic 1340204/4214956.
  - "< last month": within 1 month 1340216, or within 1/2/3 weeks (1340217, 1340221, 1340223).
  - "< last 3 months" (antibiotics): any history attribute.
- A dated domain record of the same concept (for example an OBSERVATION Hospital admission) counts only when its date falls inside the window before the index date.

## G7. Facts of the ED episode (E10)
- Site of infection (item 45) is a CONDITION_OCCURRENCE of the infection syndrome in the index episode, meaning one of:
  - visit_occurrence_id = index visit and condition_start_date >= index_date;
  - no visit, and dated from index_date to the end of the index visit (+1 day).
- Records dated before the index date (previous infections) and records with status Resolved condition (32906) are excluded.
- Sepsis (item 46) is Sepsis 132797 and its descendants, minus the Septic shock 196236 subtree, at any date.
- Symptoms and signs have no time window, because the row definitions give none.

## G8. Microbiology (E6, E8, E9)
- **Blood culture record:** a MEASUREMENT that meets one of these conditions:
  - its test names blood: LOINC 600-7, 17928-3, 17934-1, 48727-2, 48724-9, 601-5, 107186-9, 107187-7, 90423-5, or SNOMED Blood culture 30088009 and its descendants;
  - it is a generic culture test (6463-4, 11475-1, 41852-5, 43409-2, 580-1, 635-3) linked to a SPECIMEN whose specimen_concept_id is Blood specimen 119297000 (4001225) or a descendant, or linked to a blood-specific culture measurement.
- **Links:** measurement_event_id/observation_event_id with their field concepts, and FACT_RELATIONSHIP (both directions). Links are never rebuilt from dates. A generic test without a linked blood specimen is not a blood culture (E6, E9).
- **Episode filter:** the record is linked to the index visit (any date, because the definition says "whatever its date"), or it has no visit and is dated on or after index_date. This keeps out cultures of previous infections, which are dated before the index.
- **Positive (item 95 = Yes):** value_as_concept_id is an organism (descendant of Organism 410607006, concept 4259632) or a positive answer (Positive 9191/45884084, Detected 4126681/45877985, Present 4181412/45879438).
- **Positive records without an organism in the value:** they take the organism from a directly linked organism record. Without a linked organism, they are isolates only when the patient has no organism-valued record, so that one isolate is not counted twice.
- isolate_id = 'm' || measurement_id.
- **MDRO (item 98):** the isolate reaches a non-negated MDRO record within 2 link hops through measurement or observation nodes. MDRO concepts: Multidrug-resistant bacteria 713351000 (37017134) and descendants, the MDRO and Multi-resistant LOINC answers, infections caused by antimicrobial-resistant or multiple-drug-resistant bacteria, Resistant bacteria 4249826, and the LOINC MDR-organism tests.
- **Phenotypes (item 99):** an isolate has a phenotype when it reaches, in the same way, a susceptibility measurement whose test falls in the LOINC hierarchy of the antibiotic of that phenotype, with value Resistant (4148441, 45878594, 1075633). A bare record counts too, unless its value is susceptible, intermediate or negative.
- The organism, MDRO flag and phenotypes are never inferred from the person or the date.

## G9. Aetiology
The row definitions are applied literally (E11):
- exact concept of the five SNOMED species (4011683, 4209452, 4149419, 4198675, 4321152);
- otherwise a descendant of Enterobacterales 4166716 gives 'Other Enterobacterales';
- everything else, including a missing organism, gives 'Other bacteria'.

## G10. Repeatable "previous" forms
- **Previous infection (item 75):** any of these three:
  - a history observation whose value is an infection: descendant of Infectious disease 432250 or of Pyrexia of unknown origin 4328373, minus HIV, viral hepatitis, sepsis and septic shock, which belong to other items;
  - an infection condition dated before the index date or with status Resolved;
  - an EPISODE with an infection object that starts before the index date.
- **Previous colonisation:** Carrier of infectious organism 66598005 (4280828) and its descendants, as attribute or as history value.
- **Previous antibiotic:** an ATC J descendant, either as a history value or as a DRUG_EXPOSURE that is not the empirical ED treatment. Records on the index date, and visit-linked records after the index date, are treated as empirical. Records dated more than 365 days after the index date are not counted (row definition).
- **Previous MDRO infection:** a non-negated MDRO record dated strictly before the index date that is not linked (up to 2 hops) to a colonisation record.

## G11. Scores
- Charlson Comorbidity Index 762713009 (42538860); the age-adjusted index 715970 is a fallback only.
- SOFA Total Score LOINC 96790-1 (1616852) or SNOMED SOFA 459231000124102 (36684937); 96789-3 (1616328) and the non-standard SOFA score concepts are fallbacks.
- qSOFA LOINC 96791-9 (1616732) or SNOMED 1052121000000102 (506600).
- The value is value_as_number from MEASUREMENT or OBSERVATION. One value per patient: preferred concept first, then the record closest to the index date, then the lowest id.

## G12. Age
- If a recorded age exists (item 4, as OBSERVATION Age 30525-0 / 3022304, Age - Reported 21612-7 / 3007191, or Age calculated 29553-5 / 3023631), the record closest to the index date is used.
- Otherwise age = completed years between the birth date and index_date. The birth date is birth_datetime, or year/month/day of birth with a missing month or day set to 1.
- Over 65 = floor(age) >= 66 (row definition, E11).

## G13. Data-dependent fallbacks
In two rows, a fallback branch runs only when the primary representation is entirely absent from the instance. This tests for existence and never adds rows when the primary representation exists, so it does not weaken E7:
- s3_29, sign Fever: the fallback is Fever records dated on the index date.
- s3_81, Unknown site: the fallback is patients without any other site record.
