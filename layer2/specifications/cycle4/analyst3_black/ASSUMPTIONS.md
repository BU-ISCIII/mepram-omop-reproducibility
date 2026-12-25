# Global assumptions and decisions

Materials used: BRIEF.md, expert_practice.md (E1-E11), inputs/ (data dictionary, rows.csv, table shells), the vocabulary of the instance (v5.0 27-AUG-25), and the OMOP CDM v5.4 specification (cdm54.html). My folder holds no ETL rules, no profile and no earlier specification, so every representation is decided from the CDM, the conventions, the practices and the vocabulary. CDM statements relied on: CONDITION_OCCURRENCE user guide ("Rule out diagnoses should not be recorded in this table"; "Family history and past diagnoses ('history of') are not recorded in this table"); OBSERVATION ("Observations with no value ... should have a value of 'Yes' (concept_id=4188539)"; value_as_concept_id, qualifier_concept_id, observation_event_id with obs_event_field_concept_id); MEASUREMENT (measurement_event_id with meas_event_field_concept_id); FACT_RELATIONSHIP ("each relationship is represented twice symmetrically").

## A1. Study population and index date
- Every person in PERSON is a study patient (BRIEF section 3); cohort.sql returns all of them.
- Index date = start date of the ED visit: earliest VISIT_OCCURRENCE with visit_concept_id descendant of 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit. Fallbacks, used only for persons without such a visit: earliest visit of any type, then earliest observation_period_start_date. The same index-date CTE is copied into every query that needs it.

## A2. Clinical groups
- sepsis = 1 if a record of 132797 Sepsis or its descendants exists, minus the descendants of 196236 Septic shock. Septic shock is a separate item (BRIEF section 3). The record can be a CONDITION_OCCURRENCE row or an OBSERVATION row whose attribute is that concept and that is not negated (A5). No date limit is applied, because no other eCRF item produces a sepsis concept.
- bc_positive = 1 if the person has at least one blood culture isolate as defined in isolates.sql (A8). cohort.sql repeats the same isolate logic, so the groups and S4/S5 stay consistent.

## A3. Concept selection (E1, E2, E11)
- Standard concepts with all their descendants through CONCEPT_ANCESTOR, starting from named ancestors. The ancestors and the reasons are listed per row in RATIONALE.
- When the hierarchy of one item contains the concept that another eCRF item most likely uses, I remove that subtree, so one item does not pick up another's records. Examples:
  - Abdominal pain excludes 4167250 Renal pain, because Renal pain and Renal angle pain sit below Abdominal pain and belong to "Pain in the renal fossa".
  - Symptom Fever excludes 4328373 Pyrexia of unknown origin (previous-infection value 14) and 4260205 Hyperpyrexia (target of a legacy "Hyperthermia" code).
  - Skin lesion excludes the infection subtrees (432250, 201093, 435613), which the infection-site items use.
- Aetiology follows the row definitions literally (E11): exact concept for the five named species; descendants of 4166716 Enterobacterales for Other Enterobacterales.
- No text matching of concept names is used anywhere.
- Source concept fields (E2) are not needed for rows whose natural concept is standard. They are used only where the coded source vocabulary may stay non-standard (ATC for antibiotics, see RATIONALE).

