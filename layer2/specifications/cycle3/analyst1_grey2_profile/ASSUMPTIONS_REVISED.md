# Revised global assumptions (after the aggregated profile)

This file lists only the global decisions that changed. Everything else in spec_start/ASSUMPTIONS.md (G1 to G13) still holds. File references are to inputs_profile/.

## R1. Shape of the instance (confirms G1 and G2)
- 3855 persons (achilles 1).
- One VISIT_OCCURRENCE per person, Emergency Room Visit 9203 (achilles 200 and 201: 3855 / 3855).
- One observation period per person (achilles 113). Its length is 365 to 372 days, median 365 (achilles_results_dist 105).
- The G2 index date (start of the ED visit) is kept; its fallbacks never fire.

## R2. Yes/No items are stored as exact attribute-value pairs (refines G4, G5 and G6)
Achilles 822 shows each item as a pair whose Yes and No branches add up to 3855:
- **Comorbidities and the device / dialysis / valve / shunt items:**
  - Yes = OBSERVATION 1340204 History of event + the item concept as value_as_concept_id.
  - No = 40481925 No history of clinical finding in subject, or 4166732 No history of procedure, + the same value.
- **12-month items:** Yes = 1340218 History of event within 1 year + value. 1-month items: Yes = 1340216 + value. No = 4166732 + value; 8715 Hospital admission is shared by items 60 and 61.
- **No qualifiers:** achilles 823 has no qualifier values, so ordinal items such as item 25 (liver disease, mild or moderate/severe) share one pair.
- **Signs at the ED (achilles 401, ext05):**

  | Item | Yes | No |
  |---|---|---|
  | Tachycardia | 444070 | 4297303 Normal heart rate |
  | Tachypnoea | 317376 | 4049362 Respiratory rate normal |
  | Hypotension | 317002 | 4065875 Normal blood pressure |
  | Item 36 | 4178904 (Hyperthermia), 435371 (Hypothermia) | 4337838 Temperature normal |
  | Hypoxaemia (condition) | 437390 | OBSERVATION 4189457 Clinical finding absent + value 437390 |
  | Altered mental status (observation) | 436222 | OBSERVATION 4189457 + value 436222 |

- **Negations (E5):** they never use the positive attribute, so selecting the positive attribute already excludes "No" answers.
- **Rows that now use the exact value (E1, E3, E11):** the hierarchy below some values holds answers of other items:
  - item-21 cancer types below 438112, 194984, 432571 and 317510;
  - item-26 liver types below 194984;
  - item-30 causes below 433740 and 37204304;
  - other procedure items below 37204304 and 4301351.

  These are the comorbidity rows s3_35, s3_36, s3_43, s3_45 and s3_46, and the risk-factor rows s3_63, s3_64, s3_67, s3_68, s3_70, s3_73, s3_76 and s3_77.
- **No DEVICE_EXPOSURE:** the instance has none, and the only PROCEDURE_OCCURRENCE is 3655896 Vasopressor therapy (achilles 600, 601). Device and procedure items exist only as history pairs.

## R3. Site of infection (replaces G7 for rows s3_79 to s3_90)
condition_status_concept_id 32890 Admission diagnosis marks the item-45 record: 3855 records, one per patient, all visit-linked (achilles 414 / 416, ext05). The 12 concepts and their counts add up to 3855:

| Option | Concept | Count |
|---|---|---|
| Pulmonary | 4028389 | 1148 |
| Intra-abdominal | 4028062 | 406 |
| Biliary | 3655135 | 190 |
| Urinary | 81902 | 1282 |
| Cardiovascular | 4028265 | 38 |
| Skin and soft tissue | 4029043 | 175 |
| CNS | 4028070 | 29 |
| Venous catheter | 4181811 | 70 |
| ENT | 4181583 | 41 |
| Osteoarticular | 4193176 | 31 |
| Obstetric-gynaecological | 4193182 | <10 |
| Unknown | 432250 | 436 |

Each site row selects status 32890 and its exact concept. The same infection concepts without status are previous infections (R5).

