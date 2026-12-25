# Global assumptions (analyst 2), version 2: replaces the version delivered in batch 1

Materials: BRIEF.md, expert_practice.md (E1-E11), inputs/ (S1 data dictionary, rows.csv, table_shells.md) and the instance vocabulary (v5.0 27-AUG-25). The folder holds no ETL rules, no instance profile and no earlier specification. Every decision rests on E1-E11, the OMOP CDM v5.4 specification and conventions, and the vocabulary checks in VOCABULARY_LOG.md. The custom vocabulary IMPACT-COHORTE belongs to another cohort (a population questionnaire). It has no concept for this eCRF and is not used.

## G1 Population
Every PERSON row is a study patient (BRIEF section 3). cohort.sql returns all of them. Row queries are not restricted to the cohort.

## G2 Index date and ED visit (CDM VISIT_OCCURRENCE; E10)
The ED admission (item 2) starts the encounter, so it is a VISIT_OCCURRENCE. The "ED visit" is the first visit with visit_concept_id 9203 (Emergency Room Visit) or 262 (Emergency Room and Inpatient Visit). If there is none, it is the first visit of any type. index_date is that visit's visit_start_date. If the person has no visit, index_date falls back to the earliest observation_period_start_date. That fallback comes last because an observation period can open at an earlier previous-infection or antibiotic date.

## G3 ED episode (E10)
A record belongs to the ED episode when either holds:
- its visit_occurrence_id is the ED visit and its date is no earlier than index_date - 1; or
- it has no visit_occurrence_id and its date is index_date or index_date + 1.

A condition with condition_status_concept_id 32906 "Resolved condition" is history, never part of the episode. This rule is applied only where the same concepts can also come from a history form:
- the site of infection (item 45; s3_79-s3_90), which must be in the ED episode;
- previous infections (s3_61), which must be outside it unless recorded as history.

Symptoms, signs, sepsis and comorbidities have no competing source in the eCRF, so they are not restricted by date (E7).

## G4 Concept sets (E1)
**Standard concepts and descendants.** Sets are standard concepts plus all descendants through CONCEPT_ANCESTOR, unless stated otherwise.

**Nearest-root families.** Some rows answer one single-choice list, or sibling items that exclude each other. Each such family has a list of root concepts. A descendant shared by several roots goes to the root or roots at the smallest min_levels_of_separation (ties go to every tied row). The families are:
- ED findings: symptoms of item 33 plus the signs of items 36, 38, 40, 42, 44 and 59.
- Site of infection (item 45).
- Surgery and procedures (items 63, 64, 65). A holding class takes VP-shunt, CSF-drainage, dialysis and catheterisation procedures, and no row reports it.
- Dialysis (items 66, 67).
- Devices (items 68-73).

**Comorbidities (items 10-27).** They are independent Yes/No items, so each row uses plain descendants. A combined concept such as "CKD due to diabetes" counts in both rows.

**Hospital and ICU.** These sets do not overlap: ICU concepts are excluded from the hospital set.

**Cross-family exclusions.** They keep concepts that belong to another eCRF item out of a row:
- ED findings exclude Infectious disease 432250, Neoplastic disease 438112, Pyrexia of unknown origin 4328373, and the comorbidity roots 201820, 4242843, 433740, 46271022, 316139, 4186898, 255573, 4063381, 381591, 321052, 4182210, 194984, 4329847, 255334, 4027663, 374022.
- Comorbidity rows exclude 432250, except liver disease and AIDS.
- Comorbidity rows exclude 438112, except neoplasia, lymphoma and leukaemia.
- Neoplasia (solid) excludes Malignant lymphoma 432571 and Leukemia 317510.
- Site rows exclude Disease of liver 194984, HIV infection 439727, chronic lung disease 4186898 and 4063381, 438112, and Carrier of infectious organism 4280828.
- The previous-infection set excludes Sepsis 132797, Septic shock 196236, Bacteremia 132736, carriers, HIV/AIDS, liver disease, viral hepatitis, chronic lung disease and neoplasms.

**LOINC answers.** Some LOINC answer concepts (domain Meas Value) are added without descendants. They are used only as values of an accepted question; the questions were found through the 'Answer of' relationship.

## G5 Tables
The concept domain decides the table. Each set is searched in every table its domains allow:
- findings: CONDITION_OCCURRENCE, OBSERVATION, and MEASUREMENT where the concept is in the Measurement domain;
- procedures: PROCEDURE_OCCURRENCE;
- devices: DEVICE_EXPOSURE;
- drugs: DRUG_EXPOSURE.

