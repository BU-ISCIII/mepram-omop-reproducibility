# ASSUMPTIONS (global decisions), revision 2

Material available to this analyst: BRIEF.md, expert_practice.md (E1 to E11), inputs/ (data dictionary S1, rows.csv,
table_shells.md) and the vocabulary of the instance (v5.0 27-AUG-25). The folder holds no ETL rules, no profile and no
spec_start, so no decision cites them. Every decision rests on the expert practices (E1 to E11), the OMOP CDM v5.4
documentation and conventions ("CDM") and the vocabulary searches listed in VOCABULARY_LOG.md.

Revision 2 replaces revision 1. Changes: G2 now anchors the index episode on the record date as well as the visit
(previous events recorded during the ED visit stay "previous"); G4 lists the tables per kind of row and adds 3021806
History of Medication use for previous antibiotics; G6 describes the EPISODE_EVENT link used in s3_66 and forbids paths
through a visit. Files delivered before revision 2 are not affected by these changes.

## G1. Cohort and index date
- Every person in PERSON is a study patient (BRIEF section 3), so cohort.sql returns every person.
- Index date = earliest visit_start_date of a visit with visit_concept_id 9203 Emergency Room Visit or 262 Emergency
  Room and Inpatient Visit. Fallbacks, in order: earliest visit of any type; earliest observation_period_start_date.
- Basis: BRIEF section 3 (index date = admission to the ED, item 2); CDM VISIT_OCCURRENCE; E10.
- Risk: if the ED visit is typed with another concept, the fallback may pick a different date.

## G2. Index episode versus earlier records (revised)
Used only where a row separates the ED episode from the past: sites of infection (s3_79 to s3_90), previous infections
(s3_61), MDRO infection (s3_66, which in addition requires a date before the index date) and previous antibiotics
(s3_60).
- General rule: a record belongs to the index episode when (a) it has a visit (visit_occurrence_id resolves in
  VISIT_OCCURRENCE) that starts on or after the index date and its own date is on or after the index date, or (b) it has
  no visit and its own date equals the index date. Every other record is "earlier".
- Drug records (s3_60): the empirical ED antibiotic (item 92) has no date of its own, so its record can only carry the
  index date. A drug record is the ED treatment when it is dated on the index date and has no visit or a visit starting
  on or after the index date; every other anti-infective record is a previous treatment.
- Blood cultures (cohort.sql, isolates.sql, phenotypes.sql): an ED blood culture is a culture whose visit starts on or
  after the index date, or which has no visit and is dated on or after the index date. The culture's own date is not
  used when it has a visit, because BC+ counts "whatever its date" (BRIEF section 3).
- Basis: E10 (visit_occurrence_id is the visit in which the event was recorded; use it to tell the presenting episode
  from history), E6 (a missing visit stays missing), CDM CONDITION_OCCURRENCE (history is not a condition of the visit).
  Reason for the revision: a record dated before the index date describes a past event even when the ETL attached it
  to the ED visit in which it was recorded.
- Risk: a previous event dated on the index date is taken as part of the episode.

## G3. Concept selection
- Standard concepts and their descendants through @cdm.concept_ancestor (E1). An exact concept without descendants is
  used only where the descendants belong to another row or are too broad; each case is stated in RATIONALE.
- Overlaps between sibling rows are removed with EXCEPT on descendant sets. No text matching on names or source values.

## G4. Tables and fields per kind of item (CDM table conventions, E3, E4)
- Findings (symptoms, signs, comorbidities, sites of infection): CONDITION_OCCURRENCE.condition_concept_id, and
  OBSERVATION.observation_concept_id with a non-negated row (G5), because several findings have Observation domain
  and an ETL may store a Yes/No item as the finding with an answer.
- Symptoms, in addition: OBSERVATION whose attribute is a symptom question (46234710 Symptom, 46234707 Complaint
  (LOINC), 37158809 Complaint, 37158808 Chief complaint, 3019237 Chief complaint - Reported) and whose
  value_as_concept_id is the symptom (E3).
