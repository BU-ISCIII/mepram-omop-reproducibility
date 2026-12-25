# Global assumptions (analyst1_black)

Materials used: OMOP CDM v5.4 specification and conventions, expert practices E1-E11, the instance vocabulary (release v5.0 27-AUG-25, searched with grep), `inputs/` (data dictionary, rows.csv, table_shells.md). My folder holds no ETL rules, no profile and no earlier specification, so every representation below is a decision taken from the CDM, the conventions and the vocabulary alone. Each decision says what it rests on.

## A1. Cohort and index date
- Every row of PERSON is a study patient (brief §3). `cohort.sql` returns one row per PERSON row.
- Index date = earliest `visit_start_date` of an Emergency Room Visit (9203) or Emergency Room and Inpatient Visit (262), with their descendants. If the person has none, it is the earliest visit of any kind. If there is no visit, it is the earliest `observation_period_start_date`. Rests on: CDM VISIT_OCCURRENCE (an ED encounter is an ER visit concept); brief §3 (item 2, ED admission date, is the index date); E10.
- Episode visits = the person's ER visits plus any of the person's visits that start on or after the index date (for example an inpatient stay that continues the ED episode). Every person has a single study episode (brief §3).

## A2. How each kind of data is looked for (representation patterns)
For each finding I select standard concepts with descendants from CONCEPT_ANCESTOR (E1) and search these patterns:
- P1: the domain table of the concept (CONDITION_OCCURRENCE, OBSERVATION, MEASUREMENT, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE, DRUG_EXPOSURE). I search only the tables that the concepts' domains, or the eCRF item, make plausible.
- P2: OBSERVATION whose `observation_concept_id` is the finding and whose value is an answer (Yes/No item stored with an answer). The row counts only if it is not negated (A3).
- P3: OBSERVATION whose attribute asserts its value (E3), with `value_as_concept_id` in the finding set. The attribute groups are:
  - ATTR_FINDING (current findings: symptoms, signs): 46234710 Symptom (LOINC 75325-1), 46234706 Clinical finding (LOINC 75321-0), 4160001 Clinical finding present (SNOMED 373573001), 37158808 Chief complaint (SNOMED 1269489004).
  - ATTR_DX (diagnoses: sepsis, site of infection, comorbidities): 3027027 Diagnosis (LOINC 29308-4), 4234469 Diagnosis (SNOMED 439401001), 46234711 Problem (LOINC 75326-9), 4160001, 46234706.
  - HIST (past history, E4): descendants of 1340204 "History of event" (OMOP Extension). In this vocabulary release, the SNOMED "History of X", "X in situ" and ICD-10 "Presence of X" concepts are non-standard and map to 1340204 with 'Maps to value' X (checked: 4163874, 4077982, 4188164, 40486191, 4208026, 42709970, 4265443, 45605183). I also add the non-standard 4214956 History of clinical finding in subject, 4215685 History of procedure, 4058419 History of surgery, and the LOINC attribute 3002660 History of Past illness.
  - HIST windows: the OMOP Extension variants are a hierarchy under 1340204. "Within 1 month" (1340216) is a descendant of "within 3 months" (1340222), which is a descendant of "within 1 year" (1340218). Items with a 1-month window use descendants of 1340216. Items with a 12-month window use HIST minus the descendants of 1340216 wherever a 1-month item shares the same value (hospital admission). This keeps item 60 apart from item 61.
- P4 (source concepts, E2): used only where the natural concept is non-standard and has no valid 'Maps to' (for example SNOMED 267053000 Tenesmus, deprecated).

## A3. Negations (E5)
A record never counts if it states the absence of the finding. On OBSERVATION and MEASUREMENT rows I exclude:
- `value_as_concept_id` or `qualifier_concept_id` in NEG, where NEG = 4188540 No, 45878245 No (LA32-8), 9189 Negative, 45878583 Negative (LA6577-6), 4132135 Absent, 45884086 Absent (LA9634-2), 9190 Not detected, 45880296 Not detected (LA11883-8), 4124462 None, 45878582 None (LA137-2), 45878588 Not present (LA14895-9), 4272339 False, 45880729 False (LA14496-6), 4129922 Unknown, 45877986 Unknown (LA4489-6), 4301433 Not done, 45878559 Not done (LA6630-3). Unknown and Not done are not a "Yes" in the source.
- `value_as_number = 0` (a 0/1 flag stored as a number).
- `value_as_string` in ('0','no','n','false','negative','absent','none','unknown','not present','not detected'). The Spanish 'no' is covered.