## A4. Where each kind of data is looked for
- Findings, symptoms, signs, diagnoses: CONDITION_OCCURRENCE, plus OBSERVATION with the concept as observation_concept_id. eCRF Yes/No items may be stored as OBSERVATION with a Yes/No value (CDM OBSERVATION convention), and some concepts are in the Observation domain (e.g. 436222 Altered mental status, 4012368 Increased frequency of urination).
- Past history, i.e. comorbidities and MDRO risk factors (E4): the above, plus OBSERVATION with attribute 1340204 History of event or one of its descendants (the OMOP Extension temporal variants, e.g. 1340218 "within 1 year", 1340216 "within 1 month", 1340222 "within 3 months"), with the condition, procedure or drug as value_as_concept_id. In this release the SNOMED "History of ..." concepts (e.g. 4214956, 4215685) are non-standard and map to 1340204 with the finding as value.
- Window-specific items (e.g. "< last month") accept only temporal attributes whose window fits the item: descendants of 1340218 for 12 months, of 1340222 for 3 months, of 1340216 for 1 month. Details are in RATIONALE.
- Procedures and devices: PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE, plus OBSERVATION as above. Drugs: DRUG_EXPOSURE.
- Scores and numbers (age, Charlson, SOFA, qSOFA): MEASUREMENT and OBSERVATION, value_as_number, with a numeric value_as_string accepted as a fallback.
- Culture results: MEASUREMENT with the organism as value_as_concept_id, which is the usual OHDSI microbiology representation. Alternatives are in A8.

## A5. Negations (E3, E5)
- NEG value set, excluded from value_as_concept_id and qualifier_concept_id of OBSERVATION and MEASUREMENT:
  - No 4188540, 45878245
  - Absent 4132135, 45884086
  - Negative 9189, 45878583
  - Not detected 9190, 45880296
  - Known absent 4253629
  - None 4124462, 45878582
  - Not present 45878588
  - False 4272339, 45880729
  - Never 763692, 45876662
  - Not performed 4118638, 45884119
  - Not done 4301433, 45878559
  - Unknown 4129922, 45877986
  - No growth 4139623
  - Normal 4069590, 45884153
- The guard also excludes value_as_number = 0 (raw REDCap 0 = No) and a value_as_string of 0/no/n/false/absent/negative/none/unknown/not detected.
- Rows of CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and DRUG_EXPOSURE count as positive assertions: the CDM keeps rule-out and negated diagnoses out of CONDITION_OCCURRENCE.
- A concept found as the value of a row counts only when the attribute asserts it (E3): a History-of attribute, a culture test with organism value, or a body temperature measurement with a "high"/"low" value.
- Susceptibility results with value Susceptible (4038110, 36210475) or Intermediate (4043352, 45881795) are not resistance.

## A6. Time windows and separation of the eCRF forms
- No date restriction unless the row definition sets one (E11): s3_60 (antibiotic date ≤ index + 365 days), s3_66 (previous infection date < index), s3_72 (colonisation date between index − 365 and index, both included).
- The blood-culture form and the previous-infection and colonisation forms use the same kinds of records (culture, organism, MDRO, phenotype). In OMOP the record date is the only form marker that does not depend on how the ETL fills visit_occurrence_id. So:
  - an ED-episode culture or isolate record must have date ≥ index date;
  - previous-infection and colonisation records are recognised by their context (a History-of attribute, an infection-syndrome or carrier record) and, where they share concepts with ED items, by date < index date.
- This is not used to link records (E8). It only decides which form a record belongs to.

## A7. Links between records (E8, E9, E10)
- Links are taken only from measurement_event_id with meas_event_field_concept_id, observation_event_id with obs_event_field_concept_id, and FACT_RELATIONSHIP in both directions. Field concepts are resolved by name from the CDM vocabulary ('<table>.<table>_id'). Fact domains map as 21 Measurement, 27 Observation, 36 Specimen, 19 Condition, 10 Procedure, 17 Device, 13 Drug, 8 Visit.
- An attribute of an isolate (MDRO, phenotype) must be linked to it directly, or through one intermediate record that is neither a specimen, nor a visit, nor another isolate. That stops attributes of one organism leaking to another organism of the same polymicrobial culture.
- Links are never rebuilt from dates or from sharing a person or a day.
- EPISODE and EPISODE_EVENT are not used for isolate attributes, because one episode can group all the organisms of a patient.
- The specimen type is read only from a linked SPECIMEN row (descendants of 4001225 Blood specimen) or from a test concept that names blood (E9).

