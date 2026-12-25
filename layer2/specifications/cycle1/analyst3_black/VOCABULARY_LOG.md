# VOCABULARY_LOG

**Source:** the vocabulary TSV files in analyst3_black/vocabulary (release v5.0, 27-AUG-25): concept, concept_relationship, concept_ancestor_direct and concept_synonym.

**Method**
- grep and awk with LC_ALL=C; grep -P does not work in this locale.
- Exact-name matching on concept_name ($2), with domain and standard filters.
- Descendant closures were computed with an awk breadth-first search over concept_ancestor_direct, used to test whether a concept lies under a candidate anchor.
- "Maps to" and "Maps to value" were read from concept_relationship.
- No other site or source was used.

## 1. Cohort, visits, index
- Searched visit concepts 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, 9201 Inpatient Visit and 32037 Intensive Care.
- Searched Sepsis 132797 and Septic shock 196236. 196236 is not under 132797, but some septic-shock variants are, so desc(196236) is excluded explicitly.
- Searched condition status 32906 Resolved condition.

## 2. Negation, positivity, directions, units (A7, A8)
- Searched Yes/No, Absent/Present, Negative/Positive, Not detected/Detected and Normal answers in SNOMED, LOINC and Meas Value. This gave the NEG list (29 ids) and the POS list (11 ids) in ASSUMPTIONS.
- Direction answers:
  - high: 4328749 and 45876384 High, 4084765 Above reference range, 4124458 Raised, 1620380 Elevated;
  - low: 4267416 and 45881666 Low, 4083207 Below reference range, 4053347 and 1990315 Decreased.
- Units: 9289 degree Fahrenheit; 586323 and 8653 degree Celsius.

## 3. Symptoms (item 33)
- Exact-name searches and hierarchy checks:
  - 437663 Fever; under it are 4328373 Pyrexia of unknown origin and 4260205 Hyperpyrexia;
  - 312437 Dyspnea; 317376 Tachypnea is not under it;
  - 254761 Cough; 200219 Abdominal pain, under which are 4012551 Renal angle pain and 4167250 Renal pain, while 4152353 Loin pain and 4090433 Flank pain are not;
  - 441408 Vomiting; 197684 Dysuria; 196523 Diarrhea; 77074 Pain of joint; 31967 Nausea; 378253 Headache; 4182327 Rib pain.
- 4012368 Increased frequency of urination: synonym "Pollakiuria", Observation domain.
- 4316083 Skin lesion and 37018424 Lesion of skin and/or skin-associated mucous membrane. Cellulitis is not under 4316083.
- 4077967 Lesion of mucosa.
- Tenesmus: 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder are standard. 4149860 Tenesmus is non-standard and has no "Maps to", so it is used as a source concept (E2).
- Attributes searched: chief complaint, symptom and problem concepts (3019237, 37158808, 37158809, 46234707, 46234710, 3013360, 3025141, 4206460, 46234711).

## 4. Signs and vital signs (items 36 to 44, 59)
- 444070 Tachycardia; 437390 Hypoxemia; 4306572 Hypoxia; 40493512 Oxygen saturation below reference range (Measurement); 317002 Low blood pressure; 317376 Tachypnea; 436222 Altered mental status (Observation).
- Considered and not used: 40481424 Decreased level of consciousness and 4268911 Disorientated.
- 4178904 Body temperature above reference range is the parent of Fever. 37162916 Hyperthermia is under 4178904 but not under Fever. 3661548 Body temperature below reference range includes 435371.
- LOINC answers: 45876625 Hypotension, 45879564 Tachypnea, 45883922 Hypoxia, 45881443 Confusion.
- Vital-sign measurement concepts:
  - temperature: 3020891, 4302666, 3006322, 3025085, 3022060, 3025163, 3025926, 4174894, 21490590, 3007416, 3025704;
  - heart rate: 3027018, 4301868, 3001376, 21490872, 4224504;
  - respiratory rate: 3024171, 4313591;
  - systolic blood pressure: 3004249, 4152194, 4217013, 21490779;
  - mean arterial pressure: 3027598, 4239021;
  - SpO2: 3013502, 3016502, 40762499, 4196147, 4011919, 4096101, 4098046, 40762508.