- Comorbidities and risk factors, in addition: history rows, observation_concept_id in (1340204 History of event,
  40770405 History of Procedure) with the item as value_as_concept_id (E4). The vocabulary maps SNOMED "History of X"
  and "X in situ" concepts to 1340204 with 'Maps to value' X or the insertion procedure.
- Procedure and device risk factors: PROCEDURE_OCCURRENCE.procedure_concept_id and DEVICE_EXPOSURE.device_concept_id,
  plus the observation and history forms.
- Hospital and ICU admission (s3_59, s3_62, s3_71): OBSERVATION only (8715 and 4138933 have Observation domain).
- Scores (Charlson, SOFA, qSOFA): value_as_number in MEASUREMENT and OBSERVATION.
- Antibiotics: DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id among the descendants of 21602795
  ANTIINFECTIVES FOR SYSTEMIC USE (items 89 and 92 are coded directly in ATC J), plus OBSERVATION with attribute
  1340204, 40770405 or 3021806 History of Medication use and the drug as value.
- Cultures, isolates, resistance: MEASUREMENT, SPECIMEN and their links (G6 to G10).
- Not used: VISIT_OCCURRENCE as evidence of previous admissions (items 60 to 62 carry no date and a visit needs a
  start date; E7); text matching on *_source_value (E1, E7).

## G5. Negations and non-answers (E5)
- An OBSERVATION row counts only if value_as_concept_id and qualifier_concept_id are not in the list below and
  value_as_number is not 0: 4188540 No, 45878245 No (LOINC), 4132135 Absent, 45884086 Absent (LOINC), 9189 Negative,
  45878583 Negative (LOINC), 9190 Not detected, 45880296 Not detected (LOINC), 4124462 None, 45878582 None (LOINC),
  4272339 False, 4032324 No history of, 4030249 No past history of, 4253629 Known absent, 4139623 No growth,
  4129922 Unknown, 45877986 Unknown (LOINC), 4301433 Not done.
- Negated-history attributes (40481925 No history of clinical finding in subject, 4189457 Clinical finding absent) and
  "No history of X" situation concepts are never part of a concept set, so their rows are never counted.
- CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and DRUG_EXPOSURE rows are positive assertions (CDM:
  condition_occurrence excludes rule-out diagnoses).
- Culture results with a negative value are not isolates (G8).

## G6. Links between rows (E8)
- Event fields: MEASUREMENT.measurement_event_id with meas_event_field_concept_id and OBSERVATION.observation_event_id
  with obs_event_field_concept_id. The target table is the part of the field concept name before the dot (for example
  'specimen.specimen_id', 'measurement.measurement_id').
- FACT_RELATIONSHIP: domain concepts 21 Measurement, 27 Observation, 36 Specimen, 19 Condition, 10 Procedure, 13 Drug,
  17 Device, 8 Visit, 32527 Episode; used in both directions whatever relationship_concept_id.
- EPISODE_EVENT: two events of the same episode are linked; used only in s3_66.
- Links are never rebuilt from dates or from "same person, same day" (E6, E8). Multi-hop paths (s3_66, s3_69, s3_72)
  never pass through a VISIT_OCCURRENCE row, which groups unrelated events.

## G7. Blood cultures (E9)
- Blood-specific culture concepts (+ descendants): 4107893 Blood culture, 3023368 Bacteria identified in Blood by
  Culture, 3005745 Bacteria identified in Blood by Aerobe culture, 3006673 Bacteria identified in Blood by Anaerobe
  culture.
- Generic culture concepts (+ descendants), counted only when linked (G6) to a SPECIMEN row whose specimen_concept_id
  descends from 4001225 Blood specimen: 3002619 Bacteria identified in Specimen by Culture, 3024461 Microorganism
  identified in Specimen by Culture, 3013867 Bacteria identified in Specimen by Aerobe culture, 3042936 Bacteria
  identified in Isolate by Culture, 4189544 Microbial culture, 4016945 Bacterial culture.
- A generic culture without a linked blood specimen is not a blood culture (E6, E9).