Context-dependent negation concepts (for example 4012365 "No tenesmus", "No history of ...") are never in a finding set, because they are not descendants of the finding. CONDITION_OCCURRENCE rows are taken as positive assertions: CDM v5.4 has no negation field there, and the user guide says negative findings are not recorded in it. Under HIST and ATTR_* patterns the qualifier is still checked against NEG.

## A4. Standard versus source concepts; descendants (E1, E2)
- Standard fields first. CONCEPT_ANCESTOR is assumed to hold the self-row (min_levels 0) of every standard concept. Where a set lists a concept explicitly, I write it in the SQL as well, so the query does not depend on that row.
- Descendants are included except where another eCRF item can produce a descendant concept. In those cases the descendant branch is excluded explicitly (A5) instead of giving up descendants altogether.
- Name matching is used in two places only: (i) LOINC susceptibility tests, matched by the structured prefix "<drug> [Susceptibility]"; (ii) CDM field concepts ('specimen.specimen_id' and similar, vocabulary 'CDM'). Both are exact structured names. RATIONALE says what they could catch by mistake.

## A5. Collisions between eCRF items (handled by concept exclusions)
- Symptom Fever (item 33=1) versus sign hyperthermia (item 36=2) versus previous infection "Fever of unknown origin" (item 75=14). The symptom set is Fever 437663 and descendants, minus Pyrexia of unknown origin 4328373 and minus Fever greater than 100.4 F 4141062 (= 38 C, the natural code for ">38 C"). The sign set is 4178904 Body temperature above reference range (SNOMED 50177009, the former "Hyperthermia"), 37162916 Hyperthermia and 4141062, each with descendants, but never Fever 437663.
- Symptom sets exclude every descendant of 432250 Infectious disease (sites and previous infections produce infection concepts). Skin and mucosal lesion sets also exclude descendants of 438112 Neoplastic disease (item 21 cancer types).
- Sepsis excludes septic shock (196236 and descendants; item 47 is a separate item) and catheter or line sepsis concepts (763164, 763165, 1076394, 37395591), which a venous-catheter site of infection could produce.
- Rows for site of infection versus previous infections, and blood cultures versus previous-infection cultures: these are separated by episode membership (A6), not by concept.
- Hospital admission sets exclude Emergency room admission 4176269 and Hospital admission, transfer from emergency department 762839 (both denote the index ED episode). Item 60 versus item 61 is handled by the HIST windows (A2).
- Dialysis: haemodialysis uses Dependence on hemodialysis and Hemodialysis, plus the generic 4019967 without descendants; peritoneal dialysis uses only its own concepts.
- Lymphoma and leukaemia are excluded from solid neoplasm.

## A6. Time anchors and episode membership (E10, E11)
- No date filter is applied unless a row definition asks for one (E11): s3_60 (antibiotic date ≤ index + 365 days), s3_66 (previous infection date < index), s3_72 (colonisation date between index − 365 and index days). Rows defined "whatever its date" or "no date restriction" get no date filter.
- ED-episode records (site of infection) must satisfy: (`visit_occurrence_id` is an episode visit or is null) and record date ≥ index − 1 day. The day of slack covers ED admissions around midnight. Records of previous infections or colonisations are the complement: linked to another visit, or dated before index − 1.
- Blood cultures, defined "whatever its date": a row is in the episode if `visit_occurrence_id` is an episode visit, whatever its date, or if it has no visit and is dated ≥ index − 1 day. This is the only way to keep out previous-infection cultures with a blood specimen (item 76 can be blood, and item 77 is always "positive") without dropping mis-dated ED cultures that are linked to the ED visit.

## A7. Links between rows (E8, E9)
- Links are read in both directions of FACT_RELATIONSHIP, using domain concept_ids 21 Measurement, 27 Observation, 36 Specimen. They are also read from `measurement_event_id`/`meas_event_field_concept_id` and `observation_event_id`/`obs_event_field_concept_id`, where the field concept is resolved from CONCEPT (vocabulary 'CDM', names 'measurement.measurement_id', 'observation.observation_id', 'specimen.specimen_id'). Both v5.3 and v5.4 field concept_ids exist and both are caught.
- A specimen type is read only from the linked SPECIMEN row (E9). A generic culture test such as LOINC 6463-4 counts as a blood culture only if it is linked to a SPECIMEN that descends from 4001225 Blood specimen. Blood-specific tests (LOINC "... in Blood by ... culture", SNOMED 4107893 Blood culture and descendants) count without a specimen.
- No link is ever rebuilt from dates or from person alone (E8). MDRO flags and phenotypes reach an isolate only through an explicit link to the culture row. They can also come one hop further, through a row linked to it (organism row or specimen). A specimen hop counts only when the specimen belongs to a single isolate.