No clinical concept is matched by name, with one exception: the antibiotic of a LOINC susceptibility test is read from the LOINC component name. No hierarchy links those tests to drugs, so this is the last-resort text match that E1 allows.

## G6 OBSERVATION semantics (E3, E4)
**Two shapes are accepted:**
- (a) Event shape: observation_concept_id is the finding.
- (b) Attribute shape: an asserting attribute in observation_concept_id, with the finding in value_as_concept_id.

**Current-episode attributes (ac):**
- 3027027 Diagnosis (LOINC); 4234469 Diagnosis (SNOMED)
- 46234706 Clinical finding; 46234708 Condition; 46234710 Symptom; 46234711 Problem
- 4206460 Problem; 37158808 Chief complaint; 4303401 Finding reported by subject or history provider

**History attributes (ah):**
- 1340204 History of event and its "within"/"longer than" children. It is the standard target of History of clinical finding, History of procedure and History of surgery.
- 3001062 History of Past illness; 40770405 History of Procedure.
- 3021806 History of Medication use (drugs only).
- 3019044 History of Hospitalization (admissions only).

**Comorbidity questions.** Comorbidity rows also accept 46235351 Comorbid condition (LOINC 75618-9), 36032409 Immune status, 21495004 Paralysis [Type] and 3001410 Primary diagnosis. These are the questions of the LOINC answers used.

**Which rows accept which shapes:**
- Family-history attributes are never accepted.
- Current-episode rows (symptoms, signs, sepsis, site) accept shape (a), and shape (b) with ac.
- History rows (comorbidities, devices, dialysis, colonisation) accept shape (a), and shape (b) with ac or ah.
- Windowed risk factors accept only the attributes that state a compatible window (G8).

## G7 Negations (E5)
**Tables without a negation field.** CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and DRUG_EXPOSURE have none in v5.4, so their records are taken as assertions.

**When an OBSERVATION or MEASUREMENT record is excluded.** Any one of these is enough:
- value_as_concept_id is in NEG;
- qualifier_concept_id is in NEG;
- value_as_number = 0;
- value_as_string is one of 0, no, n, false, negative, negativo, absent, ausente, unknown, desconocido, not present.

In attribute-shape rows the value is the finding itself, so only the qualifier, number and string checks apply.

**NEG:**
- 4188540 No, 45878245 No
- 9189 Negative, 45878583 Negative
- 9190 Not detected, 45880296 Not detected
- 4132135 Absent, 45884086 Absent
- 4124462 None; 4272339 False; 4139623 No growth; 36309869 Never true; 4253629 Known absent; 45878588 Not present
- 40480940 Denied; 4157699 Absence findings
- 4129922 Unknown, 45877986 Unknown; 45876636 Don't know
- 4301433 Not done, 45878559 Not done
- 4069590 Normal, 45884153 Normal; 4084764 Within reference range
- 4217851 Suspected, 45884696 Suspected

Pre-coordinated negations ("No history of X", "No tenesmus") are not descendants of the finding, so they never enter a set.

## G8 Time windows (E11)
- **Comorbidities, devices, dialysis, symptoms, signs, sepsis:** any date.
- **Items 60 and 61 (hospital admission, 12 months and 1 month).** They share one concept set:
  - s3_59 accepts the attribute 1340218 "within 1 year", or an unwindowed history attribute (1340204, 3001062, 40770405, 3019044), with the admission as value; or an admission record dated [index-365, index].
  - s3_62 accepts only windows of 1 month or less (1340216, 1340217, 1340221, 1340223); or a record dated [index-31, index-1]. A record on the index date cannot be told from item 60.
- **Items 62, 63, 64 (ICU, non-prosthetic and prosthetic surgery, 12 months).** Their sets are unique to each item. They accept any "within" window up to 1 year (1340216, 1340217, 1340218, 1340220, 1340221, 1340222, 1340223, 1340226) or an unwindowed history attribute, plus records dated [index-365, index].
- **Item 65 (ambulatory procedures, 1 month).** Its set is unique. It accepts windows of 1 month or less or an unwindowed history attribute; but an unwindowed attribute whose value is the generic "Procedure" 4322976 is not accepted. It also counts records dated [index-31, index].
- **Repeatable forms (items 74-91).** Exactly the windows in rows.csv:
  - s3_60: start date <= index + 365;
  - s3_61 and s3_69: none;
  - s3_66: date < index;
  - s3_72: [index-365, index].

