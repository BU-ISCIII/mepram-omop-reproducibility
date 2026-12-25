# CHANGES: revision of spec_start with ETL_basic_rules.md

Rule IDs are those of `inputs_rules/ETL_basic_rules.md`; E1-E11 are the expert practices. Templates used below (concept sets are unchanged unless the line says otherwise):
- **T-SYM** (ED symptoms): CONDITION_OCCURRENCE with the set in `condition_concept_id`, `visit_occurrence_id` not null and `condition_status_concept_id` null, plus OBSERVATION with the set in `observation_concept_id` and the ED visit (Observation-domain concepts). History-of/PRESENT value branch and negation lists removed. Basis: H1, P5, P6 (onset dates, so no date filter), S1 (site rows are the only ones with a status), L1 (previous infections have no visit), H2/E3 (History-of values are past history: item-21 skin cancers 139750, 141232, 138996, 4031756, 138102 lie under Skin lesion 4316083), E7.
- **T-SIGN** (categorical signs): CONDITION_OCCURRENCE only, ED visit, status null, `condition_source_value` not null. MEASUREMENT High/Low and OBSERVATION branches removed. Basis: H5 (sign = condition, vital sign = numeric MEASUREMENT; signs derived from thresholds when the item is empty), G4 (empty source values are NULL; G2: type concepts do not flag derivations), H3, E11. The source-value filter cannot remove a recorded answer (G4: recorded rows hold the answer code or variable name), so it can only help.
- **T-HIST** (past history): OBSERVATION with `observation_concept_id` between 1340204 and 1340226 (History of event family, verified) and the set in `value_as_concept_id`. CONDITION_OCCURRENCE, observation-concept and PRESENT-attribute branches removed. Basis: H2, H3 (negations use 40481925/4166732, never this family), H4 (item concept with descendants finds every level, e.g. 442793 Complication due to DM is not under 201820 and gets an item row), E3, E4, E7.
- **T-SITE**: CONDITION_OCCURRENCE with `condition_status_concept_id` = 32890; date window and OBSERVATION branches removed. Basis: S1, E10, E7.

