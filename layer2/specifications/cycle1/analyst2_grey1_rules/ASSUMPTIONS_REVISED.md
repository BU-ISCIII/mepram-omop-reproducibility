# Global decisions revised with ETL_basic_rules.md

This file amends spec_start/ASSUMPTIONS.md (sections G1-G12). Rule IDs are those of `inputs_rules/ETL_basic_rules.md`. Anything not mentioned here is unchanged.

## R1 (G1). Index date and age: query unchanged
- The `idx` CTE (earliest 9203/262 visit) is kept. P2 confirms one 9203 visit per person, starting on item 2, so the fallbacks are never reached.
- Age stays the completed years from the PERSON birth fields at the index date. P1 and N1 say item 4 is not loaded, so the recorded-age branch of age.sql finds nothing and does no harm.
- s3_06 is unchanged. P1 says item 8 = Yes exactly when age ≥ 66.

## R2 (G2, G4). Where each kind of item is read
| Item kind | Representation used | Rules |
|---|---|---|
| Symptoms | CONDITION_OCCURRENCE (or OBSERVATION for Observation-domain concepts) with the ED visit and no condition status | H1, P5, P6, S1 |
| Categorical signs | CONDITION_OCCURRENCE with the ED visit, no status, non-null source value | H5, G4 |
| Altered mental status | spec_start query kept: OBSERVATION concept; absent = 4189457 + value, which is never read | H1, H3 |
| Sepsis | CONDITION_OCCURRENCE with the ED visit and no status | S2, H1 |
| Comorbidities, immunosuppression, dialysis, VP shunt | OBSERVATION with History-of family 1340204-1340226 + value | H2, H4 |
| Indwelling devices (items 68, 69, 70, 72, 73) | OBSERVATION 1340204 + the 'Maps to value' of "<device> in situ" | H7, N1 |
| Windowed risk factors (items 60-65) | History-of window concept + value | H2, H3, P7 |
| Scores | MEASUREMENT value_as_number (queries unchanged) | H6 |
| Site of infection | CONDITION_OCCURRENCE with status 32890 | S1 |
| Previous infections | CONDITION_OCCURRENCE with no visit and no status, + FACT_RELATIONSHIP to the organism | L1 |
| Previous colonisations | Carrier OBSERVATION with no visit, + FACT_RELATIONSHIP 27↔27 to the organism | L2 |
| Previous antibiotics | DRUG_EXPOSURE with no visit | D1, P5 |
| Cultures | SPECIMEN ← culture MEASUREMENT (1147049) ← organism OBSERVATION (1147138) ← MDRO flag OBSERVATION / phenotype MEASUREMENT (1147165) | M1-M6 |

DEVICE_EXPOSURE and PROCEDURE_OCCURRENCE branches are dropped everywhere. N1 says DEVICE_EXPOSURE is empty, and no rule loads an eCRF history item into PROCEDURE_OCCURRENCE. CDM field concepts are matched by both ids of each field (1147049/1147822, 1147138/1147729, 1147165/1147762).

## R3 (G6). ED episode versus previous events
- Told apart by structure, not by dates:
  - ED rows carry the ED visit (P5);
  - previous infections, colonisations and treatments have no visit (P5, L1, L2, D1);
  - the site of infection is the only condition with a status (S1).
- This replaces the deviation from E10 stated in spec_start G6 (dates had been used instead of visits).
- Date windows remain only where ROWS sets them: s3_60 (≤ index + 365), s3_66 (< index) and s3_72 (index − 365 to index). s3_61 and s3_69 have no date restriction (ROWS).
- Blood cultures have no date limit: M6 separates them by specimen, and P6 says some are dated earlier.

## R4 (G5). Negations
- H3 lists every negation:
  - 40481925, 4166732, 4189457 and 4168192 as `observation_concept_id`, with the finding as value;
  - sepsis/septic shock No = no row (S2);
  - MDRO No = 9189 (M3).
