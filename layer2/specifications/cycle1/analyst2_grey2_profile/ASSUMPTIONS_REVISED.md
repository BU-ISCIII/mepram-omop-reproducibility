# Global decisions revised with the aggregated profile

This file amends spec_start/ASSUMPTIONS.md; sections not mentioned stay valid. Citations as in CHANGES.md.

## R1. Representation observed in the instance (used to check every query)
| eCRF content | Pattern in the instance | Evidence |
|---|---|---|
| ED visit, index date | one VISIT_OCCURRENCE 9203 per person; observation period = 365 days before the visit up to the visit end | AR 200, 201, 105, 213 |
| Symptoms (33) | CONDITION_OCCURRENCE with visit, no status; tenesmus = concept 0 + source 4149860; pollakiuria = OBSERVATION 4012368 | AR 400, 425, 1900, 800; E05 |
| Signs (36, 38, 40, 42, 44) | CONDITION_OCCURRENCE of the abnormal finding; "No" = a normal finding (4337838, 4297303, 4049362, 4065875) or, for hypoxaemia, OBSERVATION 4189457 Clinical finding absent + 437390 | AR 400, 822 |
| Altered mental status (59) | OBSERVATION 436222 with value 436222 (Yes) / 4189457 + 436222 (No) | AR 822 |
| Sepsis, septic shock | CONDITION_OCCURRENCE 132797 / 196236 with visit, no status | E05 |
| Site of infection (45) | CONDITION_OCCURRENCE with status 32890, 12 concepts, one per person | AR 414, E05, E04 |
| Comorbidities (10–27, 29), item 30, cancer type (21), liver type (26) | OBSERVATION 1340204 + value (Yes) / 40481925 No history of clinical finding + value (No) | AR 822 |
| Devices and dialysis (66–73) | OBSERVATION 1340204 + procedure (Yes) / 4166732 No history of procedure + procedure (No) | AR 822 |
| Windowed items (60–65) | OBSERVATION 1340218 (1 year) or 1340216 (1 month) + event (Yes) / 4166732 + event (No) | AR 822 |
| Over 65 (8) | OBSERVATION 4010349, no value, Yes only | AR 800, 822 |
| Charlson, SOFA, qSOFA | MEASUREMENT 42538860, 1616852, 1616732, value_as_number | AR 1800, 1815 |
| Blood culture (93–99) | MEASUREMENT 3023368 (3009171 for fungi), value 9191/9189 → SPECIMEN 4001225 (field 1147049); organism OBSERVATION → culture (1147138); MDRO flag 37017134 (9191/9189) and [Susceptibility] tests (45878594 Resistant) → organism (1147165) | E01, E02, AR 1822 |
| Previous infection (74–80) | CONDITION_OCCURRENCE without visit or status; FACT_RELATIONSHIP "Has causative agent" to organism OBSERVATIONs; culture 3002619 on 4048506 Specimen; flag linked to the organism | E03, E05, E02 |
| Previous colonisation (81–87) | OBSERVATION 4280828 without visit; FACT_RELATIONSHIP to the organism | E03, E05 |
| Antibiotics (89, 92) | DRUG_EXPOSURE by ingredient, source = ATC. Empirical: with visit, in EPISODE 32533, FR "May treat" to the site. Previous: without visit | E03–E06 |

## R2. Changed global decisions
- **G6 (episode versus history).** The stated deviation from E10 is withdrawn for conditions, drugs and blood cultures:
  - conditions: presenting episode = status 32890 (site) or visit present; history = no visit and no status;
  - drugs: previous = no visit and not in the ED Disease Episode;
  - blood-culture records: identified by the blood test concept or blood specimen, with no date window.
  - The other date rules of G6 (s3_66 strictly before index; s3_72 window; antibiotics ≤ index + 365) stay as ROWS defines them.
- **G3 (breadth rule) extended.** Generic History of event 1340204 carries comorbidities, item-30 causes, item-21 cancer types, item-26 liver types and devices. Hence:
  - symptom rows do not accept values under history attributes when their set catches such values (s3_19);
  - neoplasia uses the exact item-20 concepts (s3_36);
  - windowed items accept only windowed attributes (s3_68, s3_70).
- **G11.** Unknown site = exact 432250 with status 32890, because each patient has exactly one status-32890 record.
- **G12.** Antibiotics are now separated by links (visit, EPISODE_EVENT), not by route or date.
- **s3_06** uses item 8 only (no computed age).

## R3. Decisions confirmed and kept
- **G1 index date** (single 9203 visit).
- **Sepsis** = 132797.
- **Score files**, including qSOFA through 1616732.
- **age.sql:** no recorded age exists, so the age is computed from PERSON.
- **Windowed rows** s3_59, s3_62, s3_65 and s3_71: the values 8715, 4004517 and 4138933 appear only under the correct windows.
- **Device rows** s3_63, s3_64, s3_67 and s3_73–s3_76.
- **s3_66:** previous infection dated before index → FR → organism ← flag 9191, within the 3 hops.
- **s3_72:** carrier observation dated in the window.
- **Symptom, sign and comorbidity sets:** the closure check found no profile concept inside them other than the intended ones, except the cases changed. Some concepts are caught but subtracted as designed:
  - 4012551 Renal angle pain falls under s3_16 and is subtracted from s3_12;
  - 4328373 PUO is subtracted from s3_09 and s3_29;
  - 4246127 liver cancer is subtracted from s3_43;
  - 437233 myeloma is subtracted from neoplasia.
- **s3_35 and s3_43** keep their sets. They also catch item-30 or item-26 values (4239314; 194990, 200763, 201612, 4267417, 4012113), but those items are filled only for patients whose item 29 or item 25 is Yes, and the Yes/No records of 4242843 and 194984 cover all 3,855 patients.
- **Negations:** 40481925, 4166732, 4189457 and 4168192, the normal findings, and value 9189 are outside every HIST/PRESENT list and concept set (G5 adequate).

## R4. Vocabulary checks for this revision
- **Closure.** I collected the concepts of AR 400, 600, 700, 800, 822, 1800 and 1822 and E01, computed their full ancestor sets by breadth-first search on `concept_ancestor_direct.tsv` (gawk, in memory), and intersected them with all ids used in spec_start. Findings:
  - 139750, 141232 and 138996 lie under 4316083;
  - 4120445 and 4208341 lie under 37204304;
  - 4188466 lies under 4301351, but not under 4003037 or 40492327;
  - 4193176 lies only under 432250;
  - 442793 is not under 201820 (not needed: the 201820 Yes/No records cover all patients);
  - all drug ingredients are under ATC J except 1797258 cilastatin, whose source 21602925 is.
- **Culture tests:** 3023368 is a child of 1092812 and 3009171 of 1092738.
- **Field concepts:** 1147049 specimen.specimen_id, 1147138 measurement.measurement_id, 1147165 observation.observation_id, 1147094/1147707 drug_exposure.drug_exposure_id.
- **Status and episode concepts:** 32890 Admission diagnosis (Condition Status); 32533 Disease Episode.
- **Site concepts** (all standard SNOMED Disorders): 4028389, 4028062, 3655135, 81902, 4028265, 4029043, 4028070, 4181811, 4181583, 4193176, 4193182, 432250.
