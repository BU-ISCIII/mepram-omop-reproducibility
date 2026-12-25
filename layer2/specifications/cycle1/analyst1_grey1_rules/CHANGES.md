# CHANGES, revision 3 (after inputs_rules/ETL_basic_rules.md)

Rule IDs (G1 to N1) are those of ETL_basic_rules.md; E1 to E11 are the expert practices; "spec_start G-n" are the sections of spec_start/ASSUMPTIONS.md. Global decisions that changed are in ASSUMPTIONS_REVISED.md (R1 to R8). "desc X" = X and its descendants in concept_ancestor.

Templates used below:
- HIST = OBSERVATION with observation_concept_id in desc 1340204 History of event (in this vocabulary the ancestor of the whole time-qualified family 1340205-1340226: within 1 month 1340216, within 1 year 1340218, ...) and value_as_concept_id in the row's set; then persons that also have an explicit No row (observation_concept_id 40481925 or 4166732 with a value in the same set) are removed. It replaces the spec_start comorbidity/device template (CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and observation-attribute branches; history attributes 1340204/40770405 only). Basis: H2, H3, H7, P5, P7, N1 (DEVICE_EXPOSURE empty), E3, E4, E5, E7; R3, R4.
- SITE = CONDITION_OCCURRENCE with condition_status_concept_id 32890 and concept in the row's set. It replaces the spec_start G2 episode logic and the observation branch. Basis: S1 (only site rows have a status), H1, E7, E10; R2. Widened sets add standard alternatives that no other item 45 answer would use; this matters because Unknown (s3_81) is now the complement.

