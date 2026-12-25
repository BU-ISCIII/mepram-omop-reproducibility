# RATIONALE, part 1 of 3: core files, demographics and symptoms

Part 1 covers cohort.sql, age.sql, charlson.sql, sofa.sql, isolates.sql, phenotypes.sql and the rows s3_06 to s3_24.
Part 2 covers signs, comorbidities, qSOFA and previous risk factors (s3_26 to s3_77). Part 3 covers the site of
infection (s3_79 to s3_90).

## Conventions shared by all entries

These are stated once here and in ASSUMPTIONS.md. The entries below only say where a file departs from them.

- **K1 Concept sets (E1).** Sets are standard concepts with all their descendants in `@cdm.concept_ancestor`, unless
  the entry says "exact". Exclusions are written as `except` over descendants.
- **K2 Negations (E5).** NEG is one list used in every query. It holds the "No", "Absent", "Negative", "Not detected",
  "No growth", "Unknown", "Not done" and "Not applicable" answers from SNOMED and LOINC, and the negation attributes
  4032324 No history of and 4030249 No past history of. Its ids are 4188540, 45878245, 4132135, 45884086, 9189,
  45878583, 9190, 45880296, 4253629, 45878588, 4272339, 45880729, 4124462, 45878582, 4125556, 40480940, 4032324,
  4030249, 4139623, 4129922, 45877986, 4301433, 45878559, 4294169, 45882470. An OBSERVATION row is dropped when its
  `qualifier_concept_id` is in NEG. A row that carries the finding as its attribute is also dropped when its
  `value_as_concept_id` is in NEG or its `value_as_number` is 0 (a Yes/No item stored as 1/0).
- **K3 Reading OBSERVATION (E3, E4).** A concept in `observation_concept_id` asserts the finding unless K2 negates it.
  For ED-episode findings (symptoms, signs, sepsis, site), a concept in `value_as_concept_id` asserts it only when the
  attribute is neither a history concept nor a negation attribute. The excluded attributes are the descendants of
  1340204 History of event, 40481925 No history of clinical finding, 4030249 and 4032324. For history items
  (comorbidities, previous risk factors), the history attribute is the expected carrier and is accepted.
- **K4 Index date and ED visit.** The ED visit is the earliest VISIT_OCCURRENCE whose concept descends from 9203
  Emergency Room Visit or 262 Emergency Room and Inpatient Visit. Without one, it is the earliest visit; without any
  visit, the index date is the earliest `observation_period_start_date`. The index date is that visit's
  `visit_start_date` (brief section 3: item 2, date of ED admission).
- **K5 Tables (E7).** A branch is added only for a table where the item's concept domain can land: CONDITION_OCCURRENCE
  and OBSERVATION for clinical findings, MEASUREMENT for tests and scores, PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE for
  procedures and devices, and DRUG_EXPOSURE for drugs. A branch for a domain that cannot hold the item is not added.
- **K6 No text matching.** No query matches concept names or source values. The one exception is the CDM field
  concepts used to read the event-link fields, which are resolved by exact name. Those are metadata, not clinical
  concepts.

## spec/cohort.sql (row s3_04, Patients; columns of every S3 row)

- **Representation.** There is one row per PERSON, with index_date as in K4.
  - `sepsis` = 1 if the patient has a CONDITION_OCCURRENCE in the sepsis set, or an OBSERVATION reading of the sepsis
    set under K2 and K3. The sepsis set is the descendants of 132797 Sepsis minus the descendants of 196236 Septic
    shock.
  - `bc_positive` = 1 if the patient has at least one isolate as defined for isolates.sql, using the same blood-context
    and episode logic.
- **Alternatives.** Septic shock is removed because item 47 is a separate item and "is not used to define the groups"
  (brief section 3). In this vocabulary 196236 is not a descendant of 132797, but some "septic shock co-occurrent ..."
  concepts sit under Sepsis, and the `except` removes them. Sepsis evidence from a SOFA rise (Sepsis-3 derivation) was
  rejected because item 46 is recorded as a diagnosis (E11).
- **Basis.** E1, E3, E5, E10, E11. CDM: CONDITION_OCCURRENCE, OBSERVATION, VISIT_OCCURRENCE.
- **Main risk.** The ETL may encode "Sepsis = No" through a convention outside NEG (for example a "Sepsis ruled out"
  concept), or may store the diagnosis only as a septic-shock concept.
- **Confidence.** Medium for sepsis, medium for bc_positive (it depends on the isolate logic), high for the patient
  count.

## spec/age.sql (row s3_05, Age median and IQR)

