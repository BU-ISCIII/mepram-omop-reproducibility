# ASSUMPTIONS: global decisions

Materials used: OMOP CDM v5.4 specification and data model conventions, The Book of OHDSI (ch. 5), expert practices E1-E11, the S1 data dictionary, rows.csv, table_shells.md and the vocabulary of the instance (v5.0 27-AUG-25). The folder holds no ETL rules, no profile and no earlier specification. No rule identifiers or profile entries can therefore be cited, and every decision names the CDM part, convention, practice or input it rests on. All queries are written without knowledge of the ETL. Where the CDM allows several representations, a query covers them only when each branch is justified (E7), and always excludes negations (E5).

## G1 Population, index visit, index date
- Every person in PERSON is a study patient (BRIEF s.3), so cohort.sql returns all persons.
- Index visit: the person's VISIT_OCCURRENCE with visit_concept_id 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit (or a descendant), earliest first. If there is none, the earliest visit of any type is used.
- index_date = visit_start_date of the index visit (item 2). If the person has no visit, index_date is the earliest observation_period_start_date.
- ed_visit_id = the index visit (null in the last case).
- Basis: CDM VISIT_OCCURRENCE; E10. Every file recomputes this logic identically in a CTE named `ix`.

## G2 Concepts (E1, E2, E11)
- Clinical concepts are standard concepts plus all their descendants through @cdm.concept_ancestor.
- Ancestors are chosen so that (a) every concept an ETL could reasonably pick for the eCRF item or value is inside the set, and (b) concepts produced by other eCRF items are outside it.
- When (b) fails, the subtree that belongs to the other item is removed with EXCEPT, and the removal is documented in RATIONALE.
- `*_source_concept_id` is matched against the same set. It is also matched against listed non-standard concepts that have no valid 'Maps to', where the source field is the only possible place (E2; e.g. 4149860 Tenesmus).
- Text matching is used only once: in phenotypes.sql, for LOINC susceptibility tests named '<antibiotic> [Susceptibility]%'. Each antibiotic has dozens of method variants, and the pattern cannot catch another antibiotic.
- Aetiology: the five named species are exact concept matches, because rows.csv names one code for each (E11).
  - Other Enterobacterales = descendants of 4166716 Enterobacterales (SNOMED 417937002), excluding those five.
  - Other bacteria = every other isolate, including isolates without an organism.

## G3 Where a finding is looked for (CDM domain rules, E3, E4)
For a condition or finding, three representations are accepted:
1. CONDITION_OCCURRENCE with the concept. A row is a positive assertion, because the CDM has no negation field there.
2. OBSERVATION with the concept as observation_concept_id and a value that is not negated (Yes/No items).
3. OBSERVATION with the concept as value_as_concept_id, but only when observation_concept_id is an assertion attribute (E3).
   - CUR_ATTR (current finding): 4160001 Clinical finding present, 3027027 Diagnosis, 3025141 Reason for visit, 4206460 Problem, 3049423 Symptoms [RFC], 3013360 History of Present illness.
   - HIST_ATTR (history): 1340204 History of event, 4214956 History of clinical finding in subject, 4188893 History of, 4215685 History of procedure, 3001062 History of Past illness, 4160039 Co-morbid conditions, 3035885 Problem list - Reported, 4206460 Problem.
   - Family-history attributes are never accepted.

Which attributes apply depends on the item:
- Comorbidities and symptoms: CUR_ATTR and HIST_ATTR.
- Items of the ED episode (sepsis, site of infection, signs): CUR_ATTR only.
- Previous infections, previous antibiotics and risk factors: HIST_ATTR (E4).

Tables searched by kind of concept:
- Measurement-domain concepts (scores, vital signs): MEASUREMENT and OBSERVATION.
- Procedures: PROCEDURE_OCCURRENCE and OBSERVATION.
- Devices: DEVICE_EXPOSURE, PROCEDURE_OCCURRENCE (insertion) and OBSERVATION.
- Drugs: DRUG_EXPOSURE and OBSERVATION (HIST_ATTR value pattern).