Changed files (file | what changed | justification | new confidence):
- cohort.sql | index date = start of the 9203 visit, fallbacks dropped; sepsis = ED condition rows (visit not null) without status in desc 132797 Sepsis + 4029281 Sepsis syndrome (exact, not under 132797) minus desc 196236; observation branch dropped; bc_positive = culture MEASUREMENT linked by 1147049 to a SPECIMEN 4001225 with value 9191, whatever its date; culture-concept lists, link graph and episode rule dropped | P2, S1, S2, H1, M1, M6, E7, E9 | high
- age.sql | completed years from the date of birth to the index date only; recorded-age branch and index fallbacks dropped (no age value is loaded) | P1, P2, E7 | high
- isolates.sql | rebuilt on the chain: isolate = blood culture measurement (M6) with 9191, one per eCRF record, isolate_id = measurement_id; organism = OBSERVATION 1147138 on it (4259632 = no organism -> Other bacteria; if V2 gives several targets the best-ranked aetiology is kept); mdro = OBSERVATION 1147165 on the organism with 9191; spec_start G7/G8 alternatives dropped | M1, M2, M3, M6, V2, E8, E9 | high
- phenotypes.sql | phenotype = MEASUREMENT linked by 1147165 to an organism row of an isolate of isolates.sql; spec_start LOINC groups kept plus the 16 explicit "<antibiotic> [Susceptibility]" tests (each under exactly one group); any result except susceptible/intermediate/negative | M4, E8 | high
- rows/s3_06.sql | same computation as age.sql, >= 66; P1 states item 8 Yes is exactly this set | P1, P2, E7 | high
- rows/s3_34.sql | HIST, set desc 201820 unchanged | H2, H3, H4 | high
- rows/s3_35.sql | HIST, set unchanged | H2, H3 | medium
- rows/s3_36.sql | HIST; set narrowed from desc 438112 to desc 443392 Malignant neoplastic disease minus the same haematological sets: the item-20 concept negates "malignant neoplasms in general" (H3 exception) and H4 guarantees a row whose value descends from it; benign/in-situ codes of item 21 no longer count | H2, H3, H4, V2, E11 | medium
- rows/s3_37.sql | HIST, set unchanged | H2, H3 | medium
- rows/s3_38.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_39.sql | HIST; set widened to desc 4063381 Chronic disease of respiratory system (parent of 4186898 and 255573); only item 15 can give respiratory history values | H2, E1 | medium
- rows/s3_40.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_41.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_42.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_43.sql | HIST; minus desc 438112, because liver cancers (item 21 C22: 201519, 4246127, 4001171) descend from 194984 | H2, H3, V2 | medium
- rows/s3_44.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_45.sql | HIST; the No-row exclusion removes lymphoma codes of item 21 in patients with item 22 = No | H2, H3, V2 | high
- rows/s3_46.sql | HIST; same as s3_45 for leukaemia (item 23) | H2, H3, V2 | high
- rows/s3_47.sql | HIST, set unchanged | H2, H3 | medium
- rows/s3_48.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_49.sql | HIST; set widened to desc 439727 HIV infection (contains 4267414 AIDS); only item 24 can give HIV values | H2, H3, E1 | high
- rows/s3_50.sql | HIST, set unchanged | H2, H3 | high
- rows/s3_59.sql | HIST with history concepts desc 1340204 minus desc 1340216 (windows of 1 month or less are item 61); set desc 8715, 4205408 (3019044 and attribute branch dropped); the No-row exclusion is exact because the item 61 No row is loaded only when item 60 is not Yes | P7, H2, H3, E7 | medium
- rows/s3_60.sql | any DRUG_EXPOSURE with visit_occurrence_id NULL and start <= index + 365; ATC filter, history branch and date-based empirical rule dropped (a previous treatment dated on the index date now counts) | D1, D2, P5, V3, E10 | high
- rows/s3_61.sql | any CONDITION_OCCURRENCE with visit NULL and no status, except 4327875 with NULL source value (empty syndrome); concept set and G2 logic dropped | L1, P5, G4, E10 | high
- rows/s3_62.sql | history concept with a window of 1 month or less (desc 1340216) and admission value; date and record-count heuristics dropped (rows are dated on the index date) | P7, H2, H3 | medium
- rows/s3_63.sql | HIST, set unchanged; it holds the H7 values 4214115 (Intravenous catheter in situ) and 4052413 (Central venous catheter in situ) | H7, H3, N1 | high
- rows/s3_64.sql | HIST; set narrowed to 37204303, the 'Maps to value' of 4265443 Device in situ | H7, N1, E7 | high
- rows/s3_65.sql | HIST, set unchanged | H2, H3 | low
- rows/s3_66.sql | previous-infection condition (visit NULL) dated before the index date -> FACT_RELATIONSHIP 19->27 -> organism -> MDRO OBSERVATION 1147165 with 9191; link graph, MDRO concept sets and the 37016308 branch dropped | L1, M2, M3, P5, E8 | high
- rows/s3_67.sql | HIST, set unchanged (contains 36715149, value of Urinary catheter in situ) | H7, H3 | high
- rows/s3_68.sql | HIST, set unchanged | H2, H3 | low
- rows/s3_69.sql | organism OBSERVATION (1147138) of a culture with visit NULL that is not the target of a condition FACT_RELATIONSHIP (19->27, previous infection), concept other than 4259632; carrier concept and link graph dropped | L1, L2, M2, M5, P5 | high
- rows/s3_70.sql | HIST, set unchanged | H2, H3 | medium
- rows/s3_71.sql | HIST, set unchanged | H2, H3, P7 | medium
- rows/s3_72.sql | the colonisation chains of s3_69 (any organism, 4259632 included) dated index - 365 to index | L2, M5, P6 | high
- rows/s3_73.sql | HIST, set unchanged (4145884, value of Prosthetic heart valve in situ, descends from 4145119) | H7, H3 | high
- rows/s3_74.sql | HIST, set unchanged | H2, H3 | medium
- rows/s3_75.sql | HIST, set unchanged | H2, H3 | medium
- rows/s3_76.sql | HIST, set unchanged (4227418) | H7, H3 | high
- rows/s3_77.sql | HIST, set unchanged (4188466) | H2, H3 | medium
- rows/s3_79.sql | SITE, set unchanged | S1 | high
- rows/s3_80.sql | SITE; adds 4170143 Respiratory tract infection (exact; its descendants include ENT) | S1, E1 | high
- rows/s3_81.sql | Unknown = persons whose site rows all fall outside the sets of the 11 other site rows, with condition_source_value not null; replaces exact 432250/432545 | S1, G4, E6, E11 | medium
- rows/s3_82.sql | SITE; adds desc 196152 Peritonitis (not under 4028062); also removes desc 1076394 | S1 | medium
- rows/s3_83.sql | SITE, set unchanged | S1 | medium
- rows/s3_84.sql | SITE, set unchanged | S1 | medium
- rows/s3_85.sql | SITE; adds desc 1076394 Sepsis caused by central venous catheter in situ (under 132797 only) | S1 | medium
- rows/s3_86.sql | SITE; adds desc 4283893 Sinusitis, 4226263 Pharyngitis, 372328 Otitis media (under no infection concept) | S1 | medium
- rows/s3_87.sql | SITE; adds desc 441589 Endocarditis (not under 4028265); also removes desc 1076394 | S1 | medium
- rows/s3_88.sql | SITE, set unchanged | S1 | medium
- rows/s3_89.sql | SITE; adds desc 435785 Meningitis (not under 4028070) | S1 | medium
- rows/s3_90.sql | SITE, set unchanged | S1 | medium

All other files of spec_start (charlson.sql, sofa.sql and rows s3_07, s3_09 to s3_24, s3_26 to s3_32 and s3_54 to s3_57) are unchanged.