- **Representation.** First choice is a recorded age: OBSERVATION or MEASUREMENT with concept 3022304 Age,
  3007191 Age - Reported, 3023631 Age calculated or 40766621 Current age or age at death (exact),
  `value_as_number`, taking the record nearest the index date. Otherwise the age is computed from PERSON as the
  floor of the years between the birth date and the index date. When `birth_datetime` is missing, the birth date
  is imputed to mid-month when only `month_of_birth` is known, or to mid-year (1 July) when only `year_of_birth` is
  known.
- **Alternatives.** Computing from year_of_birth only was rejected because it can be off by one year. Item 4 "Age on
  admission to ED" is a recorded number, so it is preferred when present.
- **Basis.** E6 (no filling from neighbouring rows), E11. CDM: PERSON (year, month and day of birth; birth_datetime).
- **Main risk.** If the ETL stored only the year of birth, the mid-year imputation shifts some ages by one year. This
  barely moves the median and IQR.
- **Confidence.** High.

## spec/charlson.sql (row s3_51, Charlson index mean and SD)

- **Representation.** MEASUREMENT or OBSERVATION with concept 42538860 Charlson Comorbidity Index (priority 1) or
  715970 Age-adjusted Charlson comorbidity Index (priority 2), using `value_as_number`. One value per patient: the
  highest priority, then the date nearest the index date, then the highest value.
- **Alternatives.** Computing the index from the comorbidity rows was rejected. The dictionary holds the score as an
  item, and recomputing would not reproduce the source value (E11).
- **Basis.** E1, E11. CDM: MEASUREMENT.
- **Main risk.** The ETL may have used another score concept, or the age-adjusted concept for an unadjusted score.
- **Confidence.** Medium.

## spec/sofa.sql (row s3_53, SOFA mean and SD)

- **Representation.** MEASUREMENT or OBSERVATION with concept 36684937 Sequential Organ Failure Assessment, 1616852
  SOFA Total Score or 1616328 Sequential Organ Failure Assessment SOFA (exact), using `value_as_number`. One value
  per patient: the nearest to the index date, then the highest.
- **Alternatives.** Summing items 49 to 54 was rejected: item 48 is the recorded total (E11).
- **Basis.** E1, E11.
- **Main risk.** A SOFA concept not in the list, or a total stored as a value concept.
- **Confidence.** Medium.

## spec/isolates.sql (rows s4_02 to s4_10, s5_16 to s5_18)

- **Representation.**
  - An isolate is one blood-culture record of the ED episode with a positive result: a MEASUREMENT or OBSERVATION row
    whose value is an organism, or a positive answer.
  - **Blood context (E9).**
    - The SPECIMEN linked to the row is a descendant of 4001225 Blood specimen. The link goes through the event fields
      or FACT_RELATIONSHIP.
    - Or, when no specimen is linked, the test concept itself names blood: 3023368 Bacteria identified in Blood by
      Culture, 3005745 Bacteria identified in Blood by Aerobe culture, 3006673 Bacteria identified in Blood by Anaerobe
      culture, 3027095 Bacteria # 2 identified in Blood by Aerobe culture, and the other blood-culture LOINC tests
      listed in the file (3017348, 3017879, 3004730, 3007827, 3027759, 3024543, 3049876, 3053320, 3009171, 1470017,
      1469621).
  - **Organisms.** The descendants of 4259632 Organism, minus 45770553 Multidrug resistant organism and 37017134
    Multidrug-resistant bacteria. Those two are MDRO flags, not organisms.
  - **Positive answers.** 9191 Positive, 45884084 Positive, 4181412 Present, 45877985 Detected, 4188539 Yes, 45877994
    Yes, 4123508 +.
  - **Episode.** A row belongs to the ED episode when it is in the ED visit or dated on or after the index date. This
    keeps blood cultures from the previous-infection form (items 76 to 78) out.
  - **Organism of a positive-answer row.** When the row carries only a positive answer, the organism is taken from the
    organism row linked to it (E8).
  - **Aetiology.** The exact concepts 4011683 Escherichia coli, 4209452 Klebsiella pneumoniae, 4149419 Staphylococcus
    aureus, 4198675 Pseudomonas aeruginosa and 4321152 Streptococcus pneumoniae get their own labels. Other descendants
    of 4166716 Enterobacterales are "Other Enterobacterales". Everything else is "Other bacteria".
  - **MDRO.** mdro = 1 when a linked row asserts MDRO, or when a linked phenotype is present (as in phenotypes.sql). A
    row asserts MDRO when it has 45770553, 37017134, 1988251 Multidrug resistant gram-negative organism classification,
    21491103 Multiple drug resistant gram negative organism [Identifier], 36307673 Multidrug-resistant organism (MDRO),
    1621092 Multi-resistant or 37154632 Type of antimicrobial resistant organism, as attribute (not negated) or as value.