## G4 Negations (E5)
Absence of a finding can be represented as no row, as a negative answer in the value, as a negation qualifier, or as a negated attribute concept. A row is excluded if any of the following holds:
- value_as_concept_id or qualifier_concept_id is in NEG = {4188540 No, 45878245 No, 4132135 Absent, 4253629 Known absent, 45878588 Not present, 9189 Negative, 45878583 Negative, 9190 Not detected, 45880296 Not detected, 4124462 None, 45878582 None, 4272339 False, 45880729 False, 4032324 No history of, 4139623 No growth, 42530718 No growth, 4142856 Not isolated, 42531041 Not isolated, 4101110 No organisms seen, 36307742 No organisms seen, 4129922 Unknown, 45877986 Unknown, 4294169 Not applicable, 45882470 Not applicable}. "Unknown" and "Not applicable" are excluded because they are not a Yes.
- value_as_number = 0 when the attribute is the finding itself.
- value_as_string, case-insensitive, is one of '0', 'no', 'n', 'false', 'negative', 'negativo', 'absent', 'ausente', 'none', 'not present'.

Negated attribute concepts (e.g. 4012365 No tenesmus) are never part of a concept set.

Positive values (POS), used where a positive answer is required: 9191 Positive, 45884084 Positive, 4188539 Yes, 45877994 Yes, 4126681 Detected, 4181412 Present.

A Yes/No item is Yes only if a record exists and is not negated.

## G5 ED episode versus history (E10, E6)
- **Rule E (record of the ED episode; used for site of infection).** All of:
  - date >= index_date, and
  - either visit_occurrence_id = ed_visit_id, or visit_occurrence_id is null and the table links no row to any visit.
- **Rule H (history record; used for previous infections and previous antibiotics).** The complement of Rule E: date < index_date, or linked to another visit, or unlinked while the table does link rows to visits.

Rule E and Rule H adapt to how the ETL links events to visits:
- If presenting-episode events are linked to the ED visit (E10), unlinked rows are history whatever their date.
- If nothing is linked, or everything is linked to the ED visit, dates decide.

- **Rule B (blood culture identified only through a linked blood SPECIMEN).** visit_occurrence_id = ed_visit_id, or the visit is null and date >= index_date. Rows with a blood-culture-specific test concept are taken whatever their date ("whatever its date", BRIEF s.3). Previous-infection cultures use the generic LOINC 6463-4 (dictionary items 77 and 84).

## G6 Links (E8, E9)
- Rows are linked through measurement_event_id with meas_event_field_concept_id, and through observation_event_id with obs_event_field_concept_id. The field concepts accepted are:
  - 1147138 / 1147729 measurement.measurement_id
  - 1147165 / 1147762 observation.observation_id
  - 1147049 / 1147822 specimen.specimen_id
- FACT_RELATIONSHIP rows between domains 21 Measurement, 27 Observation and 36 Specimen are also links, in both directions and with any relationship concept.
- Links are read one hop at a time and undirected.
- No link is rebuilt from dates, or from other rows of the same person or day (E8, E6).
- The specimen type comes only from a linked SPECIMEN row (E9). A generic culture without a linked blood specimen is not a blood culture.

## G7 Blood-culture isolates and BC+ (BRIEF s.3)
A blood-culture row is a MEASUREMENT row that is not negated and that meets one of two conditions:
- its concept or source concept is a blood-culture test (BCT: LOINC '... identified in Blood by (Aerobe/Anaerobe) culture', LOINC '... growth [Presence] in Blood', SNOMED 4107893 Blood culture and related concepts), or
- it is linked to a SPECIMEN of Blood specimen 4001225 or a descendant (Rule B).

An organism is a descendant of 4259632 Organism.

Isolates, one per eCRF record:
- **T1:** a blood-culture row whose value_as_concept_id is an organism. Isolate id 'M' + measurement_id.
- **T2:** a row carrying an organism, linked to a blood-culture row that has no organism value. The organism may be a measurement value, or an observation concept or value (carrier attributes excluded). Isolate id 'M' or 'O' + row id.
- **T2b:** an organism observation linked directly to a blood specimen and belonging to the ED episode (Rule B). It must not be linked to any blood-culture row, and its specimen must carry no blood-culture row with an organism value.
- **T3:** a culture-test row (BCT or generic culture test) with a POS value and no linked organism row. Its organism is unknown, so it is classed as Other bacteria.

Other rules:
- cohort.bc_positive = the patient has at least one isolate. cohort.sql, isolates.sql and phenotypes.sql share the same CTEs.
- **Attached facts.** Facts linked (G6) to:
  - the isolate row,
  - its parent culture, if that culture carries only this isolate, or
  - its blood specimen, if that specimen carries only this isolate.
