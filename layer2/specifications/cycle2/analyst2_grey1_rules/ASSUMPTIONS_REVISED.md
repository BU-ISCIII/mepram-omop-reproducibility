# Global decisions revised with ETL_basic_rules.md

These sections replace the matching parts of spec_start/ASSUMPTIONS.md (G1-G13) for the files listed in CHANGES.md. Where a RATIONALE entry of spec_start conflicts with CHANGES.md or with this file for a changed file, this file wins. Unchanged files keep their spec_start logic; R8 explains why each one still gives the intended result under the rules.

## R1. Index date (replaces G1)
P2: exactly one VISIT_OCCURRENCE per person, 9203, visit_start_date = item 2. That date is index_date. The fallback (observation_period_start_date + 365, P3) only keeps every person in cohort.sql. The unchanged files compute the earliest visit under desc(9203, 262); under P2 that is the same date.

## R2. Current episode and previous events (replaces G2)
P5, M5, L1, L2, D1: previous infections, colonisations and antibiotic treatments, and their microbiology chains, have visit_occurrence_id NULL. Everything recorded in the ED carries the ED visit. Changed files use visit NULL as the marker of a previous event. The spec_start heuristics (dates, per-person fallback) are no longer used (E7).

## R3. Where each kind of item is (replaces G5 for changed files)
- ED findings (symptoms, sign categories, sepsis): CONDITION_OCCURRENCE, or OBSERVATION with the concept as attribute when the concept is in the Observation domain (H1, H5, S2).
- Site of infection: the only CONDITION_OCCURRENCE rows with condition_status_concept_id 32890 (S1).
- Past history (comorbidities, causes of immunosuppression, MDRO risk factors, devices): OBSERVATION with a History-of concept (desc(1340204)) as attribute and the condition, procedure or contact as value (H2, H7, P7). PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE (N1) and "concept as attribute" branches were removed from the changed history rows (E7).
- Scores: MEASUREMENT, value_as_number (H6).
- Microbiology: R5. Antimicrobials: DRUG_EXPOSURE per RxNorm ingredient (V3); visit NULL = previous (D1), ED visit = empirical (D2).

## R4. Negations (replaces G6 for changed files)
- H3 "No" rows put 40481925, 4166732, 4189457 or 4168192 in observation_concept_id, with the concept as value. Vocabulary check: none of them descends from 1340204 (40481925 is under 4189457; 4166732 is under 4168192). A value counts only under a positive History-of attribute.
- s3_74 and s3_75 accepted LOINC answers under any attribute, so they could count H3 "No" rows; that gap is closed.
- Some items can be asserted by another item: item 21 (cancer type) for s3_45/s3_46, item 26 (liver disease type) for s3_43. There, persons with the item's own explicit No row (40481925 + value in the set) are excluded (H3, E5, E11).
- This exclusion is not applied to s3_35, because item 30 is a checkbox and the rules do not say how unchecked boxes are loaded. It is not needed for s3_36: the H3 exception drops the item-20 No row whenever item 21 holds a code.
- S2: sepsis or septic shock answered No gives no row. M3: MDRO No is value 9189.

