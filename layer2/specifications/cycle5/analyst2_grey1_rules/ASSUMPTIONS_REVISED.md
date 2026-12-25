# Revised global assumptions (revision with ETL_basic_rules.md)

This file amends spec_start/ASSUMPTIONS.md. Where it or CHANGES.md disagrees with ASSUMPTIONS.md or RATIONALE_*.md, this file and CHANGES.md prevail. Rule IDs refer to inputs_rules/ETL_basic_rules.md.

## B1. Index date and ED visit (amends A1)
P2: one VISIT_OCCURRENCE per person, concept 9203, `visit_start_date` = item 2 = index date. The spec_start selection (earliest 9203/262 visit) returns that visit, so unchanged files keep it. Revised files take the 9203 visit directly. The observation-period fallback is not used in them: P2 makes it unnecessary, and P3 starts the period 365 days before the index date, so it would be wrong.

## B2. Which rows belong to which form (amends A1, E10)
- ED rows carry the ED visit, including the explicit "No" rows (P5). Previous infections, colonisations and antibiotic treatments have `visit_occurrence_id` NULL (P5, L1, L2, D1).
- Site-of-infection rows are the only CONDITION_OCCURRENCE rows with a status, 32890 (S1). ED findings (symptoms, signs, sepsis) are read as conditions in the ED visit with a status other than 32890. Site rows are read by status 32890 alone, with no date window and no EX exclusions.
- The "ED visit or dated on/after the index date" arm of A1 is no longer used in revised files.

## B3. Reading a Yes and excluding negations (amends A3, A4)
- ED findings come from the concept fields only (`condition_concept_id`, `observation_concept_id`; H1, H5). The finding is never read from `value_as_concept_id` (H3). Absent findings are 4189457 Clinical finding absent + value (H3), a normal-finding condition for the signs (H5), or no row at all for sepsis and septic shock (S2).
- History items (comorbidities, causes of immunosuppression, MDRO risk factors, devices) come from `observation_concept_id` in the History-of family (descendants of 1340204) with the item concept in `value_as_concept_id` (H2, H7, P7). Their "No" rows use 40481925 or 4166732 (H3), which are outside that family.
- Vocabulary check: 4189457 is the parent of 40481925, and 4168192 Procedure not done is the parent of 4166732 No history of procedure. None of them is under 1340204. spec_start's negation-attribute list (A3.4: descendants of 40481925, 4030249, 4032324) missed 4189457, 4168192 and 4166732. Its "value under a non-negation attribute" reading therefore counted H3 "No" rows in s3_27, s3_31, s3_35, s3_63, s3_67 and s3_73 to s3_77. Revised files do not use that reading.
- The comorbidity files kept unchanged (s3_34, s3_36 to s3_50) still use it. They are safe under these rules: the only negation used for conditions (40481925, H3) is in their exclusion list, and their CONDITION, attribute and non-history branches find no rows under H1, H2, S1 and L1 (see B8).

## B4. Time windows of history items (amends A11)
The window of a history item is carried by its History-of concept, and the "No" rows carry none (H2, H3). Items 60 and 61 share the admission value (H3, second exception). So item 61 is read as descendants of 1340216 History of event within 1 month (1340216, 1340223, 1340221, 1340217), and item 60 as the rest of the family. The History-of chain is 1340204 > 1340219 > 1340225 > 1340224 > 1340218 > 1340226 > 1340222 > 1340220 > 1340216 > 1340223 > 1340221 > 1340217, plus the "longer than" chain under 1340206. H7 devices use plain 1340204. The queries accept the whole family because no other item uses the device-insertion values.

## B5. Microbiology (replaces A7, A8 and the phenotype part of A9)
- Blood-culture record = a SPECIMEN with `specimen_concept_id` 4001225 (M6) and its culture MEASUREMENT with `meas_event_field_concept_id` 1147049 and `measurement_event_id` = specimen_id (M1). Positive = `value_as_concept_id` 9191, i.e. item 95 (M1). One isolate per positive culture MEASUREMENT; polymicrobial cultures are separate records (M2). Dates and visits are not used: BC+ counts a culture "whatever its date", and M6 separates blood cultures without dates.
- Organism = the OBSERVATION with `obs_event_field_concept_id` 1147138 and `observation_event_id` = the culture measurement_id, read from `observation_concept_id` (M2). It is 4259632 when the record has no organism and 0 when the code has no valid Maps to (V1). When V2 gives several organism rows, one is kept: named species first, then Enterobacterales, then other, then 4259632/0.
- MDRO = an OBSERVATION with `obs_event_field_concept_id` 1147165, `observation_event_id` = the organism observation and value 9191 (M3). The flag's concept is not needed because the link identifies it.
- Phenotype = a MEASUREMENT with `meas_event_field_concept_id` 1147165, `measurement_event_id` = the organism observation and value 45878594 (M4).
- Withdrawn from A8: organism as a value, positive-only rows, the same-day guard, the link graph, the unique-owner rule for specimens and episodes, and the phenotype-to-MDRO fallback (M4 loads phenotypes only for MDRO Yes).