## 5. Scores and age
- Charlson: 42538860 Charlson Comorbidity Index; 715970 Age-adjusted Charlson comorbidity Index.
- SOFA: 1616852 SOFA Total Score; 36684937 Sequential Organ Failure Assessment; 1616328 Sequential Organ Failure Assessment SOFA.
- qSOFA: 1616732 Quick SOFA score; 506600 qSOFA.
- Age: 3022304 Age; 3007191 Age - Reported; 4265453 Age (Meas Value).
- Gender: 8507 MALE.

## 6. Comorbidities (items 10 to 30)
- Anchors verified by name: 201820, 4242843, 4153516, 4157007, 433740, 4140977, 4239314, 443392, 438112, 4147164, 432851, 439392, 46271022, 198185, 316139, 319835, 4186898, 4063381, 255573, 255841, 317009, 256449, 4119786, 4179670, 381591, 321052, 4182210, 194984, 4329847, 432571, 317510, 255334, 253549, 4179877, 134442, 40352976, 80182, 80800, 80809, 4027663, 439727, 4267414, 374022, 4065756, 192606.
- Direct children were listed for 201820, 4242843, 4153516, 433740, 46271022, 4063381, 4186898, 255334, 253549, 4027663, 374022, 321052, 4179877 and 4140977.
- Hierarchy findings:
  - AIDS 4267414 is under 433740, 4140977 and 439727.
  - Multiple myeloma 437233 is under 4147164.
  - End-stage renal disease 193782 is under CKD; TIA 373503 is under cerebrovascular disease.
  - Gestational diabetes 4024659 is under 201820.
  - COPD and asthma are not under 4186898.
  - 4063381 includes chronic sinusitis, rhinitis and pharyngitis.
  - SLE 257628 and Sjögren 254443 are under 255334; systemic sclerosis 134442 is not.
  - Hemiparesis 4065756 is not under 374022.
- Liver:
  - 201901 Abscess of liver is under 194984 but not under 432250.
  - Liver neoplasms 201519, 4001171 and 4246127 are under 194984 through 4130518 Neoplasm of liver.
  - Hemochromatosis (4163735, 4148231) is not under 194984.
  - The intersection of desc(194984) and desc(432250) was listed; it contains viral hepatitis and infectious liver disorders.
- Immunosuppression name search ("immunosuppress", "immunocompromis") found 4157007, 4153516, 4242843, 46271893 and 44805761 "Immunosuppression resolved" (not used). desc(4140977) contains the secondary immunodeficiencies and many "with AIDS" concepts.

## 7. Risk factors (items 60 to 91)
- **Timed history concepts:** 1340204 History of event; 1340205 to 1340215 "longer than"; 1340216 to 1340226 "within" (1 month, 1 week, 1 year, 10 years, 2 months, 2 weeks, 3 months, 3 weeks, 3 years, 5 years, 6 months).
- **Hospitalisation:**
  - 8715 Hospital admission and 4205408 Inpatient stay (Observation);
  - 765465 "Hospital inpatient stay within past 30 days" (non-standard), which maps to 1340216 plus 4205408;
  - LOINC 3019044 History of Hospitalization, 3015896, 1002132 Hospitalized in the last 6 months, 3044666 Number hospital admissions in last 90 days.
- **ICU:** 4138933 Admission to intensive care unit; visit 32037 Intensive Care.
- **ATC:** 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (code J) and 21602796 J01.
- **Devices.** Exact-name and substring searches covered catheter, cannula, shunt, valve, nasogastric, indwelling and colonisation concepts.
  - Standard device concepts: 4124377, 4179206, 4161814, 4121349, 4070667, 4035421, 4145656, 4063122, 4107114, 4102679 and other valve prostheses, 4060422 Catheter.
  - "In situ" and "presence of" concepts are non-standard. Their mappings:

| Source concept | Maps to (with value) |
|---|---|
| 40486191 | 1340204 + 4052413 |
| 40491445, 3558697 | 1340204 + 4214115 |
| 44809276 | 1340204 + 4322380 |
| 4208026, 3564680 | 1340204 + 36715149 |
| 42709970, 3558950 | 1340204 + 4227418 |
| 45763675 | 1340204 + 4188466 |
| 42539099 | 1340204 + 4145884 |
| 35225415 (Z95.2) | 42538119 |
| 35225434 (Z98.2) | 1340204 + 40492327 |
| 4265443 Device in situ | 1340204 + 37204303 |
| 1576301, 45547380, 1576302 (Z96.8, Z97) | 1340204 + 37204304 |
| 35225436 (Z99.2) | 4019967 |
| 4058419 History of surgery | 1340204 + 4301351 |

- **Hierarchy checks for devices and dialysis:**
  - 4322380 is under 4214115; 4052413 is not.
  - 4145884 is under 4301351, 37204304 and 4145119.
  - 4120120 is under 4146536; 4324124 is not.
  - 40480136 and 40482357 are under 4019967, which is under 437758.
  - desc(4214115) holds 50 concepts and was listed; it contains no venipuncture.
- **Dialysis:** 4120120 Hemodialysis, 4324124 Peritoneal dialysis, 4146536 Renal dialysis, 4019967, 40480136, 40482357.
- **Surgery:** 4301351 Surgical procedure (75,335 descendants); 37204303 Insertion procedure; 37204304 Implantation procedure; 40481840 Arthroplasty; 4145119 Heart valve replacement.
- **Infection and MDR:**
  - 432250 Infectious disease; site anchors were tested for membership. Cholangitis 195856, Cellulitis 435613, Pyrexia of unknown origin 4328373 and Bacteremia 132736 are not under 432250.
  - Carriers: 4280828 Carrier of infectious organism and its children 4160859, 4160574, 35621751, 1243997, 4015842, 44783356; 4106092 Carrier of disorder.
  - Colonisation concepts: 36684426, 36684433, 37157406, 37174492, 37174493, 40488480.
  - MDR: 37017134, 45770553, 37018321, 37018324, 37016308, 36307673, 1621092, 21491103.
  - The resistant-infection name search found 37016308, 4249827, 37394537, 44806682, 440940, 4228938, 4260333, 37016724 and others; 4326837 (mycobacteria) was excluded.
- **CDM field concepts** for links (vocabulary CDM, class Field): 1147049, 1147082, 1147094, 1147115, 1147127, 1147138, 1147165 and the 11476xx/11478xx duplicates. They are resolved by name.

## 8. Blood cultures, organisms, phenotypes (items 93 to 99)
- Culture tests:
  - blood-named LOINC and SNOMED tests: 3023368, 3005745, 3006673, 3027095, 3027759, 3017348, 3024543, 3017879, 3004730, 3007827, 3049876, 3053320, 3045060, 3045264, 3009171, 1470017, 1469621, 1175303, 1175306, 1175374, 1175589, and desc(4107893);
  - generic culture tests: the gcu list in RATIONALE_1.
- Specimen: 4001225 Blood specimen.
- Organisms: 4259632 Organism; species 4011683, 4209452, 4149419, 4198675, 4321152; Enterobacterales 4166716.
- Susceptibility: LOINC antibiotic tests for the 12 phenotype drugs; Resistant 4148441 and 45878594.

## 9. Site of infection (item 45)
- Anchors verified by name:
  - 4175297, 255848, 4028389, 4170143;
  - 4028062, 196152;
  - 3655135, 195856, 192956;
  - 81902, 198199, 4311853;
  - 4028265, 4119460, 4134889;
  - 201093, 4320030, 435613;
  - 4028070, 435785;
  - 4181811, 4149606, 42537216, 42537043, 1077006;
  - 4181583, 4044878, 4283893, 4226263;
  - 72410, 141663, 4262590;
  - 4129391, 199067, 4060296;
  - 4327875, 44790687, 4328373.
- Overlaps found:
  - 3655135, 198199 and 4311853 are under 4028062;
  - 42537216 and 42537043 are under 4028265;
  - viral hepatitis is under both 194984 and 4028062.
- These overlaps were resolved by rank.
