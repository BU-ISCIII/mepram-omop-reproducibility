# CHANGES (revision with inputs_rules/ETL_basic_rules.md and inputs_profile/)

Rule IDs refer to ETL_basic_rules.md, profile entries to inputs_profile/ (achilles_results.csv analysis_id, ext01-ext06), E1-E11 to expert_practice.md. Global decisions that changed are in ASSUMPTIONS_REVISED.md (A1-A9).

| File | What changed | Justification | Confidence |
|---|---|---|---|
| cohort.sql | index_date = start of the 9203 ED visit (observation-period fallback dropped). sepsis = CONDITION in desc(132797) only. bc_positive rebuilt: culture MEASUREMENT with value 9191 whose measurement_event_id (field 1147049) is a SPECIMEN 4001225. The generic link graph, the episode hub and the adaptive visit/date tests are removed (simplification) | P2, P3, S2, H1, M1, M5, M6. achilles 1 and 200/201 (9203: 3855), 400 (132797: 1899), 1822 (3023368 and 3009171 values 9191/9189). ext01 (4001225: 4008 records, 3855 persons), ext02 (3023368 and 3009171 linked to 4001225). E8, E9 | high |
| isolates.sql | Rewritten on the M1-M3 chain: one isolate per positive blood culture MEASUREMENT (isolate_id = measurement_id). Organism = OBSERVATION with field 1147138 pointing to it. MDRO = OBSERVATION 37017134 with value 9191, field 1147165, pointing to the organism. Aetiology rules unchanged. Removed: the episode hub (it rejected true isolates of persons with one organism and a negative blood culture), the history/negation exclusions, and MDRO implied by phenotype | M1, M2, M3, M4, M5, M6, P4, V2. ext02 (organism -> 3023368, flag -> organism), ext04 (the episode links negative blood cultures, urine chains, sites and drugs), achilles 1822. E8, E9, brief section 3 | high |
| phenotypes.sql | Rewritten on the same chain: [Susceptibility] MEASUREMENT with value 45878594, field 1147165, measurement_event_id = the organism observation of an isolate. Same isolate_id as isolates.sql. Phenotype map unchanged | M4. ext02 and achilles 1800/1822: only 45878594, and the tests 3025242, 3009016, 3014271, 3035366, 3022324, 3025361, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628, all in the map | high |
| rows/s3_06.sql | Only OBSERVATION 4010349. Age fallback removed (simplification) | P1 (item 8 Yes is this row, No gives no row, present exactly when age >= 66). achilles 800/822 (4010349: 2457 persons, no value) | high |
| rows/s3_29.sql | CONDITION 4178904 (exact) or desc(37162916). Temperature fallback removed | H1, H5 (item 36 is always a condition row, derived by the ETL when empty). achilles 400: 4178904 (1168) + 435371 (248) + 4337838 Temperature normal (2439) = 3855. The spec_start fallback could add patients with a normal item 36 | high |
| rows/s3_32.sql | CONDITION desc(435371) or 3661548. Temperature fallback removed | As s3_29 | high |
| rows/s3_35.sql | Concept set reduced to desc(4242843) (the concept itself) | H2, H3. achilles 822: 1340204 + 4242843 (948) and 40481925 + 4242843 (2907) = 3855. Item 30 writes 4239314 Primary immune deficiency under 1340204, and it descends from 433740 (vocabulary). E3, E7, E11 | high |
| rows/s3_36.sql | Exact item-20 answers 443392 and 432851 instead of desc(438112, 443392, 432851) minus haematological. Measurement branch dropped | H2, H3 (item 20 No is not loaded when item 21 holds a code), H4 (432851 descends from 443392). achilles 822: item-21 codes (196360, 4311499, 138996, 36769180, ...) are under the same attribute. Dictionary: item 21 = C00-D49. E11 | medium-high |
| rows/s3_43.sql | desc(194984, 4291005) minus desc(438112) | H2. achilles 822: 1340204 + 4246127 Malignant neoplasm of liver (an item-21 value, 23 records) descends from 194984 (vocabulary). E3 | medium-high |
| rows/s3_45.sql | Exact 432571 instead of desc(432571) | H2, H3. achilles 822: 432571 Yes 209 + No 3646 = 3855. Dictionary: item 21 includes C81-C88 lymphoma codes under the same attribute. E11 | high |
| rows/s3_46.sql | Exact 317510 instead of desc(317510) | As s3_45: 317510 Yes 133 + No 3722 = 3855, item 21 includes C91-C95 | high |
| rows/s3_59.sql | Attribute = exactly 1340218 History of event within 1 year, value in the unchanged admission set. Visit branch dropped | H2, P7, P2. achilles 822: item 60 = 1340218 + 8715 (1926), item 61 = 1340216 + 8715 (869). spec_start read only (1340204, 4214956) and found nobody | high |
| rows/s3_60.sql | DRUG_EXPOSURE with visit_occurrence_id NULL and start <= index + 365. ATC filter, empirical-date heuristic and history branch removed (simplification) | D1, D2, P5, V3. ext05 (each antibiotic split into visit TRUE/FALSE), ext06 (ATC source concepts). E10, E11 | high |
| rows/s3_61.sql | CONDITION with visit NULL and status NULL, excluding 4327875 with condition_source_value NULL (empty syndrome) | L1, P5, S1, G4. ext05 (every visit-FALSE condition is a previous-infection concept), achilles 400 (4327875: 64 persons). 4327875 descends from 432250, so spec_start counted it | high |
| rows/s3_62.sql | Attribute = exactly 1340216 History of event within 1 month, value in the admission set. Date/count rule withdrawn | H2, H3, P6, P7. achilles 822 (1340216 + 8715: 869) | high |
| rows/s3_65.sql | History branch only, with attribute desc(1340204). Value set unchanged | H2, H7, N1. achilles 822 (1340216 + 4004517: 502). achilles 600s: the only procedure is 3655896 vasopressors, and DEVICE_EXPOSURE is empty | high |
| rows/s3_66.sql | Rewritten: previous-infection CONDITION (visit NULL, status NULL) dated before the index, FACT_RELATIONSHIP 44818768 to its organism, organism flagged by 37017134 = 9191 | L1, M3, P5. ext03 (19 -> 27 with 44818768), ext02/ext05 (flags on visit-less organisms). E8, rows.csv | high |
| rows/s3_68.sql | History branch only: attribute desc(1340204), value exactly 37204304 | H2. achilles 822 (1340218 + 37204304: 278, No 3577). Descendants of 37204304 include the item-30 transplants and the item-72 valve replacement (vocabulary), so the exact value is used | high |
| rows/s3_69.sql | Carrier OBSERVATION desc(4280828) with FACT_RELATIONSHIP 44818768 to an organism observation other than 4259632 | L2, M2. ext03 (27 4280828 -> 27 organism), achilles 800 (4280828: 227 persons). spec_start counted 4259632 as an organism | high |
| rows/s3_70.sql | History branch only: attribute desc(1340204), value exactly 4301351 | H2. achilles 822 (1340218 + 4301351: 196) | high |
| rows/s3_71.sql | History branch only: attribute desc(1340204), value desc(4138933). ICU-visit branch dropped | H2, P2. achilles 822 (1340218 + 4138933: 181) | high |
| rows/s3_79.sql | CONDITION with status 32890 and concept 81902 | S1. achilles 414 (32890: 3855). ext05 status-32890 rows by concept, 12 concepts summing to 3855 | high |
| rows/s3_80.sql | Status 32890, concept 4028389 | As s3_79 | high |
| rows/s3_81.sql | Status 32890, concept 432250 (S1: empty site loaded as Unknown). Complement branch removed | As s3_79. spec_start put the 31 osteoarticular patients (4193176) here | high |
| rows/s3_82.sql | Status 32890, concept 4028062 | As s3_79 | high |
| rows/s3_83.sql | Status 32890, concept 3655135 | As s3_79 | high |
| rows/s3_84.sql | Status 32890, concept 4029043 | As s3_79 | high |
| rows/s3_85.sql | Status 32890, concept 4181811 | As s3_79 | high |
| rows/s3_86.sql | Status 32890, concept 4181583 | As s3_79 | high |
| rows/s3_87.sql | Status 32890, concept 4028265 | As s3_79 | high |
| rows/s3_88.sql | Status 32890, concept 4193176 | As s3_79. 4193176 is outside every spec_start osteoarticular root (vocabulary), so spec_start returned nobody | high |
| rows/s3_89.sql | Status 32890, concept 4028070 | As s3_79 | high |
| rows/s3_90.sql | Status 32890, concept 4193182 | As s3_79 | high |

All other files of spec_start are unchanged: age.sql, charlson.sql, sofa.sql and rows s3_07, s3_09 to s3_24, s3_26 to s3_28, s3_30, s3_31, s3_34, s3_37 to s3_42, s3_44, s3_47 to s3_50, s3_54 to s3_57, s3_63, s3_64, s3_67 and s3_72 to s3_77. The profile confirms their concepts (see ASSUMPTIONS_REVISED.md, section "Decisions kept").