## G8. Isolates and BC+
An ED blood culture record (G7, G2) gives isolates when:
- (A) its value_as_concept_id is an organism (descendant of 4259632 Organism): one isolate with that organism;
- (B) its value is positive (9191 Positive, 45884084 Positive, 4126681 Detected, 45877985 Detected, 4188539 Yes,
  45877994 Yes, 4181412 Present, 45879438 Present, 45877737 Yes, positive) and organism records are linked to it (G6):
  one isolate per linked organism;
- (C) its value is positive and no organism is linked: one isolate without a named organism (aetiology Other bacteria).
BC+ (cohort.sql) = at least one isolate. Polymicrobial cultures give one isolate per organism (BRIEF section 3).

## G9. Aetiology
Descendants of 4011683 Escherichia coli, 4209452 Klebsiella pneumoniae, 4149419 Staphylococcus aureus, 4198675
Pseudomonas aeruginosa, 4321152 Streptococcus pneumoniae; Other Enterobacterales = descendants of 4166716
Enterobacterales other than E. coli and K. pneumoniae; every other isolate = Other bacteria (rows.csv s4_08).

## G10. MDRO and resistance phenotypes
- MDRO values: descendants of 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism,
  37018321 Extensively drug resistant bacteria, plus 36307673 Multidrug-resistant organism (MDRO) and 1621092
  Multi-resistant (LOINC answers). MDRO attributes: the MDRO values plus descendants of the LOINC MDRO tests 1988251,
  21491103, 3032808, 3034634, 3035240.
- An isolate is MDRO when its own value is an MDRO value or a linked record asserts MDRO.
- Phenotypes: susceptibility measurements linked to the isolate under the LOINC hierarchy concepts "<antibiotic> |
  Isolate | Antibiotic susceptibilities": 1 = 37042456 Ampicillin, 37074113 Penicillin, 37052798 Penicillin G;
  2 = 37025855 Oxacillin, 37060998 Methicillin; 3 = 37042923 Vancomycin; 4 = 37038447 Amoxicillin+Clavulanate;
  5 = 37055082 Piperacillin+Tazobactam; 6 = 37050543 Ceftriaxone, 37030670 Cefotaxime; 7 = 37022081 Cefepime;
  8 = 37061061 Ceftazidime; 9 = 37048138 Ciprofloxacin; 10 = 37070099 Meropenem; 11 = 37071989
  Ceftolozane+Tazobactam; 12 = 37075895 Ceftazidime+Avibactam. A phenotype is present when the result is not
  Susceptible (4038110, 36210475), Intermediate (4043352) or a negation (G5).

## G11. Time windows
The windows in the labels ("< last 12 months", "< last month", "< last 3 months") are not re-checked: the Yes/No items
carry no date and rows.csv does not ask for it (E11). Date conditions are applied only where rows.csv defines them:
s3_60 (record date no later than index + 365 days), s3_66 (infection date before the index date), s3_72 (index - 365
days to index, both included). s3_62 uses dates only to tell item 61 from item 60 (see its rationale).

## G12. Source concepts (E2)
Checked for every item. Only Tenesmus lacks a standard concept: 4149860 Tenesmus is non-standard with no valid 'Maps
to' to a single concept, so s3_24 also reads condition_source_concept_id or observation_source_concept_id = 4149860 when
the standard concept_id is 0.

## G13. One value per patient
Charlson, SOFA and qSOFA keep the record closest to the index date, then the highest value. Charlson first prefers
42538860 Charlson Comorbidity Index over 715970 Age-adjusted Charlson comorbidity Index. SOFA ranks 36684937 and
1616852 before 1616328 at equal distance.

## G14. Age
A recorded age (3022304 Age, 3007191 Age - Reported, 3023631 Age calculated, 4314456 Current chronological age,
40766621 Current age or age at death; value 0 to 130) closest to the index date; otherwise completed years between the
date of birth (missing month = 7, missing day = 1) and the index date. Over 65 = 66 or more completed years (rows.csv).

## G15. File conventions
One SELECT per file (CTEs allowed), PostgreSQL, tables as @cdm.<table>, no trailing semicolon, comments only at the top.
Every file is self-contained: the shared blocks (idx, neg, dom, lnk, lnk2, the culture logic) are copied verbatim.
