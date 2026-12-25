# ASSUMPTIONS_REVISED: global decisions changed by ETL_basic_rules.md and the instance profile

Sources: inputs_rules/ETL_basic_rules.md (rule IDs), inputs_profile/ (achilles_results.csv analysis_id, ext01-ext06), expert_practice.md (E1-E11) and the vocabulary. Each item replaces the part of spec_start/ASSUMPTIONS.md named in brackets. Everything not mentioned here stays as in spec_start.

## A1. Index date [replaces G2]
- index_date is the visit_start_date of the ED visit, visit_concept_id 9203 (P2: exactly one per person, equal to item 2).
- Profile: achilles 1 gives 3855 persons, and achilles 200/201 give 9203 with 3855 persons and 3855 records.
- Revised files fall back to any visit. The observation-period fallback is dropped, because P3 says the observation period starts 365 days before the index.
- Unchanged files keep the old idx CTE. It gives the same date, because every person has the 9203 visit.

## A2. Blood cultures, isolates, MDRO and phenotypes [replaces G3 and the microbiology part of G10]
- **Chain followed (M1-M4).** SPECIMEN, then culture MEASUREMENT (measurement_event_id, field 1147049), then organism OBSERVATION (observation_event_id, field 1147138), then the MDRO flag 37017134 and the [Susceptibility] MEASUREMENTs (field 1147165) attached to the organism.
- **Blood = SPECIMEN 4001225** (M6). ext01 shows only three specimen concepts: 4001225, 4046280 and 4048506.
- **Item 95 Yes = culture value 9191** (M1, achilles 1822).
- **Isolates.** One isolate per positive blood culture record, that is per culture measurement. isolate_id is its measurement_id. No date or visit condition is applied (brief: whatever its date).
- **MDRO and phenotypes.** MDRO = flag value 9191 (M3). Phenotypes = susceptibility value 45878594 (M4, which loads them only when the flag is Yes).
- **Removed from spec_start.** The generic link graph with hubs, the negative-culture and history exclusions, and MDRO implied by a phenotype are removed. The EPISODE links every ED chain row of a person (P4, M5). ext04 lists negative blood cultures, urine chains, sites and drugs under the same episode. Context passed through the episode could therefore exclude a true isolate.

## A3. History items [refines G4]
- **Representation (H2).** A Yes answer is an OBSERVATION with an attribute of the 1340204 family and the condition, procedure or contact as value. The family is desc(1340204): 1340204 and 22 time-qualified concepts, all descendants of 1340204 in CONCEPT_ANCESTOR.
- **Attributes in this instance** (achilles 800, 822):
  - 1340204: comorbidities, causes of immunosuppression, cancer type, liver disease type, devices and dialysis.
  - 1340218 History of event within 1 year: items 60 (8715), 62 (4138933), 63 (4301351) and 64 (37204304).
  - 1340216 History of event within 1 month: items 61 (8715) and 65 (4004517).
- **How the rows use the attribute.**
  - Risk-factor rows whose value identifies the item accept desc(1340204).
  - Where the value is shared (8715), the exact attribute separates the items: 1340218 for s3_59, 1340216 for s3_62.
  - Comorbidity and device rows keep (1340204, 4214956).
- **Not used.** P7: no row records a current admission, and the ED-contact observation 4163685 does not descend from 8715. DEVICE_EXPOSURE is empty (N1). The procedure table holds only 3655896 vasopressors.

## A4. Negations [refines G5]
- H3 negation rows put 40481925, 4166732, 4189457 or 4168192 in observation_concept_id, with the finding as value. They are never read, because every query requires a positive attribute (E3).
- Sepsis No (S2) and item 8 No (P1) give no row.
- A negative culture has value 9189 (M1). A negative MDRO flag has value 9189 (M3).

## A5. Presenting episode versus history [replaces G6]
- The visit link decides (P5, E10). ED rows carry the ED visit. Previous infections, colonisations and antibiotic treatments have visit_occurrence_id NULL.
- ext05 confirms it: every condition without a visit is a previous-infection concept, and each antibiotic splits into visit TRUE (empirical) and FALSE (previous).
- The site of infection is the only condition with a status, 32890 (S1, achilles 414: 3855 records).
- The site concepts with status 32890 map one to one to item 45:

| Site (item 45 code) | Concept |
|---|---|
| Pulmonary (1) | 4028389 |
| Intra-abdominal (2) | 4028062 |
| Biliary (3) | 3655135 |
| Urinary (4) | 81902 |
| Cardiovascular (5) | 4028265 |
| Skin and soft tissue (6) | 4029043 |
| CNS (7) | 4028070 |
| Venous catheter (8) | 4181811 |
| ENT (9) | 4181583 |
| Osteoarticular (10) | 4193176 |
| Obstetrics-gynaecological (11) | 4193182 |
| Unknown (12) | 432250 |

- The adaptive date and visit rules of G6 are no longer needed.

## A6. Time windows [refines G7]
- The windows of items 60-65 are in the attribute (H2), and P6/P7 date these rows on the index date. No date test is applied to them.
- The s3_62 amendment of spec_start (date and count rule) is withdrawn.
- s3_60, s3_66 and s3_72 keep the rows.csv date rules (E11).