| File | What changed | Justification | Conf |
|---|---|---|---|
| cohort.sql | Sepsis: condition only, ED visit, status null (OBSERVATION branches and puerperal-sepsis subtraction removed; septic shock still subtracted). bc_positive: MEASUREMENT value 9191 linked by meas_event_field 1147049/1147822 to a SPECIMEN << 4001225; no date limit, no test-name list, no FACT_RELATIONSHIP | S1, S2, H1, P5, L1 (1076394 "Sepsis caused by CVC in situ" lies under 132797), M1, M6, P6, BRIEF §3 "whatever its date", E8, E9 | high |
| isolates.sql | Rewritten: isolate = positive blood-culture measurement (same CTE as cohort); organism = linked OBSERVATION (obs_event_field 1147138/1147729), one per culture by rank (named species > Enterobacterales > other > 4259632/0); MDRO = linked flag (1147165/1147762) with value 9191; isolate_id = measurement_id; flag-organism and MDR-concept logic removed | M1, M2, M3, M6, V2 (several 'Maps to' give several organism rows: count the culture), BRIEF §3, E8, E9, E11 | high |
| phenotypes.sql | Rewritten: MEASUREMENT value 45878594 linked to the isolate's organism observation (meas_event_field 1147165/1147762); map = the 16 LOINC "<drug> [Susceptibility]" tests plus their LOINC hierarchy/group ancestors (each test verified under its own pair only); SNOMED resistant-organism concepts and 2-hop search removed | M4, M2, E8, E7 | high |
| rows/s3_09.sql | T-SYM; set also excludes << 4260205 Hyperpyrexia (moved to s3_29) | as T-SYM; V1 (deprecated "Hyperthermia" 248452006 maps to 4260205, a sign target under Fever) | high |
| rows/s3_10.sql | T-SYM | T-SYM | high |
| rows/s3_11.sql | T-SYM | T-SYM | high |
| rows/s3_12.sql | T-SYM | T-SYM | medium |
| rows/s3_13.sql | T-SYM | T-SYM | high |
| rows/s3_14.sql | T-SYM | T-SYM | high |
| rows/s3_15.sql | T-SYM | T-SYM | high |
| rows/s3_16.sql | T-SYM | T-SYM | medium |
| rows/s3_17.sql | T-SYM | T-SYM | high |
| rows/s3_18.sql | T-SYM | T-SYM | high |
| rows/s3_19.sql | T-SYM | T-SYM; removes item-21 skin cancers counted through History-of values | medium |
| rows/s3_20.sql | T-SYM | T-SYM | high |
| rows/s3_21.sql | T-SYM | T-SYM | medium |
| rows/s3_22.sql | T-SYM | T-SYM (4012368 is Observation domain, H1) | medium |
| rows/s3_23.sql | T-SYM | T-SYM | medium |
| rows/s3_24.sql | T-SYM keeping source concept 4149860 | T-SYM; V1/E2 (deprecated, no 'Maps to': concept 0 + source) | medium |
| rows/s3_26.sql | T-SIGN | T-SIGN | medium |
| rows/s3_27.sql | T-SIGN | T-SIGN; absent = 4189457 + value (H3), not read | medium |
| rows/s3_28.sql | T-SIGN | T-SIGN | medium |
| rows/s3_29.sql | T-SIGN; set adds << 4260205 Hyperpyrexia | T-SIGN; V1 (248452006 Hyperthermia → 4260205) | medium |
| rows/s3_30.sql | T-SIGN | T-SIGN | medium |
| rows/s3_32.sql | T-SIGN | T-SIGN | medium |
| rows/s3_34.sql | T-HIST | T-HIST | high |
| rows/s3_35.sql | T-HIST | T-HIST | medium |
| rows/s3_36.sql | T-HIST; subtraction adds << 4003834 (C88 target, under 443392, outside the haematological subtrees) | T-HIST; V2, H3 (item 21 may hold a code when item 20 = No) | medium |
| rows/s3_37.sql | T-HIST | T-HIST | high |
| rows/s3_38.sql | T-HIST | T-HIST | high |
| rows/s3_39.sql | T-HIST | T-HIST | medium |
| rows/s3_40.sql | T-HIST | T-HIST | high |
| rows/s3_41.sql | T-HIST | T-HIST | high |
| rows/s3_42.sql | T-HIST | T-HIST | high |
| rows/s3_43.sql | T-HIST | T-HIST | medium |
| rows/s3_44.sql | T-HIST | T-HIST | high |
| rows/s3_45.sql | T-HIST | T-HIST | high |
| rows/s3_46.sql | T-HIST | T-HIST | high |
| rows/s3_47.sql | T-HIST | T-HIST; removes a false path: Peritonitis 196152 (site/previous infection) lies under 253549 | medium |
| rows/s3_48.sql | T-HIST | T-HIST | high |
| rows/s3_49.sql | T-HIST | T-HIST | high |
| rows/s3_50.sql | T-HIST | T-HIST | medium |
| rows/s3_59.sql | Value branch only, attributes 1340204/1340218/1340226/1340222/1340220; ADM adds << 4214577 Inpatient care; observation-concept branch removed | P7 (admission only as value), H2, H3 (window carried by the History-of concept; ≤1-month windows belong to item 61), E7 | medium |
| rows/s3_60.sql | DRUG_EXPOSURE with visit null and start ≤ index + 365; ATC filter, index-date exclusion and OBSERVATION branch removed | D1, D2, P5, V3, ROWS | high |
| rows/s3_61.sql | Condition with visit null, status null, condition_source_value not null; no date restriction, no concept set | L1 (empty syndrome = 4327875 with NULL source value), P5, ROWS (no date restriction) | high |
| rows/s3_62.sql | ≤1-month windows + ADM (adds 4214577); source-concept branch removed | P7, H2, H3, V1 (765465 → 1340216 + 4205408) | medium |
| rows/s3_63.sql | 1340204 + value << {4214115, 4052413}; other branches removed | H7 (Intravenous catheter in situ 40491445 → 4214115; CVC in situ 40486191 → 4052413, not under 4214115), N1 | high |
| rows/s3_64.sql | 1340204 + value = 37204303 only | H7 (Device in situ 4265443 → 37204303; exact, because 37204303 subsumes the other insertion values), N1 | high |
| rows/s3_65.sql | (a) ≤1-month window with a value outside admission/ICU concepts, or (b) 1340204 + INV; PROCEDURE_OCCURRENCE and source branches removed | H2, H3 (items 61 and 65 are the only "< last month" items), P7, E7 | medium |
| rows/s3_66.sql | Rewritten: previous-infection condition (visit null, status null) dated before index → FACT_RELATIONSHIP 19↔27 (44818768/44818866) → organism → MDRO flag (1147165/1147762) value 9191 | L1, M3, M5, ROWS, E8 | high |
| rows/s3_67.sql | 1340204 + << 36715149 | H7 (Urinary catheter in situ 4208026 → 36715149, containing 4250000, 4076762, 4023112), N1 | high |
| rows/s3_68.sql | Attributes 1340204 (value ≠ 37204304) + windows 1340218/1340226/1340222/1340220 (≤1-month dropped); DEVP extended (4165384, 4298105, 4287375, 4052413, 4146536, 4300185, 37204303); PROCEDURE_OCCURRENCE removed | H2, H3, H7; 4300185 Transplantation to recipient (and 4058858 H/O organ recipient → 37204304) may encode item 30; 4188466 VP shunt under 4287375 | low |
| rows/s3_69.sql | Rewritten: carrier observation (visit null) linked by FACT_RELATIONSHIP 27↔27 (44818768/44818866) to an organism observation (1147138/1147729) whose concept ≠ 4259632 | L2, M2 (no organism = 4259632), ROWS (item 85 filled, no date restriction) | high |
| rows/s3_70.sql | Attributes 1340204 + windows >1 month ≤1 year; DEVP extended as s3_68; PROCEDURE_OCCURRENCE removed | H2, H3, H7; 4188466 VP shunt lies under 4301351 but not under 4003037 | medium |
| rows/s3_71.sql | Value branch only; observation-concept and PROCEDURE_OCCURRENCE branches removed | H2, P7 (by analogy), E7 | medium |
| rows/s3_72.sql | Carrier observation as in s3_69 (no organism condition), dated index − 365 to index | L2, ROWS | high |
| rows/s3_73.sql | 1340204 + << {4145884, 4165384, 4298105} | H7 (Prosthetic heart valve in situ 42539099 → 4145884; other valve in-situ findings → 4165384, 4298105, 44783274 ⊂ 4145884), N1 | high |
| rows/s3_74.sql | T-HIST with << {4120120, 40480136} ∪ {4019967, 4146536} | H2 (item 66 is not an H7 device), N1 | medium |
| rows/s3_75.sql | T-HIST with << {4324124, 40482357} | H2, N1 | medium |
| rows/s3_76.sql | 1340204 + << 4227418 | H7 (Nasogastric tube in situ 42709970 → 4227418), N1 | high |
| rows/s3_77.sql | T-HIST with << {4287375, 4003037, 40492327} (adds 4287375) | H2; VP shunt in situ 45763675 → 4188466 Ventriculoperitoneal shunt, under 4287375 and not under 4003037 (missed by spec_start) | medium |
| rows/s3_79.sql | T-SITE | S1 | medium |
| rows/s3_80.sql | T-SITE | S1 | medium |
| rows/s3_81.sql | Persons with a status-32890 row with non-null source value and no status-32890 row in the 11 site sets | S1 (empty site imputed as Unknown), G4, ROWS (item 45 = 12) | medium |
| rows/s3_82.sql | T-SITE | S1 | medium |
| rows/s3_83.sql | T-SITE | S1 | medium |
| rows/s3_84.sql | T-SITE | S1 | medium |
| rows/s3_85.sql | T-SITE | S1 | medium |
| rows/s3_86.sql | T-SITE | S1 | medium |
| rows/s3_87.sql | T-SITE | S1 | medium |
| rows/s3_88.sql | T-SITE | S1 | medium |
| rows/s3_89.sql | T-SITE | S1 | medium |
| rows/s3_90.sql | T-SITE | S1 | medium |

All other files (age.sql, charlson.sql, sofa.sql, rows/s3_06.sql, s3_07.sql, s3_31.sql, s3_54.sql, s3_55.sql, s3_56.sql, s3_57.sql) are unchanged from spec_start.