## R5. Microbiology (replaces G8, G9 and the MDRO/phenotype parts of G11)
- A blood culture is the culture MEASUREMENT with meas_event_field_concept_id 1147049 whose SPECIMEN has specimen_concept_id 4001225 (M1, M6). It is not identified from the test concept, from measurement_source_concept_id or from the date (M6, E6, E9).
- One isolate = one such MEASUREMENT with value_as_concept_id 9191 (item 95 Yes; G3, M2: one record per organism). isolate_id = measurement_id.
- Organism: the OBSERVATION with obs_event_field_concept_id 1147138 pointing to the culture (M2). 4259632 = no organism, giving Other bacteria; no organism row gives organism 0.
- V2: when one code has several 'Maps to' targets, one aetiology is chosen in this order: named species, Enterobacterales, other.
- Aetiology uses the exact ids 4011683, 4209452, 4149419, 4198675, 4321152 (concept_code = the SNOMED codes of rows.csv), then desc(4166716 Enterobacterales, code 417937002), then Other bacteria (E11).
- MDRO: an OBSERVATION with obs_event_field_concept_id 1147165 pointing to the organism, with value 9191 (M3). It is identified by this structure, not by its concept, which the rules do not give.
- Phenotypes: a MEASUREMENT with meas_event_field_concept_id 1147165 pointing to the organism, with value 45878594 (M4). The phenotype is read from the antibiotic of the LOINC "<antibiotic> [Susceptibility]" test:
  - 1: ampicillin 3009403, penicillin 3025242, penicillin G 3024831, penicillin V 3025125
  - 2: methicillin 3009016, oxacillin 3004705, cloxacillin 3012622
  - 3: vancomycin 3014271
  - 4: amoxicillin+clavulanate 3035366
  - 5: piperacillin+tazobactam 3022324
  - 6: ceftriaxone 3025361, cefotaxime 3027141
  - 7: cefepime 3006072
  - 8: ceftazidime 3024521
  - 9: ciprofloxacin 3023143
  - 10: meropenem 3009196
  - 11: ceftolozane+tazobactam 43533627
  - 12: ceftazidime+avibactam 43533628

  The match is on the antibiotic part of the LOINC name, so method-specific variants are also caught. It cannot catch anything else, because only phenotype rows have this structure.
- Previous infections: CONDITION_OCCURRENCE (visit NULL, status NULL), linked by FACT_RELATIONSHIP 19->27 44818768 to the organism observation (L1).
- Previous colonisations: FACT_RELATIONSHIP 27->27 44818768 from the carrier observation to the organism observation (L2). No other 27->27 44818768 link exists in the rules.
- EPISODE/EPISODE_EVENT are not needed (P4).

## R6. Time windows (updates G7)
- Items 60 and 61 differ only by their History-of concept (H2, and the H3 exception for item 61). s3_59 and s3_62 are kept as they were.
- Repeatable forms use their own dates (P6, M5):
  - s3_60: drug_exposure_start_date <= index + 365.
  - s3_66: condition_start_date < index.
  - s3_72: carrier observation_date in [index - 365, index].
  - s3_61 and s3_69: no date limit.

## R7. Derived and imputed values
- P1: item 8 Yes is exactly age >= 66 derived from the date of birth. s3_06 and age.sql (date-of-birth route) are therefore exact. Item 4 is not loaded (N1), so their recorded-age branch never matches; it is kept because it is harmless.
- H5: the ETL derives sign categories from the measured values when the categorical item is empty, and G2 says no type concept flags this. These rows cannot be told apart, so s3_26-s3_32 may count patients whose item was empty. Accepted risk.
- S1: an empty site is loaded as Unknown with the same concept. s3_81 counts it, consistent with "each patient has one site of infection" in rows.csv.
- L1: an empty syndrome is loaded as 4327875 with NULL source value. s3_61 excludes it (item 75 must be filled). s3_66 keeps it, because that row needs item 79 only.
- D1: the end-date imputation is not used by any row. P4: the episode dates are not used.

## R8. Files reviewed and kept (rule 2)
- age.sql, s3_06: R7 (P1). s3_07: P1 (8507).
- Symptoms s3_09-s3_24 (H1, P5):
  - The condition and attribute branches find the H1 rows.
  - The history-value branch cannot match: the H2 values are not in the symptom sets.
  - Vocabulary checks: 37162916 Hyperthermia is not in desc(437663); 317376 and 437390 are not in desc(312437); SSTI site concepts (201093, 4320030, 4029043, 435613) are not in desc(4316083); 4027663 Peptic ulcer is not in desc(4077967).
  - s3_24 already reads the source-concept field (V1).
- Signs s3_26-s3_32 (H5, H3):
  - The condition branch finds the abnormal finding.
  - The normal findings and the 4189457 rows fall outside the sets.
  - The vital-sign interpretation branch is dead: H5 measured values carry value_as_number.
