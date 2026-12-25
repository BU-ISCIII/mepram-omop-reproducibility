# Global assumptions (analyst 2: no ETL rules, no profile, no earlier specification)

What I had: the OMOP CDM v5.4 specification and the OHDSI conventions, practices E1 to E11, the vocabulary release v5.0 27-AUG-25 (searched with grep), the S1 data dictionary, rows.csv and table_shells.md. I do not know the ETL. So every query covers the representations of the item that the CDM, the conventions and this vocabulary release make plausible. Each branch has a stated reason (E7) and excludes negations (E5). No query rebuilds a link between records from dates (E8). One de-duplication guard is the exception, explained in A8.

## A1. Cohort, index date, ED visit, ED episode
- **Cohort:** every row of PERSON. Brief §3 says every person in the instance is a study patient.
- **Index date:** the start date of the ED visit, i.e. VISIT_OCCURRENCE `visit_start_date` (CDM table VISIT_OCCURRENCE; dictionary item 2). The visit chosen is the earliest visit whose `visit_concept_id` is a descendant of 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit. If there is none, it is the earliest visit of any type. If there is no visit at all, the index date falls back to the earliest `observation_period_start_date`. Each fallback applies only to persons the previous rule cannot serve, so it cannot change their index date. The selected `visit_occurrence_id` is called "the ED visit".
- **ED-episode record:** linked to the ED visit, or dated on or after the index date. I use this only where an item of the ED episode shares concepts with one of the "previous" forms: blood cultures versus previous infection or colonisation cultures, and site of infection versus previous infectious syndromes. E10 says `visit_occurrence_id` separates the presenting episode from history. The date arm covers an ETL that leaves visits empty. A blood culture linked to the ED visit counts whatever its date, as the BC+ definition requires.
- **Previous-form record:** dated strictly before the index date and not linked to the ED visit.

## A2. Clinical groups
- **sepsis = 1:** any record of 132797 Sepsis or its descendants, minus the descendants of 196236 Septic shock (item 47 must not define the groups; brief §3). The record can be in CONDITION_OCCURRENCE, or in OBSERVATION as a non-negated attribute or as the value of a non-history, non-negation attribute (A3). History-of rows are not the ED diagnosis (E3, E4). There is no date restriction, because no other eCRF item produces sepsis concepts.
- **bc_positive = 1:** at least one blood-culture isolate as defined in A8. In cohort.sql this is computed at person level with the same blood-context, result and ED-episode rules as isolates.sql.

## A3. How a "Yes" is looked for
The table follows the domain of the standard concept (CDM conventions, "Domains"). Because the ETL is unknown, these patterns are accepted:
1. **Condition-domain findings:** CONDITION_OCCURRENCE with `condition_concept_id` in the concept set. The CDM has no negation field in this table, so presence of the row means presence of the finding (E5).
2. **Finding as the attribute:** OBSERVATION (or MEASUREMENT for Measurement-domain concepts) with the concept as `*_concept_id` and a value that is not negative (A4).
3. **History pattern (E4):** OBSERVATION with `observation_concept_id` in the descendants of 1340204 History of event and the finding as `value_as_concept_id`. In this vocabulary release the SNOMED "history of X" and "X in situ" concepts are non-standard and map to 1340204 plus a "Maps to value" (VOCABULARY_LOG). I accept this pattern for comorbidities, risk factors and previous forms, and not for current symptoms or signs.
4. **Question-answer pattern (E3):** OBSERVATION whose value is the finding. I accept it only when the attribute is neither a history attribute nor a negation attribute. Negation attributes are the descendants of 40481925 No history of clinical finding, 4030249 No past history of and 4032324 No history of. A value is asserted only when its attribute says so.
5. **Procedures and devices:** PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE, used for the risk-factor items where the natural concept is a procedure or a device.

## A4. Negations (E5)
A row is not counted when any of these holds:
- its `value_as_concept_id` or `qualifier_concept_id` is in NEG: No (4188540, 45878245), Absent (4132135, 45884086), Negative (9189, 45878583), Not detected (9190, 45880296), Known absent 4253629, Not present 45878588, False (4272339, 45880729), None (4124462, 45878582), Nil 4125556, Denied 40480940, No history of 4032324, No past history of 4030249, No growth 4139623, Unknown (4129922, 45877986), Not done (4301433, 45878559), Not applicable (4294169, 45882470);
- the finding is the attribute and `value_as_number` = 0 (a 0/1 answer stored as a number);
- its attribute is a negation attribute (A3.4).
Unknown, not done and not applicable are not a "Yes" either, so they are excluded as well.

## A5. Standard versus source concepts (E2)
Standard fields come first. A source field is used only where the natural concept of the item is non-standard and has no valid "Maps to":
- 4149860 Tenesmus is deprecated and has only "poss_eq" links, so it goes to `condition_source_concept_id` or `observation_source_concept_id`.
- ATC classes for item 89 are classification concepts, not drugs: `drug_concept_id` may be 0 with the ATC code in `drug_source_concept_id`.

## A6. Concept sets and descendants (E1)
- Every set is a list of ancestors plus all descendants from `@cdm.concept_ancestor`. Name matching is never used.
- Where hierarchies overlap with another eCRF item, the overlapping branch is removed and named in the rationale. Examples: 4167250 Renal pain is a child of 200219 Abdominal pain; 4141062 Fever greater than 38 Celsius and 4328373 Pyrexia of unknown origin are children of 437663 Fever; lymphoma and leukaemia sit under malignant neoplasm; the Organism root contains the generic MDRO organism concepts.

