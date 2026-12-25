# ASSUMPTIONS_REVISED.md

This file replaces, for the files changed in this revision, sections G3, G5, G7 and G8 of `ASSUMPTIONS.md` and parts of G2 and G6. The unchanged files still follow `ASSUMPTIONS.md`. R8 says why each unchanged file was kept. Rule IDs refer to `inputs_rules/ETL_basic_rules.md`, profile entries to `inputs_profile/`, and E1-E11 to `expert_practice.md`.

## R1. Population and index date (unchanged)
P2 says there is one VISIT_OCCURRENCE 9203 per person, starting on item 2. Achilles 200 and 201 show 9203 for 3855 persons, which equals achilles 1, the number of persons. The `idx` CTE of spec_start therefore always returns the ED visit date, and its fallbacks never fire.

## R2. Where answers are (replaces G3 for the changed files)
- Findings present in the ED, sepsis, septic shock and the sign categories are CONDITION_OCCURRENCE rows (H1, H5, S2). Absence is a "normal" condition (H5) or 4189457 as attribute (H3); sepsis No gives no row (S2).
- Past history items answered Yes are OBSERVATION rows with an attribute of the History-of family 1340204-1340226 (all 23 ids checked in concept.tsv) and the item concept as value (H2, H7). The changed files accept the whole family because H2 leaves the time qualifier to the mapping table.
- Explicit No answers use 40481925, 4166732, 4189457 or 4168192 as attribute (H3). These attributes belong to no set. Achilles 822 shows, for each Yes/No item, its Yes rows plus its No rows summing to 3855. This identifies the concept of every item (R7).
- Site of infection: the only conditions with a status, 32890 (S1). Achilles 414 shows 3855 records with 32890, and ext05 shows 12 concepts that partition the 3855 persons. Each site row matches one exact concept within the status-32890 rows. Descendants are not used because the 12 concepts are nested: 432250 subsumes all of them, 4028062 subsumes 3655135 and 4311853, and 4193988 subsumes 4193182.
- Open-code items (21 cancer type, 26 liver disease type) are written as History-of rows with their mapped concept (V2) and fall inside the hierarchies of items 20, 22, 23 and 25. For those rows the exact item concept is used (s3_36, s3_45, s3_46), and persons with the item's own No row are excluded (s3_43, s3_45, s3_46). This is E5 applied to the H3 negation rows.

## R3. Negations
H3 lists the only negation forms. No changed file counts a row because a concept is in `value_as_concept_id` under a negation attribute. Sepsis No and septic shock No give no row (S2). The MDRO flag No is 37017134 with value 9189 and is never counted (M3).

## R4. Time windows (replaces G5 for the changed files)
- Blood cultures: no window (brief §3; P6 says some ED cultures are dated earlier than the day before admission).
- Sites: no date. The status 32890 separates the presenting episode from previous infections (S1, L1).
- s3_60: start no later than index + 365 days (rows.csv; D1 says the start date is item 88).
- s3_61 and s3_69: no date (rows.csv).
- s3_66: condition date strictly before the index date (L1 dates the condition on item 74).
- s3_72: carrier observation dated from index - 365 to index (L2 dates it on item 81).

## R5. Microbiology (replaces G7 and G8)
- Blood culture: a MEASUREMENT with `meas_event_field_concept_id` 1147049 whose `measurement_event_id` is a SPECIMEN with `specimen_concept_id` 4001225 (M1, M6; ext01 and ext02). Item 95 Yes is `value_as_concept_id` 9191 (M1). One isolate per such measurement (M2: one organism per eCRF record).
- Organism: the OBSERVATION with `obs_event_field_concept_id` 1147138 and `observation_event_id` = measurement_id; the organism is in `observation_concept_id` (M2). 4259632 means no organism was recorded.
- MDRO: an OBSERVATION 37017134 with value 9191 whose `observation_event_id` is the organism observation_id, through 1147165 (M3).
- Phenotype: a MEASUREMENT of the susceptibility test with value 45878594 linked to the organism observation through 1147165 (M4).
- Links are followed only through these event fields and through FACT_RELATIONSHIP (L1, L2). Dates and persons are never used to link rows (E8).
- Aetiology uses the exact SNOMED concepts of rows.csv. Other Enterobacterales is desc(4166716 = 417937002), as checked in R8. Fungi and viruses fall into "Other bacteria" (rows.csv s4_08).

## R6. Previous events (P5)
- Previous infections are conditions with visit NULL and status NULL (L1); an empty syndrome is 4327875 with source value NULL.
- Previous colonisations are carrier observations 4280828 with visit NULL (L2).
- Previous antibiotics are DRUG_EXPOSURE rows with visit NULL (D1). The empirical treatment carries the ED visit (D2).
- Organisms are reached from the condition or the carrier by FACT_RELATIONSHIP 44818768, or its reverse 44818866 (ext03).

