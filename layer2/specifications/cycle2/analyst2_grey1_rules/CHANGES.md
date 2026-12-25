# CHANGES: revision of spec_start with inputs_rules/ETL_basic_rules.md

One line per changed file: file | what changed | justification (ETL rule IDs; expert practice) | new confidence. Global decisions and per-file risks are in ASSUMPTIONS_REVISED.md.

- cohort.sql | index_date = start of the single 9203 visit (fallback observation-period start + 365); sepsis = CONDITION_OCCURRENCE in desc(132797) minus desc(196236) with NULL condition status and an ED visit, OBSERVATION branches removed; bc_positive = culture MEASUREMENT linked by 1147049 to a SPECIMEN 4001225 with value 9191, test-name/organism-value/date branches removed | P2, P3, S2, S1, L1, P5, M1, M6; E7, E8, E9 | high
- isolates.sql | rewritten: one isolate per blood-culture MEASUREMENT (value 9191, SPECIMEN 4001225 via 1147049); organism = OBSERVATION linked by 1147138; several 'Maps to' targets resolved to one aetiology per isolate; mdro = OBSERVATION linked by 1147165 to the organism with value 9191; isolate_id = measurement_id; text matching, two-hop graph and same-date de-duplication removed | M1, M2, M3, M5, M6, G3, V2; E8, E9, E11 | high
- phenotypes.sql | rewritten: MEASUREMENT linked by 1147165 to the isolate's organism, value 45878594, phenotype read from the antibiotic of the LOINC "[Susceptibility]" test (exact antibiotic table, free-text stems removed); same isolate_id as isolates.sql | M4, M2, M6; E1, E8 | high
- rows/s3_36.sql | concept set desc(443392 Malignant neoplastic disease) minus haematological branches (was desc(438112)); only OBSERVATION History-of + value | H3 (item-20 "No" negates malignant neoplasms in general), H4, H2; E1, E7 | medium-high
- rows/s3_43.sql | only History-of + value; persons with the item-25 explicit No (40481925 + liver value) excluded | H2, H3 (item 26 can add liver codes); E5, E11 | medium-high
- rows/s3_45.sql | only History-of + value; persons with the item-22 explicit No (40481925 + lymphoma value) excluded | H2, H3 (item 21 can add lymphoma codes); E5, E11 | high
- rows/s3_46.sql | only History-of + value; persons with the item-23 explicit No excluded | H2, H3 (item 21 can add leukaemia codes); E5, E11 | high
- rows/s3_60.sql | DRUG_EXPOSURE with visit NULL and start <= index + 365; ATC filter and per-person ED fallback removed | D1, D2, P5, V3; E7, E11 | high
- rows/s3_61.sql | CONDITION_OCCURRENCE with visit NULL and status NULL, excluding the empty-syndrome placeholder (4327875 with NULL source value); concept-set, history and date heuristics removed | L1, P5, S1, G4; E6, E11 | high
- rows/s3_66.sql | previous-infection condition -> FACT_RELATIONSHIP 44818768 -> organism OBSERVATION <- MDRO flag (1147165) with value 9191, condition_start_date < index_date; text matching and episode co-membership removed | L1, M3, M5, P6; E8, E11 | high
- rows/s3_69.sql | colonisation = FACT_RELATIONSHIP 27->27 44818768 to an organism OBSERVATION (1147138) whose concept is not 4259632 | L2, M2; E8, E11 | high
- rows/s3_72.sql | carrier OBSERVATION (FR 27->27 44818768 source, or desc(4280828)) with visit NULL and date in [index-365, index] | L2, P6; E8, E11 | high
- rows/s3_63.sql | OBSERVATION desc(1340204) + value in desc(4214115, 4052413) (Maps to value of Intravenous / Central venous catheter in situ); device, procedure and direct branches removed | H7, N1, V1; E3, E7 | high
- rows/s3_64.sql | OBSERVATION desc(1340204) + value exactly 37204303 (Maps to value of Device in situ); was 37204304 and generic device branches | H7, N1; E1, E7 | high
- rows/s3_65.sql | only History-of (no "longer than") + value; value set desc(4155973, 4004517) + 4322976 (Maps to of Invasive procedure), 4044378 dropped; procedure and direct branches removed | H2, V1; E7 | low-medium
- rows/s3_67.sql | OBSERVATION desc(1340204) + value in desc(36715149) (Maps to value of Urinary catheter in situ); device, procedure and direct branches removed | H7, N1; E1, E7 | high
- rows/s3_68.sql | only History-of + value; 37204304 now accepted under any non-"longer than" attribute (item 73 uses 37204303); procedure and direct branches removed | H2, H7; E7 | medium-low
- rows/s3_70.sql | only History-of + value; desc(4287375) and the H7 values also removed from the surgical set; procedure and direct branches removed | H2, H7; E7 | medium
- rows/s3_74.sql | only History-of + value (the LOINC-answer branch accepted any attribute, including H3 "No" rows) | H2, H3; E3, E5, E7 | medium-high
- rows/s3_75.sql | same as s3_74 for peritoneal dialysis | H2, H3; E3, E5, E7 | medium-high
- rows/s3_77.sql | only History-of + value in desc(4287375, 4122288) or 40492327; device, procedure and direct branches removed | H2, H7, N1; E7 | high
- rows/s3_79.sql | site row = the CONDITION_OCCURRENCE with status 32890; closest specific-site ancestor (priority on ties); no specific match = Unknown; site-8 ancestors added; ED-context and sepsis heuristics removed; site 4 | S1, V1; E10, E7 | high
- rows/s3_80.sql | as s3_79, site 1 | S1; E10, E7 | high
- rows/s3_81.sql | as s3_79, site 12 (fallback for every site row with no specific match, including imputed empty sites) | S1; E10, E11 | medium-high
- rows/s3_82.sql | as s3_79, site 2 | S1; E10, E7 | medium-high
- rows/s3_83.sql | as s3_79, site 3 | S1; E10, E7 | medium-high
- rows/s3_84.sql | as s3_79, site 6 | S1; E10, E7 | medium-high
- rows/s3_85.sql | as s3_79, site 8 | S1; E10, E7 | medium-high
- rows/s3_86.sql | as s3_79, site 9 | S1; E10, E7 | medium
- rows/s3_87.sql | as s3_79, site 5 | S1; E10, E7 | medium-high
- rows/s3_88.sql | as s3_79, site 10 | S1; E10, E7 | medium-high
- rows/s3_89.sql | as s3_79, site 7 | S1; E10, E7 | high
- rows/s3_90.sql | as s3_79, site 11 | S1; E10, E7 | medium

All other files of spec_start (age.sql, charlson.sql, sofa.sql and the remaining rows files) are unchanged; ASSUMPTIONS_REVISED.md, section R8, says why each is kept.