## B6. Previous forms (amends A1, A11)
- Previous infection record = CONDITION_OCCURRENCE with visit NULL and no site status (L1, P5). An empty syndrome is 4327875 with `condition_source_value` NULL (L1); s3_61 excludes exactly those rows, because its definition requires the syndrome to be filled in. MDRO of a previous infection: condition, then FACT_RELATIONSHIP (19 to 27), then the organism observation, which has an MDRO observation with value 9191 (L1, M3). The infection date is `condition_start_date` (L1, M5).
- Previous colonisation record = the carrier OBSERVATION with visit NULL (L2), linked by FACT_RELATIONSHIP 27-27 (44818768/44818866) to the organism observation (field 1147138). "Organism filled in" means an organism concept other than 4259632 (M2).
- Previous antibiotic record = DRUG_EXPOSURE with visit NULL (D1). The ED empirical treatment carries the ED visit (D2).

## B7. Derived and imputed values
- Age (P1, N1): item 4 is not loaded; age is derived from the date of birth, and item 8 equals age >= 66. age.sql and s3_06 already do this.
- Signs (H5): when the categorical item is empty, the ETL derives the flag from the measured value. Derived flags are not marked (G2), and G4 asks analyses not to rely on source values, so the sign rows count them as Yes. The source counts item = Yes only. This is an accepted overcount risk where the item was empty. The spec_start numeric fallbacks are removed because H5 makes them unnecessary.
- Site (S1): an empty site is loaded as Unknown with the same concept, so s3_81 counts it. rows.csv says each patient has one site, and G4 asks analyses to rely on the concept fields.

## B8. Files kept unchanged and why
- age.sql, s3_06: P1. The recorded-age branch finds no row (item 4 is not loaded; the item 8 row has no value), and derived age >= 66 equals item 8.
- s3_07: P1 (gender 8507).
- charlson.sql, sofa.sql, s3_54 to s3_57: H6 (MEASUREMENT with `value_as_number`). The non-standard SOFA and qSOFA concepts map to 36684937 and 506600, which are in the sets.
- s3_34, s3_36 to s3_50: H2/H3 as in B3. The item 20 "No" row (40481925 + malignant neoplasm) is excluded. Item 21 codes are read as history values like item 20 (H2, V2), a residual risk already noted in RATIONALE_2.
- s3_65, s3_71: the history reading is limited to descendants of 1340204, so H3 rows are excluded. The other branches find nothing under H2 and P7.

## B9. Vocabulary checks of this revision
- "In situ" findings and their Maps to value: 40491445 Intravenous catheter in situ to 4214115; 40486191 Central venous catheter in situ to 4052413; 42872380 PICC, 4231223 and 4234785 to 4322380, 40482732 and 42709988 (all under 4214115). 4208026 and 3564680 Urinary catheter in situ to 36715149; 37109714 to 4076762 (under 4250000); 4234631 and 3555913 to 4023112. 42709970 and 3558950 Nasogastric tube in situ to 4227418. 42539099, 4060089 and 3558892 to 4145884; 42709971 to 4165384; 42709974 to 4298105; 37174659 to 44783274 (under 4145884). 4265443 Device in situ to 37204303. 45763675 and 44813961 to 4188466; 42710014 and 44783516 to 4287375. 4204620 to 37156340.
- Ancestry: 4145884, 4165384, 4298105, 4188466 and 4287375 are under 4301351 Surgical procedure. 4145884, 4165384 and 4298105 are under 37204304. 4214115, 4227418 and 37156340 are under 37204303. 4138933 ICU admission is not under 8715. 42537216 and 4331670 are under neither 132797 nor 132736.
- The susceptibility tests 3009403, 3025242, 3024831, 3009016, 3004705, 3023852, 3014271, 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627 and 43533628 are each a direct child of the spec_start LOINC hierarchy node of their drug.
- The normal sign findings (4026687, 4049362, 4065875, 4297303, 4119019, 4314812) are not under any abnormal-sign or symptom root. 37162916 Hyperthermia is under 4178904, not under 437663 Fever.