## A7. Links between records (E8, E9)
- Links are followed only through:
  - the event fields: `measurement_event_id` with `meas_event_field_concept_id`, and `observation_event_id` with `obs_event_field_concept_id`; the field concept is resolved by its name in the CDM vocabulary (`specimen.specimen_id`, `measurement.measurement_id`, `observation.observation_id`);
  - FACT_RELATIONSHIP, read in both directions, for domains 21 Measurement, 27 Observation and 36 Specimen;
  - EPISODE_EVENT, through the episode node.
- The specimen type is read from the linked SPECIMEN row (E9). A test concept says "blood" only when the LOINC system is blood.
- A specimen or an episode is used to attach the MDRO flag or a phenotype to an isolate only when that node is linked to exactly one organism result. Otherwise the attachment would be ambiguous.

## A8. Blood-culture isolates (S4, S5, BC+)
- An isolate is a MEASUREMENT row that meets all four conditions:
  - (a) **blood context:** a blood-culture LOINC test (600-7, 17928-3, 17934-1 and their numbered variants, 601-5 and the fungus variants), or linked to a SPECIMEN whose concept descends from 4001225 Blood specimen, or linked to such a measurement;
  - (b) **result:** the value is an organism (a descendant of 4259632 Organism, minus the generic 45770553 Multidrug resistant organism and 37017134 Multidrug-resistant bacteria), or a positive value (Positive, Present, Detected, Yes, +);
  - (c) **not an MDRO test or a susceptibility test;**
  - (d) **ED episode,** as in A1.
- Rows with organism values are isolates. A positive-only row is an isolate only when it is not linked to an organism row, shares no specimen or episode with one, and has no organism row of the same person on the same date. That last guard is the only use of dates. It only removes candidates and prevents double counting when a positive flag and the organism are stored as two rows. It never attaches an attribute.
- `isolate_id` is the `measurement_id`.
- **Aetiology:** an exact concept match for the five species (4011683, 4209452, 4149419, 4198675, 4321152), as the definitions name single SNOMED codes. Then descendants of 4166716 Enterobacterales give Other Enterobacterales. Everything else, including an unknown organism, is Other bacteria.
- **mdro = 1** when the isolate (or a measurement linked to it, or its uniquely-owned specimen or episode) is linked to a non-negated MDRO assertion: concept or value in {45770553, 37017134, 1988251, 21491103, 36307673, 1621092, 37154632}. Fallback: mdro = 1 also when the isolate has at least one resistance phenotype (A9). The S5 footnote computes phenotypes over MDRO isolates, so phenotypes are recorded for MDRO isolates.
- **Phenotypes:** linked susceptibility results whose value is Resistant (4148441, 45878594), positive or empty. Each test concept maps to a code through the LOINC hierarchy nodes "<drug> | Isolate | Antibiotic susceptibilities":
  - 1: ampicillin, penicillin, penicillin G
  - 2: methicillin, oxacillin, cefoxitin
  - 3: vancomycin
  - 4: amoxicillin+clavulanate
  - 5: piperacillin+tazobactam
  - 6: ceftriaxone, cefotaxime
  - 7: cefepime
  - 8: ceftazidime
  - 9: ciprofloxacin
  - 10: meropenem
  - 11: ceftolozane+tazobactam
  - 12: ceftazidime+avibactam

## A9. Derived items and instance-level fallbacks
- **Age (item 4):** a recorded age (LOINC 30525-0, 21612-7, 29553-5, 63900-5) nearest to the index date if one exists. Otherwise completed years from the birth date to the index date; a missing month or day is set to mid-year or mid-month.
- **Over 65 (item 8):** age > 65, i.e. 66 or more in completed years (E11).
- **Vital-sign flags (items 36, 38, 40, 42, 44):** the flag concepts are looked up first. Only if no record of the flag representation exists anywhere in the instance (an uncorrelated NOT EXISTS) is the flag derived from the stored vital sign. The thresholds are temperature > 38 and < 36 °C (stated in item 36), heart rate > 90, respiratory rate > 20, systolic blood pressure < 90 mmHg and SpO2 < 90 %. So the numeric branch cannot add false positives when the flag is stored (E7), and it keeps the row from being empty when the ETL did not store derived flags.

## A10. One value per patient
For Charlson (42538860, with 715970 age-adjusted as a lower-priority fallback), SOFA (36684937, 1616852, 1616328) and qSOFA (506600, 1616732), the record nearest the index date is used, from MEASUREMENT or OBSERVATION with a numeric value. Ties go to the higher value. Component and modified SOFA scores are excluded.

## A11. Time windows (E11)
Only the windows written in rows.csv are applied: s3_60 drops records more than 365 days after the index date; s3_66 requires a date strictly before the index date; s3_72 requires 0 to 365 days before it. The "< last N months" labels of the forms are not re-checked. History attributes with an interval ("within 1 year", "within 1 month") are used only to tell item 60 from item 61, which share a value concept.

## A12. Output
PostgreSQL, one SELECT per file, `@cdm.` prefix, the exact column names of the brief. Persons outside the cohort and duplicates are left to the engine.