## A7. Derivations [replaces G11]
- **Dropped.**
  - The temperature fallback of s3_29 and s3_32. H5 says the ETL derives item 36 itself when it is empty, and every person has 4178904, 435371 or 4337838 (1168 + 248 + 2439 = 3855, achilles 400).
  - The age fallback of s3_06 (P1).
  - MDRO implied by a phenotype (M4).
  - The Unknown-site complement (S1).
- **Residual, cannot be removed.** G2 says type concepts do not flag derived values. So H5-derived sign rows and P1-derived item 8 rows look exactly like recorded answers. s3_06, s3_26, s3_28, s3_29, s3_30 and s3_32 may count persons whose eCRF item was empty.

## A8. One attribute shared by several items [new, E3 and E11]
- Items 21 (cancer type, C00-D49 including C81-C96), 26 (liver disease type) and 30 (cause of immunosuppression) write their values under the same 1340204 attribute as items 20, 22-25 and 29.
- When the descendants of an item concept contain another item's values, the row uses the item concept itself, or subtracts the other item's set:
  - s3_35: desc(4242843), which is the concept alone.
  - s3_36: exact 443392 and 432851.
  - s3_45: exact 432571.
  - s3_46: exact 317510.
  - s3_43: desc(194984, 4291005) minus desc(438112).
- For items 22, 23 and 29 the Yes and No rows of the item concept cover all 3855 persons (achilles 822). This shows that the item concept carries every Yes answer.
- For item 20, Yes (443392: 583, 432851: 289) and No (2703) leave out 280 persons. That is the H3 exception: No is not loaded when item 21 holds a code or item 22/23 is Yes.
- Residual risk for s3_36: ICD-10-CM C80 maps to 443392 (no ICD-10-CM code maps to 432851).

## A9. SQL [refines G13]
isolate_id is now the integer measurement_id of the positive blood culture. isolates.sql and phenotypes.sql use the same CTE text.

## Vocabulary checks for this revision
Method: ancestors climbed over concept_ancestor_direct.tsv, plus 'Maps to' lookups in concept_relationship.tsv.

**Symptoms and comorbidity hierarchy**
- 4012551 Renal angle pain (the concept of item 33 = 8) is in desc(200219) and in desc(4167250). s3_12 subtracts it and s3_16 includes it, so both stay unchanged.
- 4077967 Lesion of mucosa is in desc(4318379). s3_23 stays unchanged.
- 381316 Cerebrovascular accident is in desc(381591).
- 319835 is in desc(316139).
- 442793 is not in desc(201820). Per H4 the item gets an extra 201820 row, so s3_34 stays unchanged.
- 432851 is in desc(443392).
- 4239314 is in desc(433740).
- 4246127 is in desc(194984).
- 1340216 and 1340218 are in desc(1340204).

**Site of infection and previous infections**
- 4193176 is only in desc(432250), so spec_start s3_88 was empty.
- 4029043 is in desc(201093).
- 4327875 is in desc(432250), so spec_start s3_61 counted empty syndromes.

**Risk-factor value sets**
- 4208341, 4120445 and 4145884 are in desc(37204304) and in desc(4301351). 4004517 is in desc(4301351). These are the reasons for the exact values in s3_68 and s3_70.
- 4138933 is not in desc(8715).
- 3655896 Vasopressor therapy and 4163685 are only under 4322976, which s3_65 uses as an exact concept, so they are not matched.
- No other history value falls in the revised value sets of s3_65, s3_68, s3_70 or s3_71.

**Signs and organisms**
- 437663 Fever is in desc(4178904). That is why s3_29 keeps 4178904 as an exact concept.
- Organisms of the instance: E. coli, Klebsiella, Proteus, Morganella, Providencia, Serratia, Citrobacter, Enterobacter and Salmonella are in desc(4166716). Aeromonas, Pseudomonas, Stenotrophomonas, staphylococci, streptococci and enterococci are not.

## Decisions kept (unchanged files, confirmed by the profile)
- **Symptoms (Template S).** Condition concepts 437663, 312437, 254761, 200219, 441408, 197684, 196523, 4012551, 77074, 31967, 4316083, 378253, 4182327, 4077967. Observation 4012368. Tenesmus as condition_concept_id 0 with source 4149860 (achilles 425, 65 records).
- **Signs (Template V).** 444070, 437390, 317002, 317376, and observation 436222 with value 436222. The normal or absent findings (4297303, 4065875, 4049362, 4189457) fall outside the sets.
- **Comorbidities (Template C, 1340204).** 201820, 46271022, 319835, 255573, 381316, 321052, 4182210, 194984, 4329847, 255334, 4027663, 4267414, 374022.
- **Devices and dialysis (1340204).** 4214115, 37204303, 36715149, 4145884, 4120120, 4324124, 4227418, 4188466.
- **s3_72.** Carrier 4280828, observation_date within [index - 365, index].
- **Scores (H6).** 42538860, 1616852 and 1616732 with unit 44777566. Values 0-15, 0-17 and 0-3 (achilles 1815).
- **Age.** Derived from the date of birth (P1).
