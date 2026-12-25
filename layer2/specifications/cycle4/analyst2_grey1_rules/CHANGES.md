# CHANGES.md

Revision of spec_start after reading inputs_rules/ETL_basic_rules.md. Rule IDs (G1 to N1) refer to that document, E1 to E11 to expert_practice.md, and R1 to R12 to ASSUMPTIONS_REVISED.md, which defines the shared templates: R2 (findings in the ED), R3 (history items), R4 (comorbidity negation guard), R7 (site of infection), R8 (microbiology chain), R9 (previous forms). Concept sets are those of spec_start unless a line says otherwise.

| File | What changed | Justification | Confidence |
|---|---|---|---|
| cohort.sql | Index date per R1. Sepsis = condition in desc(132797) except desc(196236), with ED visit and no condition status; observation branches dropped. BC+ = R8 blood culture with value 9191, no date window; generic-test, flag and bacteraemia fallbacks dropped | P2, P3, S1, S2, P5, M1, M6, P6, brief section 3; E7, E9 | high |
| age.sql | Completed years from the PERSON birth date to the R1 index date; recorded-age branch dropped (item 4 not loaded) | P1, N1, P2 | high |
| charlson.sql | MEASUREMENT value_as_number only; OBSERVATION and verbatim fallbacks dropped; R1 index date | H6, P2; E7 | medium |
| sofa.sql | MEASUREMENT value_as_number only; preference 1616852 > 36684937 > 1616328; R1 index date | H6, P2; E7 | medium |
| isolates.sql | Rewritten on the chain (R8): one isolate per positive culture measurement linked to specimen 4001225; organism through event field 1147138; MDRO = linked flag with value 9191; no window; all fallbacks dropped | M1, M2, M3, M6, V2, P6, brief section 3; E8, E9 | high |
| phenotypes.sql | Rewritten (R8): Resistant susceptibility measurements linked to the isolate's organism through field 1147165; same test-to-phenotype table; organism-level resistance concepts dropped | M4, M2; E8 | medium |
| rows/s3_06.sql | Age >= 66 from birth date and R1 index date; recorded-age branch dropped | P1 | high |
| rows/s3_09.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | medium (a hyperthermia sign mapped to 437663 would be counted here) |
| rows/s3_10.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_11.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_12.sql | R2 template; set unchanged (renal and ureteric pain still excluded) | H1, P5, S1, H3; E7 | medium |
| rows/s3_13.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_14.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_15.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_16.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | medium |
| rows/s3_17.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_18.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_19.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | low |
| rows/s3_20.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | high |
| rows/s3_21.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | medium |
| rows/s3_22.sql | R2 template; set unchanged (Observation-domain concept, found through the observation branch) | H1, P5, H3; E7 | medium |
| rows/s3_23.sql | R2 template; set unchanged | H1, P5, S1, H3; E7 | low |
| rows/s3_24.sql | R2 template; source-concept branch kept (deprecated Tenesmus concepts with no valid Maps to) | H1, V1, P5; E2, E7 | medium |
| rows/s3_26.sql | R2 template; heart-rate flag branch dropped | H5, H1, P5, S1, H3 | medium (categories derived by H5 are counted; G2) |
| rows/s3_27.sql | R2 template; saturation flag branch dropped (absent = 4189457 row, never matched) | H5, H3, P5 | medium |
| rows/s3_28.sql | R2 template; blood-pressure flag branch dropped | H5, P5, H3 | medium |
| rows/s3_29.sql | R2 template; temperature number and flag branches dropped (category already derived by the ETL) | H5, P5, H3 | medium |
| rows/s3_30.sql | R2 template; respiratory-rate flag branch dropped | H5, P5, H3 | medium |
| rows/s3_31.sql | R2 template (436222 is Observation domain: observation branch); measurement branches dropped | H1, H3, P5 | medium |
| rows/s3_32.sql | R2 template; temperature number and flag branches dropped | H5, P5, H3 | medium |
| rows/s3_34.sql | R3 + R4; condition and attribute branches dropped; set unchanged | H2, H3, H4; E4, E5, E7 | high |
| rows/s3_35.sql | R3 + R4; set unchanged | H2, H3; E4, E7 | medium |
| rows/s3_36.sql | R3 + R4; set changed to (desc(443392 Malignant neoplastic disease) + 438112 exact) minus haematological neoplasms, which drops benign, in-situ and uncertain-behaviour codes of item 21 | H2, H3 (item 20 negates "malignant neoplasms in general"), H4, V2; E1 | medium |
| rows/s3_37.sql | R3 + R4; set unchanged | H2, H3, H4; E7 | medium |
| rows/s3_38.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_39.sql | R3 + R4; set unchanged | H2, H3; E7 | medium |
| rows/s3_40.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_41.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_42.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_43.sql | R3 + R4 (guard removes item 26 codes when item 25 = No); set unchanged | H2, H3, H4, V2 | medium |
| rows/s3_44.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_45.sql | R3 + R4; set unchanged | H2, H3, V2 | high |
| rows/s3_46.sql | R3 + R4; set unchanged | H2, H3, V2 | high |
| rows/s3_47.sql | R3 + R4; set unchanged | H2, H3; E7 | medium |
| rows/s3_48.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_49.sql | R3 + R4; set unchanged | H2, H3; E7 | medium |
| rows/s3_50.sql | R3 + R4; set unchanged | H2, H3; E7 | high |
| rows/s3_54.sql | MEASUREMENT value_as_number only; R1 index date | H6, P2; E7 | medium |
| rows/s3_55.sql | As s3_54 | H6, P2; E7 | medium |
| rows/s3_56.sql | As s3_54 | H6, P2; E7 | medium |
| rows/s3_57.sql | As s3_54 | H6, P2; E7 | medium |
| rows/s3_59.sql | History value in desc(8715, 4205408) + 9201, 262; attribute not "within 1 month or less"; no 4166732 admission row; attribute, procedure and date branches dropped | H2, H3 (item 61 exception), P7, R5 | medium |
| rows/s3_60.sql | DRUG_EXPOSURE with visit NULL and start <= index + 365; drug set, observation branch and index-date exclusion dropped | D1, D2, P5, V1, V3 | high |
| rows/s3_61.sql | Structural: condition with visit NULL and no status, excluding the empty syndrome (4327875 with NULL source value); concept set and date logic dropped | L1, P5 | high |
| rows/s3_62.sql | "Within 1 month or less" history attribute with admission value, or 2 positive admission rows, or 1 positive plus a 4166732 admission row; date, procedure, source-concept branches dropped | H2, H3 (item 61 exception), P7, R5 | medium |
| rows/s3_63.sql | R3; values = H7 venous-catheter targets desc(4214115, 4052413, 4311035, 4322380, 42536500, 40482732, 42709988); device, procedure and condition tables dropped | H7, N1, H2 | medium |
| rows/s3_64.sql | R3; value = 37204303 Insertion procedure exact (Maps to value of Device in situ); generic device concepts, DEVICE_EXPOSURE and 37204304 dropped | H7, N1 | high |
| rows/s3_65.sql | R3 with set unchanged, plus a "within 1 month or less" history row with a Procedure-domain value (only "last month" procedure item) | H2, R5; E7 | low |
| rows/s3_66.sql | Structural: previous-infection condition (visit NULL, dated before index) to FACT_RELATIONSHIP to organism to MDRO flag 9191; heuristics dropped | L1, M3, P5, P6; E8 | high |
| rows/s3_67.sql | R3; 36715149 Introduction of urinary catheter (H7 value) added | H7, N1 | high |
| rows/s3_68.sql | R3; 37204304 accepted under any history attribute (no device value uses it) | H7, H2 | low |
| rows/s3_69.sql | Structural: carrier observation (visit NULL) linked by FACT_RELATIONSHIP to an organism observation other than 4259632 | L2, M2, P5; E8 | high |
| rows/s3_70.sql | R3; set unchanged | H2 | medium |
| rows/s3_71.sql | R3; 32037 Intensive Care added as contact value | H2 | medium |
| rows/s3_72.sql | Structural colonisation record (as s3_69, organism not required), carrier dated index - 365 to index | L2, P6; E8 | high |
| rows/s3_73.sql | R3; set unchanged (contains the H7 value 4145884) | H7, N1 | high |
| rows/s3_74.sql | R3; set unchanged | H2, N1 | medium |
| rows/s3_75.sql | R3; set unchanged | H2, N1 | medium |
| rows/s3_76.sql | R3; set unchanged (contains the H7 value 4227418) | H7, N1 | high |
| rows/s3_77.sql | R3; 4287375 and 40492327 (vocabulary targets of shunt in-situ findings) in set | H2 (item 71 is not an H7 device), N1 | medium |
| rows/s3_79.sql | R7: condition with status 32890; date window, observation and resolved branches dropped; set unchanged | S1 | high |
| rows/s3_80.sql | R7; set unchanged | S1 | high |
| rows/s3_81.sql | R7; 4327875, 132797, 132736 added exact; only persons without another site row | S1, L1 | medium (empty sites loaded as Unknown are counted) |
| rows/s3_82.sql | R7; 194984 exclusion dropped (it only protected comorbidities) | S1, H2 | medium |
| rows/s3_83.sql | R7; set unchanged | S1 | high |
| rows/s3_84.sql | R7; set unchanged | S1 | medium |
| rows/s3_85.sql | R7; set unchanged | S1 | medium |
| rows/s3_86.sql | R7; set unchanged | S1 | medium |
| rows/s3_87.sql | R7; set unchanged | S1 | medium |
| rows/s3_88.sql | R7; set unchanged | S1 | high |
| rows/s3_89.sql | R7; set unchanged | S1 | high |
| rows/s3_90.sql | R7; set unchanged | S1 | medium |

All other files of spec_start (rows/s3_07.sql, ASSUMPTIONS.md, RATIONALE_1.md to RATIONALE_3.md and VOCABULARY_LOG.md) are unchanged, and ASSUMPTIONS_REVISED.md prevails over them where they differ.
