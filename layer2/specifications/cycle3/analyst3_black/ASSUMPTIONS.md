# ASSUMPTIONS (global decisions)

Scope. Specification for S3-S5 Table of MePRAM-Cohort on its OMOP CDM v5.4 instance, written without ETL rules, profile or earlier specification. Every representation is decided from the OMOP CDM v5.4 documentation and conventions, the practices E1-E11 (expert_practice.md), the data dictionary and row definitions, and the instance vocabulary (v5.0 27-AUG-25). Concept ids were checked in vocabulary/ (see VOCABULARY_LOG.md).

## A1. Population
Every PERSON row is a study patient (BRIEF section 3). cohort.sql returns one row per PERSON row. Row files return person_id only, without a cohort join (the engine ignores persons outside the cohort and removes duplicates).

## A2. Index date
index_date = earliest visit_start_date of the person's VISIT_OCCURRENCE with visit_concept_id 9203 (Emergency Room Visit) or 262 (Emergency Room and Inpatient Visit). Fallback 1: earliest visit of any type. Fallback 2: earliest observation_period_start_date. Rests on BRIEF section 3 (index date = item 2; one ED episode per patient) and the CDM VISIT_OCCURRENCE table. The same CTE (idx) is repeated in every file that needs it.

## A3. Index episode versus other records
Index-episode visits = the person's visits that start on or after index_date (the eCRF records nothing after the episode, so an ED visit and a following admission both count). A record belongs to the episode when its visit_occurrence_id is an index-episode visit. A record without a visit belongs to it only when its table holds no visit link at all (no row of that table has a visit_occurrence_id) and its date is on or after index_date. Rests on E10 (the visit link tells the presenting episode from history) and E8 (no link is rebuilt from dates; the date rule applies only where the ETL left the whole table unlinked).
The rule is used only where another eCRF section produces the same concepts: site of infection (s3_79-s3_90) versus previous infections (s3_61); blood-culture isolates versus previous-infection, colonisation and other cultures; empirical versus previous antibiotics (s3_60). Rows whose concepts can come from one eCRF item only carry no time or visit restriction.

## A4. Where each kind of item is searched
(a) Clinical Yes/No items: the item's standard concept set as the event concept of CONDITION_OCCURRENCE, OBSERVATION and MEASUREMENT, plus PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE for procedures and devices. The CDM routes a concept to the table of its domain. Looking for the same precise concept set in the neighbouring clinical tables covers ETLs that load eCRF answers as OBSERVATION rows, and it adds no new concept (E7).
(b) History (E4): OBSERVATION with observation_concept_id in the OMOP Extension "History of event" family 1340204-1340226 (all standard), with value_as_concept_id in the item's concept set. The SNOMED attributes 4214956 History of clinical finding in subject and 4215685 History of procedure are non-standard and have 'Maps to' 1340204. Used for comorbidities, MDRO risk factors (with the window rules of A7), previous infections, colonisations and antibiotics. Not used for symptoms, signs, sepsis, site of infection or scores, which belong to the current episode. Other attributes (family history 4167217, 'No history of ...') are not accepted (E3).
(c) Scores: value_as_number of MEASUREMENT or OBSERVATION with the score concept. One value per patient: preferred concept first, then the record nearest to index_date.
(d) Microbiology: a culture result is a MEASUREMENT whose value_as_concept_id is a SNOMED organism, or an OBSERVATION whose concept or value is an organism. The specimen type comes from a linked SPECIMEN row unless the test concept itself names blood (E9). The MDRO flag and the resistance phenotypes come from rows linked to the isolate (A10).
(e) Drugs: DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id under ATC J (21602795), plus history rows whose value is such a drug.

## A5. Negations and answer values (E5)
CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE record observed events only (CDM user guide), so a row there counts as present. In OBSERVATION and MEASUREMENT, when the item concept is the attribute, a row is excluded in three cases: its value_as_concept_id or qualifier_concept_id is in NEG; its only value is value_as_number = 0 (0/1 coding of the eCRF); or its value_as_string is a negative word (no, n, 0, false, absent, negative, none). History rows are excluded when qualifier_concept_id is in NEG.
NEG = 4188540 No, 45878245 No (LOINC LA32-8), 4132135 Absent, 45884086 Absent (LOINC), 9189 Negative, 45878583 Negative (LOINC), 9190 Not detected, 45880296 Not detected (LOINC), 36309158 Not detected/negative, 4124462 None, 45878582 None (LOINC), 45878588 Not present, 4272339 False, 45880729 False (LOINC), 4129922 Unknown, 45877986 Unknown (LOINC), 4294169 Not applicable, 45882470 Not applicable (LOINC), 4139623 No growth.
POS (culture positive without an organism) = 9191 Positive, 45884084 Positive (LOINC), 4126681 Detected, 45877985 Detected (LOINC), 4181412 Present, 45879438 Present (LOINC), 4188539 Yes, 45877994 Yes (LOINC).
Missing answers are not imputed (E6). A patient without a record is not counted in a binary row and has no value in charlson.sql or sofa.sql.

