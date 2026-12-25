# ASSUMPTIONS, revision 3 (ETL basic rules and aggregated profile)

These are the global decisions that change from spec_start/ASSUMPTIONS.md (revision 2). Decisions not listed here stay as in revision 2. Rule IDs refer to inputs_rules/ETL_basic_rules.md. Profile files are cited as A (achilles_results.csv, analysis_id) and X1 to X6 (ext01 to ext06). Vocabulary checks were made with read-only walks of vocabulary/concept_ancestor_direct.tsv.

## R1. Material
This revision adds the ETL basic rules and the aggregated profile to the material of revision 2. The profile is used to confirm which concepts, fields and links occur. It is never used as a mapping table: which item a concept represents is still decided from rows.csv, the data dictionary and the vocabulary.

## R2. Index date (G1, unchanged)
G1 is unchanged and P2 confirms it: there is exactly one 9203 Emergency Room Visit per person (A 200/201: 3855), starting on item 2. The idx CTE of revision 2 is kept verbatim.

## R3. ED episode versus previous events (replaces G2)
The ED episode is no longer told from earlier events by dates. These fields do it:
- The site of infection is the only kind of condition row with condition_status_concept_id 32890 (S1; X5: 12 site concepts, 3855 persons; A 414).
- Previous infections, previous colonisations and previous antibiotics have visit_occurrence_id NULL (P5, L1, L2, D1).
- The empirical treatment and the ED cultures carry the ED visit (P5, D2, M5).
- Blood cultures are identified by their SPECIMEN (M6), whatever their date (BRIEF section 3).

## R4. History items (replaces the history part of G4)
- Comorbidities use observation_concept_id in 1340204 History of event + desc. These are the H2 family 1340204 to 1340226: every "within" and "longer than" concept descends from 1340204 (checked).
- The windowed MDRO risk factors use their window concept, exactly (H2, and the last paragraph of H3: "the window of a history item is in its History of concept"). The window concept is 1340218 within 1 year for items 60, 62, 63 and 64, and 1340216 within 1 month for items 61 and 65 (A 822).
- The exact concept is required for item 60, because 1340216 is a descendant of 1340218. It is also required for item 64, because the item 30 causes 4208341 Solid organ transplant and 4120445 Hemopoietic stem cell transplant are recorded under 1340204 and descend from 37204304.
- History rows are dated on the index date (P6, P7), so no date test is applied to them.
- In revised files, history items are no longer read from CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE or the observation attribute (H2, H7, P7, E7).

## R5. Negations (refines G5)
- The H3 negation attributes 40481925, 4166732, 4189457 and 4168192 are never part of a concept set.
- Some item sets receive descendants that another item records. Item 21 cancer types (V2) fall under 194984 Disease of liver, 432571 Malignant lymphoma and 317510 Leukemia. For those items, persons who carry the item's own No row (40481925 + item concept) are excluded (s3_43, s3_45, s3_46).
- For item 20 the No row is not loaded when item 21 holds a code (H3 exception). s3_36 therefore uses the exact item 20 level concepts: 443392, and 432851 (which is under 443392).

## R6. Microbiology chains (replaces G6 to G10 in the revised files)
- **Culture:** MEASUREMENT linked by meas_event_field_concept_id 1147049 to a SPECIMEN. Positive = 9191 (M1).
- **Blood culture:** the SPECIMEN is 4001225 + desc (M6; X1, X2: 3023368 and 3009171).
- **Organism:** OBSERVATION linked by obs_event_field_concept_id 1147138. 4259632 Organism means no organism was recorded (M2).
- **MDRO flag:** OBSERVATION 37017134 + desc, field 1147165, value 9191 (M3).
- **Phenotype:** MEASUREMENT, field 1147165, value 45878594 Resistant, coded by the LOINC hierarchy groups of G10 (M4). Each of the 12 tests in the profile is under exactly one group.
- **Isolate:** one per positive blood culture MEASUREMENT, with isolate_id = measurement_id (BRIEF section 3, M2, V2).
- **Previous infection link:** condition, then FACT_RELATIONSHIP 44818768/44818866, then organism (L1; X3).
- **Previous colonisation link:** carrier observation 4280828, then FACT_RELATIONSHIP 44818768/44818866, then organism (L2; X3).
- The generic multi-hop link CTE of revision 2 remains only in unchanged files (s3_72). There it reduces to the carrier observation date, because all rows of a chain share the date (M5, L2).

## R7. Time windows (refines G11)
Date tests are applied only where rows.csv asks for them:
- s3_60: drug_exposure_start_date no later than index + 365 (D1).
- s3_66: condition_start_date strictly before the index date (L1, P6).
- s3_72: unchanged.

## R8. Age and item 8 (refines G14)
age.sql is unchanged: item 4 is not loaded, so age is derived from the date of birth and the index date (P1). s3_06 reads item 8 directly: OBSERVATION 4010349 Age more than 65 years, which P1 states equals age 66 or more (X6: 2457 persons).

## R9. Values the ETL derives or imputes that cannot be separated (residual risks, no query change)
- **Signs (s3_26 to s3_32):** a categorical sign is derived from the measured value when the eCRF item is empty (H5), and no field flags it (G2).
- **Site of infection (s3_81):** an empty site is loaded as Unknown with the same concept (S1).
These rows may therefore exceed the source counts.

## R10. Unchanged files checked against the profile
Each of these unchanged files reads the concepts that the profile shows in the instance:
- **Symptoms:** 437663, 312437, 254761, 200219, 441408, 197684, 196523, 4012551, 77074, 31967, 4316083, 378253, 4182327, 4012368 (observation), 4077967 (under 4318379, so in s3_23), and Tenesmus as condition_concept_id 0 with source 4149860 (A 425: 65).
- **Signs:** 444070, 437390, 317002, 4178904, 317376, 436222 (observation), 435371 (under 3661548). No instance condition concept falls in another symptom or sign set (checked).
- **Comorbidity values under 1340204:** 201820, 4242843, 46271022, 319835, 255573, 381316 (under 381591), 321052, 4182210, 4329847, 255334, 4027663, 4267414, 374022. No cross-item value falls in these sets (checked).
- **Device values under 1340204:** 4214115, 37204303, 36715149, 4145884 (under 4145119), 4120120, 4324124, 4227418, 4188466.
- **Scores:** Charlson 42538860, qSOFA 1616732 (values 0 to 3) and SOFA 1616852 (3094 persons) are in MEASUREMENT (A 1801, 1815).
