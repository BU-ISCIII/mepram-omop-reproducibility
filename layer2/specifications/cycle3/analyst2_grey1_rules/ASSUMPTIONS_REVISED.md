# Global assumptions revised with inputs_rules/ETL_basic_rules.md

This file supersedes the sections of ASSUMPTIONS.md named below. These stay as they were:
- G1 (population);
- G4 (concept sets, nearest-root families, cross-family exclusions), except where CHANGES.md says otherwise;
- G9 for s3_24 (source concept 4149860; V1 writes concept 0 and keeps the source concept);
- G13 (scores).

## R1 Index date (replaces G2) [P2, P3]
- Every person has exactly one VISIT_OCCURRENCE with visit_concept_id 9203, and its visit_start_date is item 2. index_date is that date.
- The fallback (never expected to fire) is the first observation_period_start_date + 365, because the observation period opens 365 days before the index date.
- The 262 and any-visit fallbacks of G2 are dropped. The old observation-period fallback would have been 365 days early.

## R2 Current episode versus other contacts (replaces G3) [P5, P6, S1; E10]
- **ED rows:** visit_occurrence_id is the 9203 visit. The explicit "No" rows carry it too, so the visit only says where a row comes from, never whether the finding is present.
- **Previous infections, colonisations and antibiotic treatments:** visit_occurrence_id is NULL.
- **Site of infection:** the only CONDITION_OCCURRENCE rows with a condition status (32890).
- No date test separates current records from previous ones.

## R3 Tables and shapes (replaces G5 and G6) [H1, H2, H5, H6, H7, S1, S2, L1, L2, D1, D2, M1-M4, N1]
- **Symptoms, sign categories, altered mental status:**
  - CONDITION_OCCURRENCE of the finding, or OBSERVATION with the finding in observation_concept_id for Observation-domain concepts, on the ED visit.
  - MEASUREMENT is kept for the two Measurement-domain roots (40493512, 4141062), because H1 is silent on that domain.
- **Sepsis (item 46):** CONDITION_OCCURRENCE in desc(132797) on the ED visit, with status not 32890. 196236 Septic shock is not a descendant of 132797 (checked).
- **Site (item 45):** CONDITION_OCCURRENCE with status 32890.
- **History items** (comorbidities, immunosuppression, dialysis, VP shunt, admissions, ICU, surgery, procedures): OBSERVATION with a History-of concept, desc(1340204), in observation_concept_id and the item concept in value_as_concept_id.
- **Indwelling devices (items 68, 69, 70, 72, 73):**
  - observation_concept_id 1340204, and value = the 'Maps to value' of the "<device> in situ" finding (H7).
  - Venous catheter: 4214115 (Intravenous catheter in situ) or 4052413 (Central venous catheter in situ), with descendants.
  - Urinary catheter: desc(36715149).
  - Nasogastric tube: desc(4227418).
  - Prosthetic valve: desc(4145884) or desc(4165384).
  - Other devices: 37204303 exactly. Its descendants would take in every specific insertion.
- **Scores:** MEASUREMENT value_as_number.
- **Previous antibiotics:** DRUG_EXPOSURE with visit NULL. The empirical treatment carries the ED visit.
- **Previous infection:** CONDITION_OCCURRENCE with visit NULL.
- **Previous colonisation:** a carrier OBSERVATION related by FACT_RELATIONSHIP to an organism OBSERVATION.
- **Blood cultures:** see R7.
- **Not read any more:**
  - DEVICE_EXPOSURE (empty, N1) and PROCEDURE_OCCURRENCE (history items follow H2).
  - LOINC answers as ED findings: H1 records the finding concept as the event, and a Meas Value concept is not a condition. They stay as possible values of History-of rows in the comorbidity sets, where value_as_concept_id may hold them.

## R4 Negations (replaces G7) [H3, S2, M1, M3]
- "No" answers are rows whose observation_concept_id is 40481925, 4166732, 4189457 or 4168192.
- None of these is in desc(1340204): 40481925 is a child of 4189457, and 4166732 a child of 4168192 (checked). None is in a finding set.
- So a query that requires a History-of attribute, or the finding as the event, never counts them.
- Sepsis and septic shock answered No give no row.
- MDRO No is value 9189, and the queries require 9191.
- The NEG value, qualifier, number and string filters are therefore removed.

## R5 Time windows (replaces G8) [H2, H3, P6, P7]
History items keep their window in the History-of concept. The family was walked in concept_ancestor_direct:
- desc(1340218 within 1 year) holds 1 year, 6 months, 3 months, 2 months, 1 month, 3 weeks, 2 weeks and 1 week.
- desc(1340216 within 1 month) holds 1 month, 3 weeks, 2 weeks and 1 week.
- The "longer than" and "within 3/5/10 years" concepts lie in other branches.

Assumed mapping, supported by the H2 examples and by the H3 exception for item 61 (its plain "No" would deny the admission of item 60, so items 60 and 61 share the admission value and differ only in their History-of concept):

| Window | Concept set | Items |
|---|---|---|
| W12 | desc(1340218) minus desc(1340216) | 60, 62, 63, 64 |
| W1 | desc(1340216) | 61, 65 |
| plain | 1340204 | items without a window; devices (H7) |

