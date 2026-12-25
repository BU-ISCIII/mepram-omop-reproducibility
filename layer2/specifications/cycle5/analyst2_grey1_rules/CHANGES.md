# Changes from spec_start (revision with inputs_rules/ETL_basic_rules.md)

Rule IDs (G, P, V, H, S, M, L, D, N) refer to ETL_basic_rules.md; E1 to E11 to expert_practice.md. The global reasons are in ASSUMPTIONS_REVISED.md (B1 to B8). Three query templates are used below:

- T1 (ED finding): CONDITION_OCCURRENCE with `condition_concept_id` in the set, `visit_occurrence_id` not NULL and a condition status other than 32890, union OBSERVATION with `observation_concept_id` in the set and `visit_occurrence_id` not NULL. The `value_as_concept_id` reading, the NEG/hx lists and every MEASUREMENT, LOINC-answer, High/Low and numeric-fallback branch are removed (H1, H3, H5, P5, S1, L1; E3, E5, E7, E10).
- T2 (history item): OBSERVATION with `observation_concept_id` a descendant of 1340204 History of event and `value_as_concept_id` in the set. The CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE branches, the attribute readings and the "value under a non-negation attribute" reading are removed (H2, H3, H7, P7, N1; E4, E5, E7).
- T3 (site of infection): CONDITION_OCCURRENCE with `condition_status_concept_id` 32890 and the concept in the site set. There is no date window, no OBSERVATION branch and no EX exclusion (sepsis, septic shock, bacteraemia, viral hepatitis). The overlap subtractions between sites are kept (S1, H1; E7, E10).

