# Global decisions revised with ETL_basic_rules.md and the aggregated profile

These decisions replace the matching parts of ASSUMPTIONS.md (G1-G12) for the files listed in CHANGES.md. The kept files still follow ASSUMPTIONS.md; R10 records that they were checked against the new material.

## R1. Population and index date
- Every PERSON is a study patient (G1 of the rules).
- Index date = visit_start_date of the single 9203 Emergency Room Visit (P2). Evidence: A200/A201 (9203: 3855 persons and records); A113 (one observation period each).
- Kept files use the old `idx` CTE, which gives the same date.

## R2. Where each kind of item is
| Kind of item | Where it is |
|---|---|
| ED findings (symptoms, sign categories, sepsis, septic shock, site) | CONDITION_OCCURRENCE (H1, H5, S1, S2) |
| Observation-domain ED findings | OBSERVATION with the finding in observation_concept_id: 4012368 pollakiuria, 436222 altered mental status |
| Past-history items | OBSERVATION with a Hist attribute and the condition or procedure in value_as_concept_id (H2, H7) |
| Scores | MEASUREMENT value_as_number (H6): 42538860 Charlson, 1616852 SOFA, 1616732 qSOFA |
| Previous forms | visit_occurrence_id NULL (P5): conditions (L1), carrier observations (L2), drug exposures (D1) |
| Microbiology | chains M1-M5 linked by the event fields 1147049 (specimen), 1147138 (measurement), 1147165 (observation), and FACT_RELATIONSHIP 44818768/44818866 (L1, L2) |

Evidence: ext02 and ext03.

## R3. Concept sets
- Where the descendants of an item's concept also contain concepts that the instance uses for other items, the changed rows use the exact concept the profile shows for the item. Every such item has a balance in A822: Yes pair + explicit "No" pair = 3855.
- The overlaps found (concept_ancestor_direct closure):
  - item-21 cancer codes lie under 443392 and 4316083;
  - item-30 causes lie under 37204304 and 433740;
  - item 71 (4188466) lies under 4301351;
  - 4214115 and 4227418 lie under 37204303;
  - the site concepts nest under 432250, and under 4028062 for biliary and upper UTI.
- Elsewhere spec_start's descendant sets are kept; R10 lists the checks.

## R4. Blood cultures and isolates (replaces G6 for cultures, G8 and G9)
- A blood culture is a MEASUREMENT whose measurement_event_id (field 1147049) is a SPECIMEN with specimen_concept_id 4001225 (M1, M6, E9).
- Positive = value_as_concept_id 9191 (item 95). There is no date limit (P6, BRIEF §3).
- One isolate per positive record (M2). The organism comes through 1147138, the MDRO flag is 37017134 = 9191 through 1147165 (M3), and phenotypes come through 1147165 (M4).
- V2: several 'Maps to' rows for one organism code remain one isolate.

## R5. Links (replaces G7 for the changed files)
- The changed files use the exact event-field and relationship concepts of the ETL (ext02, ext03), not the generic graph of all CDM field concepts.
- The kept s3_66 still uses the G7 graph. It reaches the MDRO flag of a previous infection in two hops: the condition goes to the organism by FR 44818768, and the organism goes to the flag through 1147165. Its result is therefore the same.

## R6. Time windows
- The previous-form rows changed in this revision (s3_60, s3_61, s3_69) are identified by visit NULL (P5), not by dates.
- Dates remain only where the row definition needs them:
  - s3_60: + 365 days;
  - s3_66 (kept): strictly before the index date;
  - s3_72 (kept): index − 365 to the index date.

## R7. Negations
- The H3 negation rows (40481925, 4166732, 4189457, 4168192) are never matched by the changed queries, because each one fixes its attribute.
- The kept queries also exclude them, because they accept only their listed HIST/PRESENT attributes.
- Sepsis and septic shock have no "No" rows (S2).

## R8. Derivations and imputations accepted as risks
- **Derived sign categories (H5).** When the category item was empty, the ETL derives it from the measured value. No field flags derived rows (G2), so the kept rows s3_26-s3_32 count them. They may count more than the source if the source left those items empty.
- **Empty site as Unknown (S1).** An empty site is loaded as Unknown, and s3_81 counts it. This is consistent with ROWS ("each patient has one site").
- **Incomplete forms (G1).** Forms with "Incomplete" status are not loaded.
- **Phenotypes (M4).** They exist only for MDRO isolates.
- **Age (P1).** Item 4 is not loaded; age is derived from the date of birth, with no visible difference.

## R9. Vocabulary searches added in this revision
- 45763675 Ventriculoperitoneal shunt in situ: 'Maps to value' 4188466 (procedure, standard).
- 4166716 Enterobacterales = SNOMED 417937002.
- Susceptibility tests:
  - used: 3025242, 3009016, 3014271, 3035366, 3022324, 3025361, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628;
  - present in the vocabulary but not in the profile, not used: 3009403 Ampicillin, 3027141 Cefotaxime, 3004705 Oxacillin.
- 4242843 Immunosuppression has no descendants.
- ICD10CM C80 maps to 443392 (a residual risk for s3_36).
- 1340204-1340226 are all History of event concepts: 1340205-1340215 "longer than", 1340216-1340226 "within".

## R10. Kept files checked against the rules and the profile
| File | Check |
|---|---|
| s3_12, s3_16 | 4012551 Renal angle pain (235) lies under 4167250 Renal pain: subtracted from abdominal pain, included in renal fossa pain. |
| s3_09, s3_29 | Fever 437663 lies under 4178904; s3_29 subtracts << 437663, and s3_09 subtracts pyrexia of unknown origin (previous infections). |
| s3_24 | Concept 0 with source 4149860. ext06 shows 65 records; A1900 shows condition source value '7' with 65 records. |
| s3_26-s3_32 | Abnormal concepts 444070, 437390, 317002, 4178904, 317376, 435371 are in the sets. Normal concepts 4297303, 4065875, 4337838, 4049362 are not. Hypoxaemia "absent" is 4189457 and is not accepted. |
| s3_34, s3_37-s3_50 | Hist + the item concept is inside each set: 201820, 46271022, 319835, 255573, 381316 (under 381591), 321052, 4182210, 194984 (4246127 liver cancer removed by 438112), 4329847, 432571, 317510, 255334, 4027663, 4267414, 374022. |
| s3_45, s3_46 | Item-21 lymphoma or leukaemia subtypes would also count. None occurs in more than 5 records. |
| s3_59, s3_62, s3_71 | 1340218 x 8715, 1340216 x 8715 and 1340218 x 4138933; 4138933 is not under 8715. |
| s3_63, s3_67, s3_73-s3_76 | 1340204 x 4214115, 36715149, 4145884, 4120120, 4324124, 4227418. |
| s3_64 | 1340204 x exact 37204303 (509). |
| s3_65 | 1340216 x 4004517. |
| s3_72 | Carrier observation dated in the window. |
| s3_06 | 4010349 (P1, identical to age ≥ 66). |
| charlson, sofa, qSOFA | Measurements 42538860, 1616852 and 1616732. A1815 ranges: 0-15, 0-17 and 0-3. |
| age.sql | Computed from birth_datetime (P1). |