- **mdro = 1** when either:
  - an attached fact is a non-negated MDRO assertion (45770553 Multidrug resistant organism, 37017134 Multidrug-resistant bacteria, 36307673 MDRO, 1621092 Multi-resistant, 1988251 MDR gram-negative organism classification, 44806682 Infection resistant to multiple antibiotics; as attribute with a non-negated value, as value, or as qualifier), or
  - the organism concept is itself a descendant of 37017134 or 45770553.
- **Phenotypes.** Either:
  - an attached susceptibility result for the antibiotic of the phenotype with value Resistant (4148441, 45878594), or
  - an attached resistant-organism concept: methicillin-resistant Staphylococcus gives 2; VRE or VRSA gives 3; penicillin-resistant S. pneumoniae or ampicillin-resistant bacteria gives 1.
  - The isolate's own organism is never used to infer a phenotype (E6).

## G8 Scores (E11)
Scores are read from value_as_number in MEASUREMENT or OBSERVATION, never recomputed from components.
- Charlson: 42538860. The age-adjusted 715970 is used only if there is no 42538860 value.
- SOFA: 36684937, 1616852, 1616328; source concepts 37156961, 37394662, 37394663, 604789.
- qSOFA: 506600, 1616732; source concepts 506601, 506602.

One value per patient: the record closest to index_date, then the latest, then the highest.

## G9 Age and over 65
- **Age.** The recorded age (3022304, 3007191, 40766621, 4314456, 4265453; value 0-130; unit year or none) closest to index_date. Otherwise, completed years from the birth date to index_date. The birth date is birth_datetime, or year/month/day with a missing month set to July and a missing day set to 1.
- **Over 65 (item 8).** An explicit record of 4010349 Age more than 65 years decides when it exists: not negated means yes, negated means no. Otherwise, age >= 66 (rows.csv).

## G10 Time windows
- **Undated Yes/No items** (symptoms, signs, comorbidities, risk factors 60-73) carry no date restriction. The window is part of the eCRF item, and the date the ETL gave such rows is unknown.
- **Hospital admission in 12 months (item 60) versus last month (item 61).** Both items can only use exact concepts 8715 Hospital admission, 3019044 History of Hospitalization and 4150408 Previous multiple hospital admissions. Each non-negated record is classified:
  - 12-month: qualifier or value 765460 Within past year or 45876704 Within the past 12 months, or a date 32-366 days before index_date.
  - Last-month: not 12-month, and either qualifier 4274816 Recent or a date 1-31 days before index_date.
  - Otherwise unmarked.

  s3_59 counts a patient with a 12-month or unmarked record. s3_62 counts a patient with a last-month record, or with two or more non-negated records that are not all 12-month. Two positive records can only arise when both items are Yes.
- **Previous antibiotics (s3_60).** History drug records (Rule H) with a start date no later than index_date + 365 days. There is no lower bound.
- **Previous infections (s3_61).** Rule H, with no other date limit.
- **Previous MDRO infection (s3_66).** The infection record is dated strictly before index_date.
- **Colonisations.** s3_69 has no date limit. s3_72 requires a date from index_date - 365 to index_date, limits included. The MDRO item is not used, as rows.csv specifies.

## G11 Site of infection (item 45)
- Each named site is a set of infection concepts read with Rule E and CUR_ATTR.
- "Unknown" = the exact generic concept 432250 Infectious disease, read with Rule E, OR no Rule E record of any of the 11 named sites. Each patient has one site (rows.csv).

## G12 Symptoms and signs
- **Symptoms (item 33)** have no date or visit limit, because item 33 is the only source of symptom concepts. Subtrees that belong to other items are removed.
- **Symptom "Fever"** = 437663 Fever and descendants, minus 4328373 Pyrexia of unknown origin (a previous-infection value) and 4141062 Fever greater than 100.4 F (a sign concept).
- **Sign "Fever" (item 36 = 2)** = hyperthermia concepts (37162916 and descendants, 4178904, 4166729, 4141062), as a finding, or as the value of a body-temperature measurement or observation.
- **Other signs:** the finding concept (G3, with CUR_ATTR), or that concept or a directional value (High, Low, Above or Below reference range) given as the value of the matching vital-sign attribute.
- Signs are never recomputed from numeric vital signs. The rows are items 36-44, not thresholds (E11).

## G13 Output
- Each row file returns distinct person_id values. Patients who are not in the cohort are ignored by the engine.
- Isolate ids are text ('M' or 'O' + row id).
- No query uses record-level data beyond the CDM tables. Every query is one SELECT with CTEs, with no semicolon and no line comments.