| File | What changed | Justified by | Confidence |
|---|---|---|---|
| cohort.sql | sepsis comes only from CONDITION_OCCURRENCE in the ED visit without the site status (OBSERVATION readings dropped). bc_positive = a culture MEASUREMENT linked by `measurement_event_id` (field 1147049) to a SPECIMEN 4001225 with value 9191 (LOINC list, organism/positive-answer values and date arm dropped). The index date comes from the single ED visit. | S1, S2, H1, P2, P5, L1, M1, M5, M6; E8, E9, E10 | high |
| isolates.sql | Rewritten on the microbiology chain. Isolate = positive blood-culture MEASUREMENT (isolate_id = measurement_id). Organism = `observation_concept_id` of the OBSERVATION linked by field 1147138 (one is kept when V2 gives several). mdro = an OBSERVATION linked to that organism by field 1147165 with value 9191. Organism-as-value logic, positive-only rows, the same-day guard, the link graph and the phenotype fallback are dropped. | M1, M2, M3, M4, M6, V1, V2; E3, E8, E9 | high |
| phenotypes.sql | Phenotype = a MEASUREMENT linked to the isolate's organism OBSERVATION by field 1147165 with value 45878594. The test is the exact "<drug> [Susceptibility]" LOINC test or a descendant of the drug's LOINC hierarchy node; codes 1 to 12 unchanged. isolate_id as in isolates.sql. | M2, M4; E8 | high |
| rows/s3_09.sql | T1; set unchanged (437663 minus 4141062, 4260205, 4328373) | H1, H3, P5, S1, L1 | medium |
| rows/s3_10.sql | T1; set unchanged (312437) | H1, H3, P5, S1, L1 | high |
| rows/s3_11.sql | T1; set unchanged (254761) | H1, H3, P5, S1, L1 | high |
| rows/s3_12.sql | T1; set unchanged (200219 minus renal/loin/flank pain) | H1, H3, P5, S1, L1 | high |
| rows/s3_13.sql | T1; set unchanged (441408) | H1, H3, P5, S1, L1 | high |
| rows/s3_14.sql | T1; set unchanged (197684) | H1, H3, P5, S1, L1 | high |
| rows/s3_15.sql | T1; set unchanged (196523) | H1, H3, P5, S1, L1 | high |
| rows/s3_16.sql | T1; set unchanged (4167250, 4012551, 4152353, 4090433) | H1, H3, P5, S1, L1 | medium |
| rows/s3_17.sql | T1; set unchanged (77074) | H1, H3, P5, S1, L1 | high |
| rows/s3_18.sql | T1; set unchanged (31967) | H1, H3, P5, S1, L1 | high |
| rows/s3_19.sql | T1; set unchanged (4316083 minus 432250) | H1, H3, P5, S1, L1 | medium |
| rows/s3_20.sql | T1; set unchanged (378253) | H1, H3, P5, S1, L1 | high |
| rows/s3_21.sql | T1; set unchanged (4182327) | H1, H3, P5, S1, L1 | medium |
| rows/s3_22.sql | T1; set unchanged (4012368 plus 200843) | H1, H3, P5, S1, L1 | medium |
| rows/s3_23.sql | T1; set unchanged (4077967 plus 4318379, minus 432250) | H1, H3, P5, S1, L1 | low |
| rows/s3_24.sql | T1 plus, in both tables, the source branch: concept_id 0 with source concept 4149860 Tenesmus (non-standard, no Maps to) | H1, H3, P5, S1, V1; E2 | medium |
| rows/s3_26.sql | T1; set unchanged (444070). The fallback is dropped because the ETL derives the flag itself when the item is empty. | H1, H3, H5, P5, S1 | medium |
| rows/s3_27.sql | T1; set unchanged (437390). spec_start counted the H3 "absent" rows (4189457 Clinical finding absent + value 437390) as Yes. | H3, H5, H1, P5 | medium |
| rows/s3_28.sql | T1; set unchanged (317002) | H1, H3, H5, P5, S1 | medium |
| rows/s3_29.sql | T1, plus a MEASUREMENT branch on `measurement_concept_id` only (4141062 is in the Measurement domain); set unchanged | H1, H3, H5, P5, S1 | low |
| rows/s3_30.sql | T1; set unchanged (317376) | H1, H3, H5, P5, S1 | medium |
| rows/s3_31.sql | T1 with 436222 and 4162499 (exact). spec_start counted the H3 rows 4189457 + value 436222 as Yes. | H1, H3, P5 | medium |
| rows/s3_32.sql | T1; set unchanged (435371 plus 3661548) | H1, H3, H5, P5, S1 | medium |
| rows/s3_35.sql | T2; set unchanged. spec_start's non-negation value reading counted H3 rows 4166732 No history of procedure + 4314777 as Yes. | H2, H3; E4, E5 | medium |
| rows/s3_59.sql | T2 with attributes = descendants of 1340204 minus descendants of 1340216 (windows longer than one month, and plain 1340204). Value = descendants of 8715 Hospital admission and 4205408 Inpatient stay, plus 45884746. The admission-as-attribute reading is dropped. | H2, H3 (shared admission value; the window is in the History-of concept), P7 | medium |
| rows/s3_60.sql | DRUG_EXPOSURE with `visit_occurrence_id` NULL (previous treatments) and start date at most index date + 365. ATC filter, index-date exclusion and OBSERVATION branch dropped. | D1, D2, P5, V3; E11 | high |
| rows/s3_61.sql | CONDITION_OCCURRENCE with visit NULL and no site status (previous infections), minus the empty-syndrome rows (4327875 with `condition_source_value` NULL). PI set, date limit and OBSERVATION branches dropped. | L1, P5, S1; E11 | high |
| rows/s3_62.sql | T2 with attributes = descendants of 1340216 History of event within 1 month; value set as s3_59 | H2, H3, P7 | medium |
| rows/s3_63.sql | T2; value = descendants of 4214115, 4052413, 4049832 (the Maps to values of the venous-catheter "in situ" findings). Device concepts and the DEVICE/PROCEDURE branches are dropped; spec_start counted 4166732 "No" rows. | H7, H3, N1 | high |
| rows/s3_64.sql | T2; value = 37204303 Insertion procedure exactly (Maps to value of 4265443 Device in situ). The DEVICE_EXPOSURE branch and values 37204304, 4169265, 4223622 are dropped. | H7, N1 | high |
| rows/s3_66.sql | Previous-infection CONDITION_OCCURRENCE (visit NULL, no status) dated before the index date, linked by FACT_RELATIONSHIP (domain 19 to 27) to an organism OBSERVATION that has an MDRO OBSERVATION (field 1147165) with value 9191. MDRO concept lists, the link graph and the MDRO-infection concepts are dropped. | L1, M3, M5, P5; E8, E11 | high |
| rows/s3_67.sql | T2; value = descendants of 36715149, 4250000, 4023112 (urinary-catheter "in situ" values); spec_start counted 4166732 rows | H7, H3, N1 | high |
| rows/s3_68.sql | T2; value = descendants of 37204304, 40481840, 4287998 Fitting of prosthesis and 4033677, minus the heart-valve values of item 72 (4145119, 4145884, 4160418, 4165384, 4298105, 4102679). The exclusion of the pair 1340204 + 37204304 is dropped (item 73 uses 37204303), as are the PROCEDURE/DEVICE branches. | H2, H7, N1 | low |
| rows/s3_69.sql | Organism OBSERVATION (field 1147138) linked by FACT_RELATIONSHIP 27-27 (44818768/44818866) to the carrier observation, with an organism concept other than 4259632. Carrier/organism-value logic and the link graph are dropped. | L2, M2; E8, E11 | high |
| rows/s3_70.sql | T2; set unchanged except that 4287375 (VP-shunt value, item 71) and 4145119 Heart valve replacement (item 72) are added to the exclusions; PROCEDURE branch dropped | H2, H7 | medium |
| rows/s3_72.sql | Carrier OBSERVATION of the colonisation form (FACT_RELATIONSHIP 27-27 to an organism observation, or visit NULL with no event field) dated from index - 365 to index | L2, P5, M2, M3; E11 | high |
| rows/s3_73.sql | T2; value = descendants of 4145884, 4160418, 4165384, 4298105, 4102679, 42538119 (adds the Maps to values of the valve "in situ" findings); spec_start counted 4166732 rows | H7, H3, N1 | high |
| rows/s3_74.sql | T2; set unchanged; spec_start counted 4166732 rows with 4120120 or 4146536 | H2, H3 | medium |
| rows/s3_75.sql | T2; set unchanged; spec_start counted 4166732 rows with 4324124 or 37156340 | H2, H3 | medium |
| rows/s3_76.sql | T2; set unchanged; spec_start counted 4166732 rows with 4227418 | H7, H3, N1 | high |
| rows/s3_77.sql | T2; value adds 4287375 (Maps to value of Hydrocephalic shunt catheter in situ and Ventricular shunt in situ). The source branch is limited to `observation_concept_id` 0 with source 3586481. | H2, H3, V1; E2 | medium |
| rows/s3_79.sql | T3; set 81902 | S1 | high |
| rows/s3_80.sql | T3; set unchanged | S1 | high |
| rows/s3_81.sql | Persons with a site row (status 32890) outside the eleven site sets and no site row inside them. The complement over all persons is dropped. | S1, G4; E6, E11 | medium |
| rows/s3_82.sql | T3; set unchanged | S1 | medium |
| rows/s3_83.sql | T3; set unchanged | S1 | high |
| rows/s3_84.sql | T3; set unchanged | S1 | high |
| rows/s3_85.sql | T3; set unchanged (EX no longer removes a catheter site coded under Sepsis) | S1 | medium |
| rows/s3_86.sql | T3; set unchanged | S1 | medium |
| rows/s3_87.sql | T3; set unchanged | S1 | high |
| rows/s3_88.sql | T3; set unchanged | S1 | high |
| rows/s3_89.sql | T3; set unchanged | S1 | high |
| rows/s3_90.sql | T3; set unchanged | S1 | medium |

All other files of spec_start are unchanged: age.sql, charlson.sql, sofa.sql, rows/s3_06, s3_07, s3_34, s3_36 to s3_50, s3_54 to s3_57, s3_65 and s3_71, and ASSUMPTIONS.md, RATIONALE_1.md to RATIONALE_3.md and VOCABULARY_LOG.md (amended, not replaced, by ASSUMPTIONS_REVISED.md; for the files changed here, CHANGES.md and ASSUMPTIONS_REVISED.md prevail over their RATIONALE entries).