- **Links (E8).** The link graph is built from:
  - `measurement_event_id` and `observation_event_id`, with the target table read from the field concept;
  - FACT_RELATIONSHIP for the Measurement (21), Observation (27) and Specimen (36) domains;
  - EPISODE_EVENT.

  It is made symmetric because each relationship is stored in both directions.
- **Alternatives.** Rebuilding links from dates was rejected (E8). Inferring blood from a test that names no specimen
  was rejected (E9). Exact species concepts are used for the named rows, as the row definitions give exact SNOMED
  codes (E11).
- **Basis.** E1, E5, E6, E8, E9, E11. CDM: MEASUREMENT, OBSERVATION, SPECIMEN, FACT_RELATIONSHIP, EPISODE_EVENT.
- **Main risk.**
  - The ETL may store the blood-culture record with no link and no blood-naming test. Those isolates would then be
    lost.
  - Each positive record may be stored twice (positive answer plus organism row) without a link. That would double
    count.
- **Confidence.** Medium for counts by aetiology, low to medium for MDRO.

## spec/phenotypes.sql (rows s5_03 to s5_15)

- **Representation.** For each isolate (same CTEs and isolate_id as isolates.sql), phenotype k is present when a row
  linked to the isolate is a susceptibility test under that code's LOINC hierarchy nodes, and its value is one of
  these:
  - 4148441 or 45878594 Resistant;
  - a positive or Yes answer;
  - no coded value (a checkbox stored as presence).

  The nodes are LOINC Hierarchy classification concepts:

  | Code | Nodes |
  |---|---|
  | 1 | 37042456 Ampicillin, 37074113 Penicillin, 37052798 Penicillin G |
  | 2 | 37060998 Methicillin, 37025855 Oxacillin, 37037161 cefOXitin |
  | 3 | 37042923 Vancomycin |
  | 4 | 37038447 Amoxicillin+Clavulanate |
  | 5 | 37055082 Piperacillin+Tazobactam |
  | 6 | 37050543 cefTRIAXone, 37030670 Cefotaxime |
  | 7 | 37022081 Cefepime |
  | 8 | 37061061 cefTAZidime |
  | 9 | 37048138 Ciprofloxacin |
  | 10 | 37070099 Meropenem |
  | 11 | 37071989 Ceftolozane+Tazobactam |
  | 12 | 37075895 cefTAZidime+Avibactam |

- **Alternatives.** Grouping by organism Gram stain was rejected. Item 99 is recorded as marked phenotypes, not
  derived (E11). The nodes are disjoint per drug: 43533628 (ceftazidime+avibactam) is not under the ceftazidime node,
  so code 8 does not absorb code 12.
- **Basis.** E1, E3, E5, E8, E11.
- **Main risk.**
  - The ETL may encode item 99 as an MDRO-type value on one row (a phenotype as value concept) and not as
    susceptibility tests. Such rows are not read.
  - "Intermediate" results are not counted.
- **Confidence.** Low to medium.

## spec/rows/s3_06.sql (Over 65)

- **Representation.** The same age logic as age.sql, with age > 65.
- **Basis.** E11 (strictly over 65).
- **Main risk.** Ages near the cut-off when the birth date is imputed.
- **Confidence.** High.

## spec/rows/s3_07.sql (Men)

- **Representation.** PERSON.gender_concept_id = 8507 MALE (exact).
- **Basis.** CDM: PERSON. Gender concepts are a closed standard set.
- **Main risk.** None of note.
- **Confidence.** High.

## Symptoms, rows s3_09 to s3_24: shared representation

- **Representation.** CONDITION_OCCURRENCE (`condition_concept_id` in the set), unioned with OBSERVATION read under K2
  and K3 (attribute in the set and not negated, or value in the set under a non-history, non-negation attribute).
- **Time window.** None. Symptoms are a section of the ED episode, and each patient has one episode (brief section 3).
  Onset dates may precede the ED date, so a window would drop true records (E11).
- **Alternatives.** MEASUREMENT was not searched: symptom concepts are Condition or Observation domain (K5).
  Source-concept branches were added only where the natural concept is non-standard with no Maps to (E2). That
  applies to s3_24 only.
- **Basis.** E1, E2, E3, E4, E5, E7.
- **Main risk (all rows).** A symptom recorded as a history value would be rejected by K3. A "No" answer coded outside
  NEG would be counted.

## spec/rows/s3_09.sql (Fever, symptom)

- **Concept set.** Descendants of 437663 Fever, minus the descendants of 4141062 Fever greater than 100.4 Fahrenheit,
  4260205 Hyperpyrexia and 4328373 Pyrexia of unknown origin.