## A8. Microbiology
- Blood-culture result rows are MEASUREMENT rows (A7) in the episode (A6) whose `value_as_concept_id` is an organism (descendant of 4259632 Organism, SNOMED 410607006) or a positive answer (9191, 45884084 Positive; 4126681, 45877985 Detected; 4188539, 45877994 Yes; 4181412, 45879438 Present). Negative cultures (Negative, No growth and the like) never qualify.
- BC+ = at least one such row (brief §3).
- Isolates: each organism-valued blood-culture row is one isolate, with its organism taken from `value_as_concept_id`. This follows the usual microbiology representation: culture test plus organism as value, one row per organism. For a person who has no organism-valued row, each positive-answer row is one isolate, and its organism is read from a linked row (direct link or same specimen). Without a link the organism is 0, which falls into "Other bacteria".
- Aetiology uses exact concepts as the row definitions say (E11): 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae. Other descendants of 4166716 Enterobacterales are "Other Enterobacterales". Everything else, fungi included, is "Other bacteria".
- MDRO (item 98) = a linked row whose concept is an MDRO concept with a non-negative value, or whose value is an MDRO concept. MDRO concepts: descendants of 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism, 37018321 Extensively drug resistant bacteria, plus 36307673 MDRO (LA27848-3), 1621092 Multi-resistant (LA31908-9), 1988251 MDR gram-negative classification, 21491103 MDR gram-negative organism identified by culture.
- Phenotypes (item 99) = linked MEASUREMENT rows of LOINC "<drug> [Susceptibility]" tests (any method) whose value is Resistant (4148441, 45878594). LOINC susceptibility tests are the only standard representation that covers all 12 codes. SNOMED has resistance-specific organisms only for codes 1-3. Drug mapping: 1 ampicillin, penicillin, penicillin G; 2 methicillin, oxacillin, cefoxitin; 3 vancomycin; 4 amoxicillin+clavulanate; 5 piperacillin+tazobactam; 6 ceftriaxone, cefotaxime; 7 cefepime; 8 ceftazidime; 9 ciprofloxacin; 10 meropenem; 11 ceftolozane+tazobactam; 12 ceftazidime+avibactam.

## A9. Numeric items (one value per patient)
- Age: a recorded age (OBSERVATION or MEASUREMENT with 3022304, 3007191, 3023631, 4314456, 4265453 or 40766621 and a value of 0 to 130) is used if present, because it is item 4 itself. Otherwise age is completed years between the birth date (birth_datetime, else year/month/day of birth) and the index date. If only year_of_birth exists, the year difference is used.
- Charlson: 42538860 Charlson Comorbidity Index (SNOMED 762713009), with 715970 Age-adjusted Charlson as second choice.
- SOFA total: 1616852 SOFA Total Score (LOINC 96790-1) and 36684937 Sequential Organ Failure Assessment (SNOMED, the target of every SOFA score concept), then 1616328 (LOINC 96789-3). Component scores are never used.
- qSOFA: 506600 (SNOMED) and 1616732 Quick SOFA score (LOINC 96791-9).
- Values come from `value_as_number`, or from a purely numeric source/string value. Both MEASUREMENT and OBSERVATION are searched. If several values exist, the order is: preferred concept, then closest to the index date, then lowest record id.

## A10. Demographics
Sex: `gender_concept_id` 8507. If the concept is 0 or null, the eCRF code in `gender_source_value` is used instead ('0' = Male, item 5).

## A11. Deliberately not done (E7)
- Numeric vital signs are not used to derive sign flags, because the eCRF thresholds are unknown and the flags are separate items.
- Bacteraemia condition concepts are not used as BC+ evidence.
- Organism observations that are not linked to a blood-culture row are not used as isolates.
- Dates are not used to link MDRO or phenotype rows.
- Custom 2-billion concepts cannot be anticipated. Rows whose items have no plausible standard concept are marked low confidence.