- Queries read a value only under the History-of family, or follow a documented link with value 9191 or 45878594. The NEG and POS lists of spec_start are therefore no longer needed in the revised files.
- The H3 exceptions (item 20 No and item 61 No not loaded) do not affect positive queries.

## R5 (new). Values derived or imputed by the ETL
- H5 derived signs: excluded with `condition_source_value is not null` (G4: empty source values are NULL). This cannot remove a recorded answer.
- S1 empty site loaded as Unknown: s3_81 requires a non-null source value.
- L1 empty syndrome loaded as 4327875 with a NULL source value:
  - s3_61 requires a non-null source value (ROWS: item 75 filled);
  - s3_66 does not, because its ROWS definition does not need item 75.
- M2 record without organism = 4259632:
  - excluded in s3_69 (item 85 filled);
  - an isolate without organism is classed Other bacteria.
- Not recoverable:
  - G1 (incomplete forms are not loaded);
  - M4 (phenotypes are loaded only when MDRO = Yes);
  - H5, if derived rows carry a source value;
  - item 21 solid-cancer codes when item 20 = No (H3: the No row is then not loaded);
  - V2 double targets such as C96 → 439392 + 4147164.

## R6 (G7-G9). Microbiology
- Isolate = MEASUREMENT with value 9191, linked by `measurement_event_id`/1147049 to a SPECIMEN << 4001225 (M1, M6). isolate_id = measurement_id.
- Organism = OBSERVATION linked by 1147138. When V2 gives several targets, one organism is chosen per culture by rank.
- MDRO = flag OBSERVATION linked by 1147165 with value 9191 (M3). An MDR organism concept does not by itself make the isolate MDRO.
- Phenotype = MEASUREMENT linked by 1147165 to the organism, with value 45878594, whose test is the phenotype's LOINC "[Susceptibility]" test (M4).
- FACT_RELATIONSHIP is used only for L1/L2. Aetiology rules are unchanged (exact species, << 4166716).

## R7. Windows of History-of concepts
- H3 states that "the window of a history item is in its History of concept".
- Hence ≤1-month windows (1340216, 1340217, 1340221, 1340223) belong to items 61 and 65 only, and are excluded from s3_59, s3_68 and s3_70.
- 1340204 is still accepted for the 12-month items, as a hedge, with exclusions for values used by other generic items (H7 devices, dialysis, VP shunt, transplants).

## R8. Vocabulary checks of this revision
- History-of family: 1340204, with 1340205-1340215 "longer than…" and 1340216-1340226 "within…".
- In-situ findings → Maps to 1340204 + value:
  - Intravenous catheter 40491445 → 4214115;
  - CVC 40486191 → 4052413 (not under 4214115);
  - Urinary catheter 4208026 → 36715149;
  - NG tube 42709970 → 4227418;
  - Prosthetic heart valve 42539099 → 4145884;
  - Device 4265443 → 37204303;
  - VP shunt 45763675 → 4188466 (under 4287375, not under 4003037).
- Hierarchy checks:
  - 37204303 is under neither 4301351 nor 37204304;
  - 4300185 Transplantation to recipient is under 37204304;
  - 4058858 H/O tissue/organ recipient → 1340204 + 37204304;
  - 4138933 ICU admission is not under 8715, 4205408 or 4214577.
- Overlaps found:
  - item-21 skin malignancies lie under 4316083 Skin lesion;
  - 196152 Peritonitis lies under 253549;
  - 1076394 Sepsis caused by CVC in situ lies under 132797;
  - 248452006 Hyperthermia (deprecated) → 4260205 Hyperpyrexia (under Fever);
  - C88 → 4003834 (under 443392 only).
- Culture tests (M1): 3023368, 3009171, 3005074, 3026008, 3041748, 3016439, 3002619, 3000494, 3028433, 3048173, 3024461.
- Susceptibility tests (M4): 3009403, 3025242, 3024831, 3009016, 3004705, 3014271, 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628. Each lies only under its own drug's LOINC hierarchy/group pair.
- Unknown-site candidates 4327875 and 44790687 lie outside the 11 site sets.