Fallbacks, in case the mapping table uses the plain concept:
- s3_59 also accepts 1340204.
- s3_70 accepts 1340204 with 4301351 exactly. That is the vocabulary's own mapping of "History of surgery" 161615003.
- s3_68 accepts 1340204 with 37204304, 4287998 or 40481840 exactly.
- s3_65 accepts any History-of attribute with a value of its own class, except the generic 4322976 Procedure, which needs W1.
- s3_71, s3_74, s3_75 and s3_77 have value sets unique to their item, so they accept any desc(1340204).
- s3_70 and s3_68 do not accept the plain 1340204 with a general surgical value. Valve, suprapubic and VP-shunt values lie under 4301351 and carry the plain concept (H7).

The repeatable forms use exactly the windows of rows.csv, applied to their own dates (P6).

## R6 Links (replaces G10 and G16) [M1-M5, L1, L2, P4; E8]
Only the links the rules define are read:

| Link | How it is stored |
|---|---|
| culture MEASUREMENT to SPECIMEN | meas_event_field_concept_id 1147049, measurement_event_id = specimen_id |
| organism OBSERVATION to culture | obs_event_field_concept_id 1147138 |
| MDRO flag OBSERVATION and susceptibility MEASUREMENT to organism | event field 1147165 |
| previous-infection condition (domain 19) or carrier observation (27) to organism observation (27) | FACT_RELATIONSHIP 44818768 / 44818866, read in both directions |

EPISODE_EVENT is not read: the single episode per person groups every ED chain (P4) and adds no item-level link. The compile risk of G16 disappears.

## R7 Microbiology (replaces G11) [M1-M6, V2]
- **Blood-culture record:** a MEASUREMENT linked to a SPECIMEN with specimen_concept_id 4001225. Only blood cultures have it (M6). The test concept is not used, because the protozoa test and 3024461 name no specimen.
- **Positive (item 95 Yes):** value_as_concept_id 9191.
- **Isolate:** each positive blood-culture MEASUREMENT (one record per organism, M2). isolate_id = measurement_id.
- **Organism:** observation_concept_id of the linked organism OBSERVATION. It is 4259632 when the record has no organism, and 0 when the code has no 'Maps to'. When V2 gives several rows, the choice is a named species, then Enterobacterales, then the lowest concept_id.
- **MDRO:** a linked flag with value 9191.
- **Phenotype:** a linked susceptibility MEASUREMENT with value 45878594, coded through a literal list of the LOINC "<antibiotic> [Susceptibility]" concepts (M4).
- The aetiology rule (exact species ids first, then desc(4166716)) is unchanged.

## R8 Age (replaces G12) [P1, N1]
Item 4 is not loaded. Age = completed years from birth_datetime (then year/month/day, then year) to index_date. s3_06 uses age >= 66, which P1 says equals item 8 Yes in this instance.

## R9 Derived signs (replaces G14) [H5, G2]
When the categorical sign item is empty, the ETL derives it from the measured value. Derived rows have the same type concept as recorded ones (G2), so they cannot be separated, and they are counted. This is a residual risk against the source, where the item was empty. Raw vital values are still not read.

## R10 Antibiotics (replaces G15) [D1, D2, P5]
Previous treatments are the DRUG_EXPOSURE rows with visit NULL. The route, date and ED-visit heuristics and the ATC source-concept branch are dropped.

## R11 Vocabulary checks for this revision
| Check | Result |
|---|---|
| Structural ids | 1340204, 40481925, 4166732, 4189457, 4168192, 32809, 32890, 1147049, 1147138, 1147165, 44818768, 44818866, 4259632, 9191, 9189, 45878594, 4001225, 4046280, 4048506 and 44777566 exist as the rules say |
| 'Maps to value' of the in-situ findings | 449239005 to 4052413; 448713003 to 4214115; 439053001 to 36715149; 723542006 to 4076762; 449842009 to 4227418; 737277001 to 4145884; 591071000124109 to 44783274; 449843004 to 4165384; 397578001 Device in situ to 37204303; 722810000 Prosthesis in situ to 37204304; 700132008 VP shunt in situ to 4188466; 699006006 Ventricular shunt in situ to 4287375. All of them also 'Maps to' 1340204 |
| Hierarchy of the device values | 4322380, 40482732 and 42709988 lie under 4214115; 4076762, 4250000 and 4023112 under 36715149; 44783274 under 4145884; 4188466 under 4287375; 4145884 lies under 4301351 and 37204304 |
| History findings | 161615003 History of surgery maps to 1340204 + 4301351; History of hemodialysis to 1340204 + 4120120; History of renal dialysis to 1340204 + 4146536; History of peritoneal dialysis to 1340204 + 4324124; Hospital inpatient stay within past 30 days to 1340216 + 4205408 |
| New roots | 4153516 Patient immunocompromised and 4157007 Patient immunosuppressed lie under Finding of immune status, not under 4242843 or 433740. 248452006 Hyperthermia maps to 4260205 Hyperpyrexia, a child of 437663 Fever. 42537216 CRBSI has direct parents 4028265 and 4181811. 432851 Metastatic malignant neoplasm lies under 443392. 4147164 is a child of 443392 |
| LOINC susceptibility tests | ampicillin 3009403; penicillin 3025242; penicillin G 3024831; penicillin V 3025125; amoxicillin 3034838; methicillin 3009016; oxacillin 3004705; cefoxitin 3023852; vancomycin 3014271; amoxicillin+clavulanate 3035366; piperacillin+tazobactam 3022324; ceftriaxone 3025361; cefotaxime 3027141; cefepime 3006072; ceftazidime 3024521; ciprofloxacin 3023143; meropenem 3009196; ceftolozane+tazobactam 43533627; ceftazidime+avibactam 43533628. All are standard |
