# CHANGES: revision of spec_start with inputs_rules/ETL_basic_rules.md

Rule IDs in brackets are those of ETL_basic_rules.md; E1-E11 are the expert practices. The global decisions that changed are in ASSUMPTIONS_REVISED.md (R1-R11). They supersede G2, G3, G5-G8, G10-G12 and G14-G16 of ASSUMPTIONS.md, and the matching parts of RATIONALE_*.md. Concept sets that are not mentioned below are kept as in spec_start. Confidence is the chance that the row reproduces the source value.

Templates named in the table:
- **T-ED (ED findings).** Three branches, each restricted to rows that carry the 9203 ED visit:
  - CONDITION_OCCURRENCE with condition_status_concept_id not 32890;
  - OBSERVATION with the concept in observation_concept_id;
  - MEASUREMENT with the concept in measurement_concept_id.

  Removed: the current-episode attribute shape, the LOINC-answer roots, the NEG/value filters and the vital-sign High/Low branch. The shared nearest-root table gains 4260205 Hyperpyrexia as a level-0 root of s3_29. Hyperpyrexia is the 'Maps to' target of SNOMED 248452006 Hyperthermia and is a child of 437663 Fever. The exclusion roots of G4 are kept. [H1, H3, H5, P5, S1, V1; E7, E10]
- **T-H2 (comorbidities).** Only OBSERVATION with observation_concept_id in desc(1340204 History of event) and value_as_concept_id in the row set. Removed: CONDITION_OCCURRENCE, the event shape, the other attribute concepts and the NEG/value filters. LOINC answers are kept as possible values. [H2, H3, H4, P5; E3, E4, E7]
- **T-SITE (site of infection).** Only CONDITION_OCCURRENCE with condition_status_concept_id 32890, classified by the nearest-root rule over the site roots. 42537216 Catheter related bloodstream infection is added as a root of s3_85: its direct parents are roots of both s3_85 and s3_87, so it tied. Removed: the exclusion roots, the OBSERVATION branch and the ED-episode visit/date test. [S1, P5, P6; E7, E10]