## A6. Items with more than two answers
Diabetes (27), neoplasia (20) and liver disease (25): every non-zero answer counts, so any concept of the item's set counts, whatever severity concept the ETL chose. Item 36: answers 1 and 2 are separate rows with separate concept sets (hypothermia, hyperthermia). Site of infection (45): one concept set per answer. qSOFA: value_as_number equal to 0, 1, 2 or 3.

## A7. Time windows
Windows printed in item labels (last 12 months, last month, last 3 months) are not re-checked against dates unless the row definition says so (E11). Rows s3_60, s3_66 and s3_72 have explicit date rules and follow them. Window-specific history attributes are used only to separate items 60 and 61, which share the concept 'Hospital admission'. s3_62 accepts 1340216 (within 1 month) and shorter windows (1340217, 1340221, 1340223). s3_59 accepts 1340204 and the windows from 2 months to 1 year (1340218, 1340220, 1340222, 1340226). The other windowed items (62-65) have their own concepts and accept 1340204 and every 'within' window (1340216-1340226).

## A8. Standard and source concepts (E2)
Standard concept fields come first. Source concepts are accepted only where the natural concept is not standard: drug_source_concept_id for ATC codes (classification concepts), and any SNOMED concept of class Organism, standard or not, as an organism value. The vocabulary search found no item whose natural concept is non-standard without a valid 'Maps to': SOFA 37156961 maps to 36684937, qSOFA 506601 maps to 506600, and the history attributes map to 1340204.

## A9. Descendants (E1)
Concept sets use CONCEPT_ANCESTOR descendants (self included) of the chosen ancestors. Descendants that another eCRF item can produce are removed explicitly. Examples: Pyrexia of unknown origin is removed from symptom Fever; Renal pain from Abdominal pain; Shock from Hypotension; AIDS/HIV from Immunosuppression; haematological malignancies from solid Neoplasia. ICU admission is not under Hospital admission, so it needs no removal.
Exceptions to E1, decided by E11: the five named species of S4 are matched exactly (the rows say "organism is SNOMED CT ..."), while Other Enterobacterales uses the descendants of 417937002. Generic items whose descendants belong to other items (surgery, other indwelling devices, unknown site) use exact concepts.

## A10. Links between rows (E8)
Links are read from three places: measurement_event_id with meas_event_field_concept_id; observation_event_id with obs_event_field_concept_id (the field identified by the CDM field concept name, e.g. 'specimen.specimen_id', 'measurement.measurement_id'); and FACT_RELATIONSHIP (both directions, domain concepts normalised by name). All links are treated as undirected. EPISODE/EPISODE_EVENT co-membership is not used for isolate attributes, because an episode grouping the whole ED visit would attach urine-culture flags to blood isolates. No link is rebuilt from dates or from the person.

## A11. Derived items
Over 65 is derived from age: floor(age) >= 66 (row definition). Age = item 4 if it is stored (OBSERVATION/MEASUREMENT 3022304 Age or 4265453 Age with value_as_number); otherwise, completed years between the PERSON birth date and index_date. Signs are not derived from vital signs. The exception is item 36 (explicit thresholds 36 and 38 C), used only as a fallback (A12).

## A12. Data-adaptive constructs
There are two kinds, and neither can add false positives when the primary representation exists:
(i) detecting whether a table uses visit links at all (A3);
(ii) fallbacks that fire only if the instance holds no record of the primary concept set (s3_29 and s3_32: body temperature > 38 C / < 36 C, used only when no hyperthermia/hypothermia concept is recorded anywhere).

## A13. Other
Temperatures are assumed to be in C. The instance also holds the IMPACT-COHORTE vocabulary, which belongs to another cohort (Spanish questionnaire items); none of its concepts is used. All queries are PostgreSQL, one SELECT each, with tables written as @cdm.<table>.