- **Alternatives.** 4141062 (Measurement domain) and Hyperpyrexia describe a measured sign. They are used by s3_29, so
  the symptom row and the sign row are not built from the same concepts. PUO is a diagnosis, not a symptom. 4178904
  Body temperature above reference range (the parent of Fever) is left to the sign row.
- **Main risk.** The ETL may code the fever symptom and the fever sign with the same concept. Both rows would then take
  the same patients.
- **Confidence.** Medium.

## spec/rows/s3_10.sql (Shortness of breath)

- **Concept set.** Descendants of 312437 Dyspnea.
- **Confidence.** High.

## spec/rows/s3_11.sql (Cough)

- **Concept set.** Descendants of 254761 Cough.
- **Confidence.** High.

## spec/rows/s3_12.sql (Abdominal pain)

- **Concept set.** Descendants of 200219 Abdominal pain, minus the descendants of 4167250 Renal pain, 4012551 Renal
  angle pain, 4152353 Loin pain and 4090433 Flank pain.
- **Alternatives.** Renal pain sits under Abdominal pain in SNOMED. Without the subtraction, item "pain in the renal
  fossa" would also count as abdominal pain (E11: separate items).
- **Main risk.** A patient with both items keeps abdominal pain only if it is coded with another concept, which is the
  expected case.
- **Confidence.** High.

## spec/rows/s3_13.sql (Vomiting)

- **Concept set.** Descendants of 441408 Vomiting.
- **Confidence.** High.

## spec/rows/s3_14.sql (Dysuria)

- **Concept set.** Descendants of 197684 Dysuria.
- **Confidence.** High.

## spec/rows/s3_15.sql (Diarrhoea)

- **Concept set.** Descendants of 196523 Diarrhea.
- **Confidence.** High.

## spec/rows/s3_16.sql (Pain in the renal fossa)

- **Concept set.** Descendants of 4167250 Renal pain, 4012551 Renal angle pain, 4152353 Loin pain and 4090433 Flank
  pain.
- **Alternatives.** There is no SNOMED concept "renal fossa pain". Renal angle pain is the closest; loin and flank pain
  are its usual clinical equivalents.
- **Main risk.** Flank pain from non-renal causes is also counted.
- **Confidence.** Medium.

## spec/rows/s3_17.sql (Joint pain)

- **Concept set.** Descendants of 77074 Pain of joint.
- **Confidence.** High.

## spec/rows/s3_18.sql (Nausea)

- **Concept set.** Descendants of 31967 Nausea.
- **Confidence.** High.

## spec/rows/s3_19.sql (Skin lesions)

- **Concept set.** Descendants of 4316083 Skin lesion, minus the descendants of 432250 Infectious disease.
- **Alternatives.** Skin infections are a site of infection (item 45), not a symptom. Cellulitis concepts are not under
  Skin lesion here.
- **Main risk.** The ETL may code the symptom with a more general concept, for example a skin finding outside Skin
  lesion.
- **Confidence.** Medium.

## spec/rows/s3_20.sql (Cephalalgia)

- **Concept set.** Descendants of 378253 Headache.
- **Confidence.** High.

## spec/rows/s3_21.sql (Rib pain)

- **Concept set.** Descendants of 4182327 Rib pain.
- **Main risk.** The source may mean chest-wall or pleuritic pain coded with another concept.
- **Confidence.** Medium.

## spec/rows/s3_22.sql (Pollakiuria)

- **Concept set.** Descendants of 4012368 Increased frequency of urination (Observation domain), plus 200843 Finding
  of frequency of urination.
- **Alternatives.** 200843 is included because 40519497 maps to it. Its other descendants (for example decreased
  frequency) are not included.
- **Main risk.** A generic "frequency of urination" record with a "decreased" value would be counted through 200843.
- **Confidence.** Medium.

## spec/rows/s3_23.sql (Mucous membranes lesions)

- **Concept set.** Descendants of 4077967 Lesion of mucosa and 4318379 Disorder of mucous membrane, minus the
  descendants of 432250 Infectious disease.
- **Main risk.** 4318379 is broad: mucosal disorders that are not lesions are counted.
- **Confidence.** Medium to low.

## spec/rows/s3_24.sql (Tenesmus)

- **Concept set.** Descendants of 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder. In addition,
  `condition_source_concept_id` or `observation_source_concept_id` = 4149860 Tenesmus.
- **Alternatives.** 4149860 is the natural concept. It is non-standard and has no Maps to (only "possibly equivalent
  to" links to the two standard concepts), so it can only be found in the source field (E2).
- **Main risk.** The ETL may have dropped the item when no standard concept existed.
- **Confidence.** Medium.