## R7. Item concepts shown by the profile (achilles 822 records, Yes / No)
| Item | Concept (Yes), attribute | Yes / No records |
|---|---|---|
| 10 | 4329847 under 1340204 | 259 / 3596 |
| 11 | 319835 | 666 / 3189 |
| 12 | 321052 | 409 / 3446 |
| 13 | 381316 (under 381591) | 414 / 3441 |
| 14 | 4182210 | 362 / 3493 |
| 15 | 255573 | 634 / 3221 |
| 16 | 4027663 | 58 / 3797 |
| 17 | 255334 | 109 / 3746 |
| 18 | 374022 | 36 / 3819 |
| 19 | 46271022 | 780 / 3075 |
| 20 | 443392 (level 2), 432851 (level 3) | 583, 289 / 2703 |
| 22 | 432571 | 209 / 3646 |
| 23 | 317510 | 133 / 3722 |
| 24 | 4267414 | 40 / 3815 |
| 25 | 194984 | 307 records / 3586 |
| 27 | 201820; level 2 also 442793 (H4, not under 201820) | 1041 / 2814 |
| 29 | 4242843 | 948 / 2907 |
| 60 | 8715 under 1340218 | 1926 |
| 61 | 8715 under 1340216 | 869 |
| 62 | 4138933 under 1340218 | 181 / 3674 |
| 63 | 4301351 under 1340218 | 196 / 3659 |
| 64 | 37204304 under 1340218 | 278 / 3577 |
| 65 | 4004517 under 1340216 | 502 / 3353 |
| 66 | 4120120 | 98 / 3757 |
| 67 | 4324124 | 19 / 3836 |
| 68 | 4214115 | 515 / 3340 |
| 69 | 36715149 | 328 / 3527 |
| 70 | 4227418 | 11 / 3844 |
| 71 | 4188466 | 13 / 3842 |
| 72 | 4145884 | 106 / 3749 |
| 73 | 37204303 | 509 / 3346 |

Other items:
- Item 8: 4010349 (2457).
- Item 36: 4337838, 435371 or 4178904. Item 38: 444070 or 4297303. Item 40: 317376 or 4049362. Item 42: 317002 or 4065875.
- Item 44: condition 437390 when Yes, 4189457×437390 when No. Item 59: observation 436222 when Yes, 4189457×436222 when No.
- Items 46 and 47: 132797 and 196236.
- Item 28: 42538860. Item 48: 1616852. Item 58: 1616732.
- Tenesmus: concept 0 with source 4149860 (ext06).

The No rows of items 60 and 61 (4166732×8715) number 3858 = 2 × 1929. So every patient without item 60 Yes has item 61 No, and the item-61 Yes patients are all item-60 Yes patients.

## R8. Unchanged files and why they stay
- `age.sql`: item 4 is not loaded (P1, N1), and no age concept appears in achilles 800 or 1800. The query therefore uses its date-of-birth branch, completed years at the index date.
- `rows/s3_06.sql`: P1 states that item 8 equals completed age ≥ 66 derived from the date of birth, which is exactly this query.
- `rows/s3_07.sql`: P1.
- `charlson.sql`, `sofa.sql`, `rows/s3_54-57.sql`: 42538860 (3855 persons), 1616852 (3094) and 1616732 (3855) are in their concept lists, with one value per person (achilles 1800 and 1815; values 0-15, 0-17 and 0-3).
- Symptoms `s3_09-s3_24`: present concepts 437663, 312437, 254761, 200219, 441408, 197684, 196523, 4012551, 77074, 31967, 4316083, 378253, 4182327, 4012368 (observation), 4077967, and 0 with source 4149860. Vocabulary walks confirm:
  - 4012551 Renal angle pain is under 200219 and 4167250, so s3_12 excludes it and s3_16 includes it.
  - 4328373 (previous-infection value 14) is under 437663 and is excluded by s3_09.
  - 4077967 is in s3_23.
  - No other present condition falls in a symptom set.
- Signs `s3_26`, `s3_27`, `s3_28`, `s3_30`, `s3_31`: their condition or observation branch returns the H5 or H1 row. The negation rows (4189457) are excluded. The flag branches find nothing, because achilles 1822 shows no value concept on vital signs. 196236 is not under 317002.
- Comorbidities `s3_34`, `s3_37-42`, `s3_44`, `s3_47-50`: the item concept of R7 is in each set, and walking the hierarchy shows no other present 1340204 value in any of these sets.
- `s3_59`, `s3_62`, `s3_63`, `s3_65`, `s3_68`, `s3_70`, `s3_71`, `s3_73-77`: the R7 concept and attribute is matched. Under the History-of attribute their other branches add only R7 concepts of their own item:
  - 37204304 is used only under "within" attributes, and item 64 has 1340218.
  - 4301351 is exact, so item 30 SOT/HSCT and item 72 do not leak.
  - 4120120 and 4324124 are disjoint.
  - For s3_59 and s3_62, see the last paragraph of R7.