## G9 Source concepts (E2)
Standard fields come first. Source fields are read only where the natural concept is non-standard and has no valid 'Maps to':
- 4149860 Tenesmus (deprecated; s3_24);
- ATC codes of items 89 and 92 (classification concepts, no 'Maps to'; drug_source_concept_id; s3_60).

## G10 Links (E8, E9)
**Link sources:**
- measurement_event_id with meas_event_field_concept_id;
- observation_event_id with obs_event_field_concept_id (the field concepts are resolved by name: vocabulary CDM, class Field);
- FACT_RELATIONSHIP (domains 21 Measurement, 27 Observation, 36 Specimen, 19 Condition), read in both directions;
- EPISODE_EVENT: members of the same episode are linked, but only for episodes holding at most one culture-test measurement and at most one SPECIMEN row. Otherwise the link is unknown (E6).

**Specimens.** Two records linked to the same SPECIMEN row count as linked.

**No date-based links.** Links are never rebuilt from dates. The only date-based rule is a de-duplication guard: a blood-culture row that says only "positive" adds no isolate when the same person has an organism-bearing blood-culture row on the same date or linked to it.

## G11 Microbiology
**Blood-culture record.** A MEASUREMENT row qualifies in either of two ways:
- (A) Its test names blood. The tests are:
  - 3023368 Bacteria identified in Blood by Culture (600-7);
  - 3005745 aerobe culture (17928-3) and 3006673 anaerobe culture (17934-1);
  - 1091433 MALDI-TOF in positive blood culture (104553-3);
  - 4107893 Blood culture and 4016944 Blood culture for bacteria, including anaerobic screen;
  - the descendants of all of these.
- (B) Its test is generic and the row is linked to a SPECIMEN of type 4001225 Blood specimen or a descendant (E9). The generic tests are:
  - 3002619 (6463-4), 3024461 (11475-1), 3013867 (634-6), 3033740 (41852-5), 3042936 (43409-2), 3000494 (580-1);
  - 4189544 Microbial culture and 4016945 Bacterial culture.

  For (B) the row must also be dated from index - 1 onwards, or be attached to the ED visit. Item 77 uses test 6463-4 for previous-infection cultures, and this guard keeps them out.

**Positive (item 95 = Yes).** value_as_concept_id is an Organism 4259632 (410607006) or a descendant, or a positive answer (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994), or value_as_string is a positive word.

**Isolates.**
- Every organism-bearing row is one isolate.
- A positive row with no organism is one isolate unless the G10 guard applies. Its organism comes from a linked record; otherwise it is 0.
- Isolate_id is measurement_id.

**Aetiology.** The named species match the exact concepts given in rows.csv (E11): 4011683, 4209452, 4149419, 4198675, 4321152. Other Enterobacterales means a descendant of 4166716 (417937002).

**MDRO.** A non-negated multidrug-resistance record linked to the isolate, or an organism that is itself multidrug-resistant.

**Phenotypes.** Linked susceptibility results equal to Resistant, or linked resistant-organism concepts.

## G12 Age
Recorded age (item 4) is used first, when stored as 3022304 Age, 4314456 Current chronological age, 3007191 Age - Reported or 3023631 Age calculated. The value closest to the index date wins. Otherwise age is computed in completed years at index_date from birth_datetime, then from year/month/day of birth, then from year of birth. s3_06 is age >= 66 (E11).

## G13 Scores
Charlson (item 28), SOFA (item 48) and qSOFA (item 58) are value_as_number of score concepts in MEASUREMENT, or in OBSERVATION as an alternative. Each person gets one value, chosen by concept priority, then the latest date, then the highest id.

## G14 Derived sign items
Items 36, 38, 40, 42 and 44 are flags derived from the measured values in items 35, 37, 39, 41 and 43. The rows follow the flag item (E11):
- the finding concept itself;
- or a vital-sign measurement whose value_as_concept_id is High/Low, or is the finding concept.

The raw numbers are not used.

## G15 Antibiotics
Two eCRF sources map to ATC J: items 88-91 (previous antibiotics: date, route, end date) and item 92 (empirical antibiotic in the ED: no date, no route). A DRUG_EXPOSURE row is read as item 92, and is not counted in s3_60, when all of these hold:
- it has no route;
- its start date is on or after the index date;
- its start date is no later than index + 1, or the row is attached to the ED visit.

## G16 Compile risk
cohort.sql, isolates.sql, phenotypes.sql and s3_66 read EPISODE_EVENT, which is part of the v5.4 DDL. If the instance lacks the table, the fix is to drop the ep/epa CTEs and the episode link branch.
