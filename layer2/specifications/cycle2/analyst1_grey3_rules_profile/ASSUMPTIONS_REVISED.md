# Revised global assumptions

This file holds only the global decisions that the ETL basic rules and the profile changed or confirmed. spec_start/ASSUMPTIONS.md and RATIONALE_1-4.md stay valid for the unchanged files. For the changed files, the entries below and spec/CHANGES.md replace their spec_start rationale.

## RA1. Index date and visits
- P2: one VISIT_OCCURRENCE per person, 9203 Emergency Room Visit, visit_start_date = item 2. P3: the observation period starts 365 days before the index date.
- Profile: achilles 200/201 (9203: 3855 persons, 3855 records); achilles 105 (observation period length 365 to 372 days).
- cohort.sql uses the 9203 visit start, with fallback observation_period_start_date + 365.
- The unchanged files keep spec_start's index logic (earliest ER visit first). Under P2 it gives the same date.

## RA2. Microbiology chain (cohort BC+, isolates, phenotypes)
- **Blood culture.** A culture MEASUREMENT linked by measurement_event_id (meas_event_field_concept_id 1147049) to a SPECIMEN with specimen_concept_id 4001225 (M1, M6, E9). Blood cultures are the only cultures with 4001225. The test concept does not always name the specimen (protozoa 3048173, no-organism 3024461), so it is not used.
- **BC+ and isolates.** Item 95 = Yes is value_as_concept_id 9191 (M1). Every such measurement is one isolate, whatever its date.
- **Organism.** The OBSERVATION whose observation_event_id is the culture measurement_id, with obs_event_field_concept_id 1147138 (M2). A record without organism has 4259632. If V2 produced several organism rows for one record, the lowest concept_id is used, so the isolate is not duplicated.
- **MDRO.** OBSERVATION 37017134 with value 9191, linked by 1147165 to the organism observation (M3).
- **Phenotypes.** MEASUREMENT of one of the 12 susceptibility tests present in the instance, value 45878594, linked by 1147165 to the organism observation (M4).
- Profile: ext01, ext02, ext04, achilles 1800/1822/1826.
- spec_start assumed organism-valued culture rows and long test lists. Those branches are not needed (E7).

## RA3. Site of infection (s3_79 to s3_90)
- S1: the site is the only CONDITION_OCCURRENCE with condition_status_concept_id 32890 (Admission diagnosis). An empty site is loaded as Unknown with the same concept.
- Profile: achilles 414 (3855 records with 32890); ext05 (12 concepts with 32890, n_records = n_persons for each, persons summing to 3855).
- So every row is "status 32890 and the exact site concept" (E10). Item 45 value to concept: 1 = 4028389, 2 = 4028062, 3 = 3655135, 4 = 81902, 5 = 4028265, 6 = 4029043, 7 = 4028070, 8 = 4181811, 9 = 4181583, 10 = 4193176, 11 = 4193182, 12 = 432250.
- Exact concepts, not descendants: several site concepts descend from others (3655135 from 4028062; all from 432250), and S1 gives one concept per answer.
- spec_start's date "rule Y" and the complement for Unknown are no longer used.

## RA4. Previous events
- P5: only previous infections, colonisations and antibiotic treatments have visit_occurrence_id NULL.
- L1: a previous infection is a CONDITION_OCCURRENCE without visit or status; an empty syndrome is 4327875 with condition_source_value NULL.
- L2: a colonisation is a carrier OBSERVATION linked by FACT_RELATIONSHIP (44818768/44818866) to the organism observation of its chain.
- D1/D2: previous antibiotics have no visit; empirical ED antibiotics have the ED visit and start on the index date.
- Profile: ext05 (no-visit conditions are all infection syndromes; 4280828 has no visit; drug exposures split by visit); ext03 (condition-organism and carrier-organism pairs).
- s3_61 and s3_69 were rewritten on this basis.
- s3_60, s3_66 and s3_72 are kept: their spec_start logic already gives the rule-based result. s3_60 counts no-visit records up to index + 365 and excludes the ED records dated on the index date. s3_66 follows MDRO observation, then organism observation, then FACT_RELATIONSHIP to a condition dated before the index date (4327875 is in its infection set). s3_72 dates carrier records in [index - 365, index].

## RA5. History items (comorbidities and risk factors)
- H2: Yes = OBSERVATION with 1340204 or a time-qualified descendant as attribute, and the item concept as value. H3: No = 40481925 / 4166732 with the same value.
- achilles 822 shows Yes + No records summing to 3855 for every single-concept item. This identifies the item concept: 201820, 4242843, 46271022, 319835, 255573, 381316, 321052, 4182210, 194984, 4329847, 432571, 317510, 255334, 4027663, 4267414, 374022, 443392 (item 20), 8715 (1340218 = item 60, 1340216 = item 61), 4138933, 4301351, 37204304, 4004517, 4214115, 36715149, 37204303, 4145884, 4120120, 4324124, 4188466, 4227418.
- Where an open-code item writes descendants of another item's concept, the exact item concept is used or the intruding branch is removed:
  - item 21 cancer types under 443392, 432571, 317510 and 194984 (s3_36, s3_45, s3_46, s3_43);
  - item 30 causes under 433740 (s3_35).
- Checked by computing the closure of concept_ancestor_direct. The item 30 values 4208341 and 4120445 descend from 37204304/4301351. 4145884, 4188466 and 4004517 descend from 4301351, and 4214115 and 4227418 from 37204303. s3_64, s3_68 and s3_70 are not affected, because spec_start uses those concepts without descendants. They are kept.

## RA6. Negations
- H3 negation rows (40481925, 4166732, 4189457, 4168192) are never in an attribute set of the unchanged queries.
- concept_ancestor_direct confirms none of them descends from 1340204: 40481925 is a child of 4189457, and 4166732 is a child of 4168192. Sepsis and septic shock have no negation rows (S2).
- H5 "normal" sign findings (4297303, 4049362, 4065875, 4337838) are not in any sign set (checked by closure).

## RA7. Vocabulary collisions found and fixed
- 4012551 Renal angle pain descends from 200219 Abdominal pain. It is removed from s3_12.
- 4246127 Malignant neoplasm of liver descends from 194984 Disease of liver. Neoplasms are removed from s3_43.
- No condition concept present in the instance (symptoms, signs, sepsis, septic shock, infections) descends from any comorbidity or risk-factor root used by the unchanged queries (closure check). Their condition branches are harmless and are kept.

## RA8. Confirmed and kept
- **Symptoms:** 437663, 312437, 254761, 441408, 197684, 196523, 4012551, 77074, 31967, 4316083, 378253, 4182327, 4077967. Pollakiuria is OBSERVATION 4012368. Tenesmus is condition concept 0 with source concept 4149860 (ext06, achilles 425).
- **Signs (H5):** 444070, 437390 (absent via 4189457), 317002, 4178904 (item 36 = 2), 317376, 435371. Altered mental status is OBSERVATION 436222.
- **Scores:** 42538860, 1616852, 1616732, all with value_as_number (achilles_results_dist 1815).
- **Age and over 65:** P1 (item 4 not loaded; 4010349 equals computed age >= 66).
- **Sex:** gender 8507.
- These all match the spec_start concept sets, so those files are unchanged.