| File | What changed | Justification | Confidence |
|---|---|---|---|
| cohort.sql | index_date = start of the single 9203 visit (fallback: first observation period start + 365). Sepsis = CONDITION_OCCURRENCE in desc(132797) on the 9203 visit, excluding site rows (status 32890); the OBSERVATION/attribute branches and NEG filters are removed. bc_positive = a MEASUREMENT linked by meas_event_field 1147049 to a SPECIMEN 4001225, with value 9191. Removed: the test lists, the generic-test guard, the FACT_RELATIONSHIP/EPISODE link machinery and the string matching. | P2, P3, P5, S1, S2, M1, M5, M6; E7, E8, E9, E10 | high (index, bc_positive); medium-high (sepsis) |
| age.sql | Recorded-age branch removed. Age = completed years from the birth date to the 9203 visit start. | P1, P2, N1; E11 | high |
| isolates.sql | Rewritten on the M chain. Isolate = positive blood-culture MEASUREMENT, isolate_id = measurement_id. Organism = observation_concept_id of the OBSERVATION linked by field 1147138; when V2 gives several rows, a named species is preferred. mdro = a flag OBSERVATION linked to that organism row by field 1147165 with value 9191. Removed: the MDR concept set, the de-duplication guard and the multi-hop links. | M1, M2, M3, M5, M6, V2; BRIEF section 3; E8, E9, E11 | high |
| phenotypes.sql | Rewritten. Phenotype = MEASUREMENT linked to the isolate's organism row by field 1147165 with value 45878594. The code comes from a literal list of 19 LOINC "<antibiotic> [Susceptibility]" concept ids. Removed: the LOINC name match and the resistant-organism concepts. | M4; E1, E7, E8 | medium-high |
| rows/s3_06.sql | Age from the birth date only; age >= 66. | P1 (item 8 Yes exactly when this holds) | high |
| rows/s3_09.sql | T-ED | H1, P5; E7, E10 | medium |
| rows/s3_10.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_11.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_12.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_13.sql | T-ED | H1, P5; E7, E10 | high |
| rows/s3_14.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_15.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_16.sql | T-ED | H1, P5; E7, E10 | medium-low |
| rows/s3_17.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_18.sql | T-ED | H1, P5; E7, E10 | high |
| rows/s3_19.sql | T-ED | H1, P5; E7, E10 | medium |
| rows/s3_20.sql | T-ED | H1, P5; E7, E10 | medium-high |
| rows/s3_21.sql | T-ED | H1, P5; E7, E10 | medium-low |
| rows/s3_22.sql | T-ED | H1, P5; E7, E10 | medium |
| rows/s3_23.sql | T-ED | H1, P5; E7, E10 | low-medium |
| rows/s3_24.sql | T-ED. The source-concept branch for 4149860 Tenesmus (concept 0) is kept and restricted to the ED visit. | H1, P5, V1; E2, E7 | medium-low |
| rows/s3_26.sql | T-ED, vital branch removed | H1, H5, P5; E7 | medium |
| rows/s3_27.sql | T-ED, vital branch removed. "Absent" is a 4189457 row and is not counted. | H1, H3, H5, P5 | medium |
| rows/s3_28.sql | T-ED, vital branch removed | H1, H5, P5 | medium |
| rows/s3_29.sql | T-ED, vital branch removed; 4260205 Hyperpyrexia added as a root | H1, H5, P5, V1 | medium |
| rows/s3_30.sql | T-ED, vital branch removed | H1, H5, P5 | medium |
| rows/s3_31.sql | T-ED. 436222 is Observation domain, so it is read in OBSERVATION; the 4189457 negation row is not counted. | H1, H3, P5 | medium-high |
| rows/s3_32.sql | T-ED, vital branch removed | H1, H5, P5 | medium |
| rows/s3_34.sql | T-H2 | H2, H4 | high |
| rows/s3_35.sql | T-H2. Added roots 4153516 Patient immunocompromised and 4157007 Patient immunosuppressed: they lie outside 4242843 and 433740. | H2; E1 | medium |
| rows/s3_36.sql | T-H2. Root changed from 438112 to 443392 Malignant neoplastic disease. Exclusions changed to desc(4147164 haematological malignancy) and 432250. The item-20 concept is "malignant neoplasms in general" (H3 exception). Item 21 may hold codes, including D codes and haematological C codes, while item 20 is No. | H2, H3, H4; E11 | medium |
| rows/s3_37.sql | T-H2 | H2 | medium-high |
| rows/s3_38.sql | T-H2 | H2 | medium-high |
| rows/s3_39.sql | T-H2 | H2 | medium |
| rows/s3_40.sql | T-H2 | H2 | medium-high |
| rows/s3_41.sql | T-H2 | H2 | medium |
| rows/s3_42.sql | T-H2 | H2 | high |
| rows/s3_43.sql | T-H2. Root 4148231 dropped: it can only come from item 26, and H4 guarantees that desc(the item concept) finds every Yes answer to item 25. | H2, H4; E7 | medium-high |
| rows/s3_44.sql | T-H2 | H2 | medium-high |
| rows/s3_45.sql | T-H2 | H2 | medium-high |
| rows/s3_46.sql | T-H2 | H2 | medium-high |
| rows/s3_47.sql | T-H2 | H2 | medium-low |
| rows/s3_48.sql | T-H2 | H2 | medium-high |
| rows/s3_49.sql | T-H2 | H2 | medium |
| rows/s3_50.sql | T-H2 | H2 | medium-high |
| rows/s3_59.sql | OBSERVATION with History-of concept in {1340204} or W12 (desc(1340218) minus desc(1340216)), and value in the hospital set. The event branch and the other attribute concepts are removed. | H2, H3, P7; E3, E11 | medium |
| rows/s3_60.sql | DRUG_EXPOSURE with visit_occurrence_id NULL and start <= index + 365. The route/date heuristics, the ATC set and the OBSERVATION branch are removed. | D1, D2, P5, V3; E11 | high |
| rows/s3_61.sql | CONDITION_OCCURRENCE with visit_occurrence_id NULL and condition_source_value not empty. An empty syndrome is 4327875 with a NULL source value, and option 13 may share that concept. | L1, P5, G4; E11 | high |
| rows/s3_62.sql | OBSERVATION with History-of concept in W1 = desc(1340216) and value in the hospital set. The event branch is removed. | H2, H3, P7 | medium |
| rows/s3_63.sql | OBSERVATION 1340204 with value in desc(4214115 Catheterization of vein) or desc(4052413 Central venous cannula insertion). These are the 'Maps to value' of Intravenous catheter in situ and of Central venous catheter in situ. Device, condition and other attribute branches are removed. | H7, N1 | medium-high |
| rows/s3_64.sql | OBSERVATION 1340204 with value exactly 37204303 Insertion procedure, the 'Maps to value' of Device in situ | H7, N1 | high |
| rows/s3_65.sql | OBSERVATION with value of class s3_65 and either a W1 attribute or any History-of attribute; the generic 4322976 needs W1. The event branch and PROCEDURE_OCCURRENCE are removed. | H2, P5; E3 | medium-low |
| rows/s3_66.sql | Previous-infection condition (visit NULL) related by FACT_RELATIONSHIP 44818768/44818866 to an organism OBSERVATION with a 1147165 flag of value 9191, and condition_start_date < index. The concept sets and the "bad" set are removed. | L1, M3, P5, P6; E8, E11 | high |
| rows/s3_67.sql | OBSERVATION 1340204 with value in desc(36715149 Introduction of urinary catheter), which covers every urinary in-situ value | H7, N1 | high |
| rows/s3_68.sql | (W12 attribute and value of class s3_68) or (1340204 with value exactly 37204304, 4287998 or 40481840). The event branch and PROCEDURE_OCCURRENCE are removed; valve device rows (plain 1340204, H7) are kept out. | H2, H7 | medium-low |
| rows/s3_69.sql | Carrier OBSERVATION related by FACT_RELATIONSHIP (27-27) 44818768/44818866 to an organism OBSERVATION (field 1147138) whose concept is not 4259632. The carrier concept set is removed. | L2, M2; E8, E11 | high |
| rows/s3_70.sql | (W12 attribute and value of class s3_70) or (1340204 with value exactly 4301351, the vocabulary mapping of History of surgery). The event branch is removed. | H2, H7 | medium |
| rows/s3_71.sql | Any History-of attribute with value in the ICU set. The event branch and the other attributes are removed. | H2 | medium-high |
| rows/s3_72.sql | Colonisation carrier OBSERVATION (identified as in s3_69) dated [index-365, index] | L2, P6; E11 | high |
| rows/s3_73.sql | OBSERVATION 1340204 with value in desc(4145884) or desc(4165384), the 'Maps to value' of the prosthetic, mechanical and biologic valve in-situ findings | H7, N1 | high |
| rows/s3_74.sql | Any History-of attribute with value of class s3_74 (dialysis nearest-root). The condition, procedure and event branches are removed. | H2, H3 | medium-high |
| rows/s3_75.sql | As s3_74, class s3_75 | H2, H3 | medium-high |
| rows/s3_76.sql | OBSERVATION 1340204 with value in desc(4227418 Insertion of nasogastric tube) | H7, N1 | high |
| rows/s3_77.sql | Any History-of attribute with value in desc(4287375 Shunt of cerebral ventricle to extracranial site, which includes 4188466) or 40492327. Item 71 is not an H7 device; the device and procedure tables are removed. | H2, N1; E7 | medium |
| rows/s3_79.sql | T-SITE | S1 | high |
| rows/s3_80.sql | T-SITE | S1 | medium-high |
| rows/s3_81.sql | Persons with a status-32890 row of which none lies under any named-site root. This replaces the complement over all ED records; S1 loads an empty site as Unknown. | S1, P5; E6 | medium |
| rows/s3_82.sql | T-SITE | S1 | medium |
| rows/s3_83.sql | T-SITE | S1 | medium-high |
| rows/s3_84.sql | T-SITE | S1 | medium-high |
| rows/s3_85.sql | T-SITE with the 42537216 root | S1 | medium |
| rows/s3_86.sql | T-SITE | S1 | medium |
| rows/s3_87.sql | T-SITE; CRBSI no longer ties here | S1 | medium |
| rows/s3_88.sql | T-SITE | S1 | medium |
| rows/s3_89.sql | T-SITE | S1 | medium-high |
| rows/s3_90.sql | T-SITE | S1 | medium-low |

All other files are unchanged:
- charlson.sql, sofa.sql and rows/s3_54.sql to rows/s3_57.sql. H6 confirms that scores are MEASUREMENT value_as_number, so their OBSERVATION fallback is never reached.
- rows/s3_07.sql. P1 confirms gender_concept_id 8507.
- ASSUMPTIONS.md, RATIONALE_*.md and VOCABULARY_LOG.md. They are superseded where ASSUMPTIONS_REVISED.md and this file say so.