- Comorbidities s3_34, s3_35, s3_37-s3_42, s3_44, s3_47-s3_50 (H2, H3, H4):
  - The value-under-History-of branch finds every Yes, including H4 levels.
  - The negation attributes are not in att.
  - No ED or previous-infection condition lies in these sets.
- charlson.sql, sofa.sql, s3_54-s3_57 (H6): MEASUREMENT branch with verified standard ids 42538860, 715970; 1616852, 36684937, 1616328; 1616732, 506600.
- s3_59, s3_62 (H2, P7): the direct branches are dead, the history branches are correct. s3_71: 4138933 is not in desc(8715).
- s3_73 (H7): 42539099 Prosthetic heart valve in situ maps to value 4145884, which is in desc(4145119).
- s3_76 (H7): 42709970 Nasogastric tube in situ maps to value 4227418, which is in the set.

## R9. Per-file notes for changed files (main risk)
- cohort / isolates / phenotypes: a blood culture with item 95 empty has no 9191 value and is not counted, as the brief requires. For phenotype 1, 2 or 6, the ETL may use a test outside the antibiotic table (for example cefoxitin); not covered.
- s3_36: a patient with item 20 = 0 and a solid item-21 code is counted (the H3 exception removes the No row).
- s3_63 / s3_67 / s3_64: these assume the "<device> in situ" findings found in R10. If the venous-catheter finding is a third variant, it is missed.
- s3_65: the concept for "ambulatory invasive procedures" is unknown. Covered: Outpatient procedure, Ambulatory surgery, and Invasive procedure (which maps to 4322976).
- s3_68 / s3_70: the concept for "prosthetic surgery" is unknown. If it lies outside set P and under 4301351, s3_70 over-counts and s3_68 misses.
- Sites: the classification still relies on closest ancestor plus priority among the 11 specific sites. A specific-site concept outside every ancestor falls into Unknown.

## R10. Vocabulary addendum (grep on concept.tsv, concept_relationship.tsv, concept_ancestor_direct.tsv)
- Structural ids confirmed: 9203, 32809, 32890, 32533, 1147049, 1147138, 1147165, 44818768, 44818866, 9191, 9189, 45878594, 4259632, 3024461, 4001225, 4046280, 4048506, 4327875, 44777566, 1340204, 1340218, 1340216, 1340206, 40481925, 4166732, 4189457, 4168192.
- Device findings and their 'Maps to' 1340204 + 'Maps to value':
  - 4265443 Device in situ -> 37204303 Insertion procedure
  - 4208026 Urinary catheter in situ -> 36715149 (its descendants include 4257824, 4250000, 4076762, 4023112)
  - 40491445 Intravenous catheter in situ -> 4214115
  - 40486191 Central venous catheter in situ -> 4052413 (not under 4214115; under 37204303)
  - 42872380, 4231223, 4234785 -> 4322380, 40482732, 42709988 (all under 4214115)
  - 42709970 Nasogastric tube in situ -> 4227418
  - 42539099 Prosthetic heart valve in situ -> 4145884 (under 4145119 and 4301351)
  - 45763675 Ventriculoperitoneal shunt in situ -> 4188466; 44783516 Ventricular shunt in situ -> 4287375 (an ancestor of 4188466, under 4301351)
  - 36717232 Prosthesis in situ -> 37204304
- Procedure checks:
  - 40573496 Invasive procedure (non-standard) maps to 4322976 Procedure. spec_start's 4044378 is a qualifier value and was dropped.
  - 37204303, 36715149, 4052413, 4214115 and 4227418 are not under 4301351.
- Sites:
  - 42537216 Catheter related bloodstream infection has parents 4028265, 4181811 and 4331670; the tie is broken by priority, giving site 8. Added as site-8 ancestors: 42537216, 42537043 (CLABSI), 4149606, 1076394.
  - 132736, 4331670, 132797, 4327875, 4328373 and 4018050 lie under no specific-site ancestor, so they fall into Unknown.
- Neoplasms: 443392 Malignant neoplastic disease. 437233 Multiple myeloma is under 443392 but not under 432571 or 317510.
- Carrier: 4280828 Carrier of infectious organism (parent 4106092).
