# Revised global assumptions (replace ASSUMPTIONS.md where they differ)

New material: inputs_rules/ETL_basic_rules.md (rule IDs) and inputs_profile/ (Achilles analysis_ids and ext01–ext06). The profile was used to see which concepts and field combinations occur and to check structure. It was never used to tune a row to a count.

## R1. Index date (replaces G1 for revised files)
One VISIT_OCCURRENCE per person, visit_concept_id 9203, start = item 2 (P2; achilles 200/201: 3855 persons and 3855 visits, all 9203; 203: one visit concept per person). Fallback: observation_period_start_date + 365 (P3; achilles 105: periods of 365–372 days). The fallback is not expected to fire. The unchanged files keep spec_start's index CTE, which selects the same visit.

## R2. ED episode versus previous events (replaces G2 for revised files)
visit_occurrence_id NULL marks previous infections, colonisations and antibiotics. Everything recorded in the ED, including its explicit "No" rows, carries the ED visit (P5, L1, L2, D1, D2; ext05). Dates are used only where a row definition sets a window (s3_60, s3_66, s3_72).

## R3. History items and negations (refines G5–G7)
- Yes: OBSERVATION with an attribute in desc(1340204) and the item concept as value (H2).
- No: rows 40481925, 4166732, 4189457 and 4168192 with the concept as value (H3). They are never counted: none of these attributes descends from 1340204, whose only children are 1340219 and 1340206 (vocabulary).
- Window attribute per item, read from achilles 822: 1340218 for items 60, 62, 63 and 64; 1340216 for items 61 and 65; 1340204 for comorbidities, devices and dialysis.
- Sepsis and septic shock have no "No" rows (S2).

## R4. Exact values where other items create descendants (refines G4)
- Item 21 cancer types fall under 443392, 438112 and 194984.
- Item 30 causes fall under 433740.
- Procedures of items 30, 65, 68, 70, 71 and 72 fall under 37204303, 37204304 or 4301351 (vocabulary checks; see the table below).
- Hence exact values or explicit subtractions for items 20, 25, 29, 69 and 73.
- For a level whose concept lies outside the item hierarchy, H4 adds an item-concept row. Example: 442793 for diabetes level 2, which is not under 201820.

## R5. Microbiology (replaces G8, G9 and G11 for microbiology)
- Blood culture = MEASUREMENT linked by 1147049 to SPECIMEN 4001225 (M1, M6). Item 95 = value 9191 Yes / 9189 No.
- Organism = OBSERVATION linked by 1147138 to the culture (M2). 4259632 is the no-organism placeholder.
- MDRO = OBSERVATION 37017134 linked by 1147165 to the organism, value 9191 (M3).
- Phenotype = susceptibility MEASUREMENT linked by 1147165 to the organism, value 45878594 (M4), one LOINC test per phenotype (achilles 1800/1822; ext02).
- Previous infections and colonisations join their condition or carrier observation to the organism through FACT_RELATIONSHIP 44818768/44818866 (L1, L2; ext03).
- No text matching remains in revised files. Aetiology keeps the exact organism ids of rows.csv and desc(4166716) (E11), relying on concept fields (G4).

## R6. Site of infection (replaces template S)
CONDITION_OCCURRENCE with condition_status_concept_id 32890. These are the only conditions with a status, one per person, on the index date (S1; achilles 414; ext05, where the 12 concepts sum to 3855 persons). Exact concepts, because the site concepts nest: 4028062 contains 3655135, and 432250 contains every other site.

## R7. Sepsis (refines G3)
CONDITION_OCCURRENCE 132797 (S2; achilles 400).

## R8. Source values
Used only where a rule makes them structural: the empty previous-infection syndrome (L1: 4327875 with NULL source value) and tenesmus (V1: concept 0 with source concept 4149860, achilles 425; unchanged s3_24 already uses it). They are not used for the site: S1 loads an empty site as Unknown with the same concept, so s3_81 follows the concept (confidence medium).

## Vocabulary checks added in this revision
- 4265443 Device in situ: 'Maps to' 1340204, 'Maps to value' 37204303.
- 4208026 Urinary catheter in situ → 36715149; 42539099 → 4145884; 42709970 → 4227418; 45763675 → 4188466.
- 4214115 and 4227418 descend from 37204303.
- 4145884, 4120445 and 4208341 descend from 37204304. 4145884, 4188466, 4004517 and 4208341 descend from 4301351.
- 4246127 → 4130518 → 4119466 → 4104000 → 194984.
- 432851 is a child of 443392.
- 442793 has parent 4274025 (Disease) only, so it is not under 201820.
- 4239314 is a child of 433740.
- 4012551 Renal angle pain is a child of 4167250 and of 194133.
- 4328373 descends from 437663.
- 4120120 and 4324124 are children of 4032243.
- 3023368 and 3009171: 'Has system' 1029919, 'Has method' 1028950.

## Kept (unchanged files; the new material confirms them)
- **Symptoms s3_09–s3_24 (H1; achilles 400/800/425).** The instance concepts lie inside spec_start's sets: 437663, 312437, 254761, 200219, 441408, 197684, 196523, 4012551 (under 4167250, removed from s3_12 and kept in s3_16), 77074, 31967, 4316083, 378253, 4182327, 4012368 (OBSERVATION), 4077967, and tenesmus (concept 0 with source concept 4149860). PUO (4328373, under 437663) is removed from s3_09. The extra OBSERVATION branches find no rows in this instance, so the results equal the single-branch representation.
- **Signs s3_26–s3_32 (H3, H5).** Abnormal findings are conditions 444070, 437390, 317002, 4178904 (exact in s3_29, so the symptom 437663 is not caught), 317376 and 435371; s3_31 uses OBSERVATION 436222. None of the normal findings (4297303, 4049362, 4065875, 4337838) or the 4189457 rows is caught.
- **Comorbidities s3_34, s3_37–s3_42, s3_44–s3_50 (H2, H3).** History values 201820, 46271022, 319835, 255573, 381316, 321052, 4182210, 4329847, 432571, 317510, 255334, 4027663, 4267414 and 374022 are inside the spec_start sets. "No history" rows are excluded. No other item's value falls in these sets in the profile.
- **Risk factors kept:**
  - s3_59: 1340218+8715.
  - s3_62: 1340216+8715.
  - s3_63: 1340204+4214115.
  - s3_65: 1340216+4004517.
  - s3_68: 1340218+37204304. Valve procedures are removed, and 4120445 only occurs with 1340204.
  - s3_70: 1340218+4301351. Its removals cover 4004517, 4145884, 4188466, 4208341, 4120445, 4214115, 4227418, 4120120 and 4324124.
  - s3_71: 1340218+4138933.
  - s3_72: carrier rows on the colonisation date (L2).
  - s3_73: 4145884, under 4145119.
  - s3_74: 4120120. 4032243 is an exact member, so 4324124 is not caught.
  - s3_75: 4324124. s3_76: 4227418. s3_77: 4188466.
- **Scores, age and sex.** Scores (H6; achilles 1815): Charlson 42538860, SOFA 1616852 and qSOFA 1616732, as value_as_number with unit 44777566. Age and s3_06: from the date of birth at the index date (P1, N1; item 8 is Yes exactly when age ≥ 66). s3_07: 8507.