## R4. Blood cultures, isolates, MDRO and phenotypes (replaces G8)
- **Item 95:** a MEASUREMENT 3023368 Bacteria identified in Blood by Culture (or 3009171 for fungi) with value 9191 Positive / 9189 Negative, linked to a 4001225 Blood specimen (ext01, ext02, 1822). These tests account for all 4008 blood specimens. Previous-infection, colonisation and other cultures use generic tests on Specimen 4048506 or Urine specimen 4046280.
- **Item 97:** an OBSERVATION whose observation_concept_id is the organism, attached by observation_event_id to the culture (field 1147138).
- **Item 98:** an OBSERVATION 37017134 with value Positive or Negative, attached to the organism observation (field 1147165). Every organism observation has one: E. coli 1032 + 1098 = 2130 (ext02, 822).
- **Item 99:** a susceptibility MEASUREMENT with value 45878594 Resistant, attached to the organism observation (field 1147165). There are 12 such tests, one per code (1822, ext06).
- **Isolate:** each organism observation attached to a positive blood culture; a positive culture without one is a single isolate with no organism. MDRO and phenotypes are read only from records attached to that isolate (E8). There is no date or visit filter ("whatever its date"); all blood cultures are linked to the ED visit anyway (ext05).
- 37017134 is a descendant of Organism 4259632, so it is excluded from the organism set.

## R5. Previous forms and the ED episode (replaces G10 in part)
- **Previous infection (item 75):** CONDITION_OCCURRENCE in the infection set without status 32890. These records also have no visit; they add up to the 2346 no-visit condition records (achilles 226, ext05). Among all achilles-401 concepts, only the site and previous-infection concepts fall in the infection set; symptoms and signs do not, and sepsis and septic shock are excluded. No date limit for s3_61. For s3_66, condition_start_date (item 74) must be before the index date, and the MDRO answer is reached through FACT_RELATIONSHIP "Has causative agent" (condition and organism observation, ext03), then the 37017134 observation attached to that organism.
- **Previous antibiotic (item 89):** DRUG_EXPOSURE not linked to the ED visit. The visit-linked exposures are item 92: one per patient per drug, EPISODE_EVENTs of the ED episode (ext04), FACT_RELATIONSHIP-linked to the admission diagnosis (ext03). Only records starting more than 365 days after the index date are excluded.
- **EPISODE:** one Disease Episode per patient (object 432250) groups the ED events (ext04). It is never used for previous infections.
- **Colonisation (s3_69, s3_72):** unchanged. ext03 confirms the representation assumed: a 4280828 Carrier of infectious organism observation (without visit or value) linked through FACT_RELATIONSHIP to the organism observation.

## R6. Over 65 (s3_06)
Item 8 is stored as OBSERVATION 4010349 Age more than 65 years: 2457 persons, minimum age 66 for both sexes (achilles 800, 801, 806). There is no recorded-age observation, so age.sql still computes age from the birth date.

## R7. Checked against the profile and kept
- **Symptoms:** exactly these concepts occur:
  - conditions: 437663, 312437, 254761, 200219, 441408, 197684, 196523, 77074, 31967, 4316083, 378253, 4182327, 4077967 and 4012551 Renal angle pain;
  - observation: 4012368;
  - source concept 4149860 Tenesmus, stored with condition_concept_id 0 (achilles 425 and 1900, ext06).

  The spec_start sets catch them:
  - 4012551 is in s3_16 through 4167250 and is excluded from s3_12 (vocabulary check);
  - 4178904 is an ancestor, not a descendant, of 437663, so the symptom Fever and the sign Fever do not mix.
- **Signs:** the sets catch the Yes concepts of R2 and none of the normal-finding or 4189457 negations.
- **Sepsis:** 132797 (1899 persons); Septic shock 196236 is separate (377).
- **Scores:** Charlson 42538860 (3855 persons, 0 to 15), SOFA 1616852 (3094 persons, 0 to 17), qSOFA 1616732 (3855 persons, 0 to 3); all in value_as_number (achilles_results_dist 1815).
- **Comorbidity and risk-factor rows kept:** s3_34, s3_37 to s3_42, s3_44, s3_47 to s3_50, s3_59, s3_62, s3_65, s3_71, s3_74 and s3_75. An upward search through the vocabulary from every 1340204 / 1340216 / 1340218 value in 822 shows that each value falls only under its own row's ancestor, or under none: 319835 under 316139, 381316 under 381591, 255573, 4267414 under 439727. Values under 4322976 Procedure matter only to s3_65, which uses 4322976 itself and not its descendants. So the attribute and value sets catch the observed pairs, and no answer of another item falls under them. The other branches of s3_59 and s3_71 (3019044, 8715 or 4138933 as observation_concept_id) have no records in achilles 800, so their date windows never apply.