## A8. Isolates (isolates.sql, phenotypes.sql, bc_positive)
Candidate records (anchors) of a positive culture:
- A: a MEASUREMENT whose value_as_concept_id is an organism, i.e. a descendant of 4259632 Organism other than the generic MDR concepts 37017134, 45770553 and 4249826. MDRO test concepts are excluded.
- B: an OBSERVATION whose observation_concept_id is an organism (SNOMED organisms are Observation-domain concepts), not negated.
- C: a culture test measurement with a positive value (Positive, Detected, Yes, Present ...) and no organism.

An anchor is a blood culture isolate if both conditions hold:
- it is blood: its test concept names blood (descendants of 4107893 Blood culture; LOINC 600-7, 17928-3, 17934-1, 601-5 and the numbered and fungal blood variants), or it is linked to a blood SPECIMEN directly, or through one non-specimen record, or it is linked to a blood test measurement;
- its date is ≥ the index date (A6).

To avoid counting the same isolate twice across representations:
- A anchors are used;
- B anchors only for persons without A anchors;
- C anchors only for persons without A or B anchors (positive blood culture with no organism recorded: organism_concept_id 0, aetiology "Other bacteria").

isolate_id is '<table>:<record id>'. Attributes:
- mdro = 1 if a linked record (A7) asserts MDRO, or if the organism itself is a descendant of an MDR organism concept. MDRO is asserted by:
  - an attribute among the descendants of 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism, LOINC 78702-8 and 99780-9, LOINC 88096-3, or condition 37016308 Infection caused by multi drug resistant bacteria, with a non-negative value;
  - or a value of 36307673 MDRO or 1621092 Multi-resistant.
- Phenotypes are linked susceptibility tests, i.e. descendants of the LOINC "<drug> | Isolate | Antibiotic susceptibilities" and "<drug> | Positive blood culture | Antibiotic susceptibilities" hierarchy concepts, whose value is not negative, Susceptible or Intermediate. Drug to code:
  - 1: ampicillin or penicillin (G)
  - 2: methicillin or oxacillin
  - 3: vancomycin
  - 4: amoxicillin+clavulanate
  - 5: piperacillin+tazobactam
  - 6: ceftriaxone or cefotaxime
  - 7: cefepime
  - 8: ceftazidime
  - 9: ciprofloxacin
  - 10: meropenem
  - 11: ceftolozane+tazobactam
  - 12: ceftazidime+avibactam

## A9. One value per patient
- Age: a recorded age is used first (OBSERVATION or MEASUREMENT 3022304 Age, 3007191 Age - Reported, 4314456 Current chronological age; the record closest to the index date). Otherwise age is computed in completed years at the index date from birth_datetime, or from year/month/day of birth. A missing month is taken as 1 July and a missing day as the 15th.
- "Over 65" (s3_06) is age ≥ 66 with this same age, as the definition says (E11).
- Charlson:
  - concept 42538860 Charlson Comorbidity Index first, then 715970 Age-adjusted Charlson;
  - MEASUREMENT before OBSERVATION; latest record;
  - no imputation for patients without a record (E6).
- SOFA:
  - concept 1616852 SOFA Total Score first, then 36684937 and 1616328;
  - the record closest to the index date.
- qSOFA (s3_54-s3_57): 506600 or 1616732, one value per patient (the record closest to the index date), compared with 0, 1, 2 or 3.

## A10. Output conventions
Every file is one PostgreSQL SELECT on @cdm tables. Row files return distinct person_id. Persons outside the cohort would be ignored by the engine anyway.

## A11. Main global risks
- Without ETL rules, the choice of concepts for local value sets (infection sites, risk factors, phenotypes) may differ from the ETL's mapping. I tried to cover the most plausible standard concepts with their descendants.
- If the ETL does not populate the CDM links, MDRO and phenotypes cannot be attached to isolates, and blood origin rests on the test concept alone.
- Culture records with an erroneous date before the ED admission are not counted as ED blood cultures.
