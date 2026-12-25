# RATIONALE: rows s3_06 to s3_57

Global rules are in ASSUMPTIONS.md (G1-G16). Entries for a family of rows built from one shared template give the shared parts once, in a "Family" section. The row entries then give only what is specific to the row.

Abbreviations:
- **desc** = descendants through CONCEPT_ANCESTOR, the concept itself included.
- **LA** = LOINC answer (domain Meas Value), always used without descendants.
- **NEG** = the negation set of G7.
- **ac** = the current-episode attributes of G6.

---

## s3_06 Over 65
**Representation.**
- Age is computed exactly as in age.sql:
  - first, recorded age (value_as_number of 3022304 Age 30525-0, 4314456 Current chronological age, 3007191 Age - Reported 21612-7 or 3023631 Age calculated 29553-5, in OBSERVATION or MEASUREMENT), values 0-120, the one closest to index_date;
  - else completed years at index_date from PERSON birth_datetime, then birth year/month/day, then year_of_birth.
- The row is age >= 66.
- No time window apart from the index date.

**Alternatives.**
- A stored item 8 flag was not looked for: item 8 is derived from item 4, and rows.csv defines the row in completed years (E11).
- Rejected: >= 65 (the row says 66 or more).

**Basis.** E11; G2, G12.

**Main risk.** A ±1 year error at the birthday when only year_of_birth is populated.

**Confidence.** high.

## s3_07 Men
**Representation.** PERSON.gender_concept_id = 8507 MALE. Every PERSON row has it (the field is required).

**Alternatives.** An OBSERVATION of sex was rejected: CDM conventions put sex in PERSON.

**Basis.** CDM v5.4 PERSON convention.

**Main risk.** gender_concept_id left at 0 with only gender_source_value filled. In that case the patient is not counted.

**Confidence.** high.

---

## Family ED findings (s3_09 to s3_32): shared parts
**Concept set (G4, nearest root).**
- The roots of the 23 rows (symptoms of item 33, signs of items 36, 38, 40, 42, 44 and 59) form one ranked classification.
- Each descendant (desc of a d=1 root, or a d=0 LOINC answer at level 0) goes to the row whose root is nearest by min_levels_of_separation. Ties go to all tied rows; for example a "nausea and vomiting" concept at equal distance counts in both s3_13 and s3_18.
- Descendants of these roots are then removed:
  - 432250 Infectious disease and 438112 Neoplastic disease;
  - 4328373 Pyrexia of unknown origin (item 75 option 14);
  - the comorbidity roots 201820, 4242843, 433740, 46271022, 316139, 4186898, 255573, 4063381, 381591, 321052, 4182210, 194984, 4329847, 255334, 4027663, 374022.

**Tables.**
- CONDITION_OCCURRENCE.condition_concept_id in the set.
- MEASUREMENT.measurement_concept_id in the set, not negated (the value or qualifier is not in NEG).
- OBSERVATION, not negated (G7), in either shape: observation_concept_id in the set (event shape), or observation_concept_id in ac with value_as_concept_id in the set (attribute shape).
- History attributes are not accepted: item 33 records the current presentation.

**Time window.** None. The eCRF has no other source for these concepts once the exclusions above are applied (E7).

**Alternatives.**
- Covered:
  - the finding stored as a condition, as an Observation-domain finding, or as an LA answer to a symptom, chief complaint or finding question;
  - Measurement-domain findings.
- Rejected:
  - text matching on source values (E1);
  - numeric thresholds on items 35, 37, 39, 41 and 43 (G14);
  - a date window, because none is needed to separate sources (E7).

**Basis.** E1, E3, E5, E6, E7, E11; G4, G6, G7, G14.

**Shared risks.**
- A finding recorded only under a diagnosis concept (for example "Urinary tract infection" in place of dysuria) is not counted. This is intended.
- A concept that sits under two roots counts only for the nearest one.
- Sign rows: if the ETL stores only the raw vital-sign numbers and not the item 36-44 flags, they find nothing.

**Signs (s3_26 to s3_32) add a vital-sign branch.** MEASUREMENT of a vital-sign test whose value_as_concept_id is either:
- an interpretation: High (4328749 High, 45876384 High LA, 4155142 Abnormally high) or Low (4267416 Low, 45881666 Low LA, 4155143 Abnormally low); or
- the finding concept itself.

value_as_number is not used.

## s3_09 Fever (symptom, item 33 = 1)
**Representation.**
- Roots: 437663 Fever (SNOMED 386661006, desc yes); 45878866 Fever (LA7435-6, no desc).
- By the nearest-root rule, Fever and its descendants stay here. The exception is 4141062 "Fever greater than 100.4 Fahrenheit", a child of Fever that is a level-0 root of s3_29.
- Fever concepts that belong to the exclusion roots are removed: infectious fevers, PUO, and fever-related concepts under immunodeficiency.

**Alternatives.** 4178904 "Body temperature above reference range" (the parent of Fever) is rejected here: it is the root of the sign row s3_29 (item 36 = 2).

**Main risk.** The ETL uses 437663 Fever for both item 33 = 1 and item 36 = 2. Sign-only patients would then show here, and s3_29 would lose them.

**Confidence.** medium.

## s3_10 Shortness of breath (item 33 = 3)
**Representation.**
- 312437 Dyspnea (267036007, desc).
- LA 45882679 Shortness of breath (LA17001-1) and LA 21498684 Dyspnea (LA17611-7).
- "Dyspnea with AIDS" 4228754 is removed by the 433740 exclusion.

**Alternatives.** Respiratory distress or tachypnoea are kept apart: tachypnoea is its own sign row (s3_30).

**Main risk.** Dyspnoea recorded under a respiratory-failure concept that is not under 312437.

**Confidence.** medium-high.

## s3_11 Cough (item 33 = 2)
**Representation.**
- 254761 Cough (49727002, desc).
- LA 1989721 Cough (LA16122-6).
- Chronic-cough concepts that lie under chronic lung disease are removed (exclusions 4186898 and 4063381).

**Alternatives.** Haemoptysis and sputum production are not added: they are not item 33 options.

**Main risk.** Low. A productive-cough concept outside 254761 would be missed.

**Confidence.** medium-high.

## s3_12 Abdominal pain (item 33 = 11)
**Representation.**
- 200219 Abdominal pain (21522001, desc).
- LA 45877062 Abdominal pain (LA15468-4).
- Renal, loin and flank pain concepts go to s3_16 by the nearest-root rule, wherever SNOMED places them below abdominal pain.

**Alternatives.** Rejected: right upper quadrant findings as a separate biliary signal (that is the site item).

**Main risk.** A pain concept placed under both roots at equal distance counts in both rows.

**Confidence.** medium-high.

## s3_13 Vomiting (item 33 = 10)
**Representation.**
- 441408 Vomiting (422400008, desc).
- LA 45876723 Vomiting (LA15099-7).

**Alternatives.** None needed. Combined "nausea and vomiting" concepts follow the tie rule.

**Main risk.** Low.

**Confidence.** high.

## s3_14 Dysuria (item 33 = 5)
**Representation.**
- 197684 Dysuria (49650001, desc).
- LA 21499235 Dysuria (LA17661-2).

**Alternatives.** Rejected: urinary tract infection concepts (site item; excluded under 432250).

**Main risk.** Low.

**Confidence.** medium-high.

## s3_15 Diarrhoea (item 33 = 12)
**Representation.**
- 196523 Diarrhea (62315008, desc).
- LA 45884747 Diarrhea (LA15424-7).
- Infectious diarrhoeal disorders under 432250 are removed.

**Alternatives.** Rejected: gastroenteritis diagnoses.

**Main risk.** The ETL maps the symptom to an infectious diarrhoea concept, which would then not be counted.

**Confidence.** medium-high.

## s3_16 Pain in the renal fossa (item 33 = 8)
**Representation.** All roots take desc:
- 4167250 Renal pain (274279008);
- 4152353 Loin pain (271857006);
- 4090433 Flank pain (247355005);
- 4012551 Renal angle pain (102831002);
- 4010657 Renal angle tenderness (102830001).

No LA answer exists.

**Alternatives.** SNOMED has no exact term for this symptom, so all five standard renderings are covered. Rejected: Abdominal pain, which is too broad.

**Main risk.** The ETL picks a different term, such as back pain or costovertebral angle pain, outside these five roots.

**Confidence.** medium-low.

## s3_17 Joint pain (item 33 = 16)
**Representation.** 77074 Pain of joint (57676002, desc). No LA answer.

**Alternatives.** Rejected: Arthritis and arthropathy, which are diagnoses.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_18 Nausea (item 33 = 9)
**Representation.**
- 31967 Nausea (422587007, desc).
- LA 45882288 Nausea (LA15098-9).

**Alternatives.** Combined concepts follow the tie rule.

**Main risk.** Low.

**Confidence.** high.

## s3_19 Skin lesions (item 33 = 13)
**Representation.**
- 4316083 Skin lesion (95324001, desc). No LA answer.
- Infectious skin lesions are removed (cellulitis and abscess fall under 432250, and belong to site s3_84).
- About 19 concepts that also lie under comorbidity roots are removed: AIDS-related rash, lupus rash, purpura and Fabry-related concepts among them.

**Alternatives.** Rejected: rash concepts outside 4316083, to stay with a single standard root (E7).

**Main risk.**
- A "rash" or "eruption" concept outside 4316083 is missed.
- The breadth of the root makes over-counting likely.

**Confidence.** medium-low.

## s3_20 Cephalalgia (item 33 = 15)
**Representation.**
- 378253 Headache (25064002, desc).
- LA 45883730 Headache (LA15903-0).
- 37110241 "Stroke co-occurrent with migraine" is removed (it lies under 381591).

**Alternatives.** None.

**Main risk.** Migraine history recorded without a date counts (there is no time window).

**Confidence.** medium-high.

## s3_21 Rib pain (item 33 = 4)
**Representation.** 4182327 Rib pain (297217002, desc). No LA answer.

**Alternatives.** Rejected:
- Pleuritic pain and Chest wall pain. They are broader, and their meaning differs from item 33 option 4.
- Chest pain, which is too broad.

**Main risk.** The ETL renders "dolor costal" as pleuritic or chest wall pain, which this row misses.

**Confidence.** medium-low.

## s3_22 Pollakiuria (item 33 = 6)
**Representation.** 4012368 Increased frequency of urination (162116003, Observation domain, desc). No LA answer.

**Alternatives.** Rejected: urgency and nocturia, unless they lie under the root.

**Main risk.** The ETL uses a non-standard local term with no mapping.

**Confidence.** medium.

## s3_23 Mucous membranes lesions (item 33 = 14)
**Representation.** All roots take desc:
- 4318379 Disorder of mucous membrane (95351003);
- 442121 Mucosal ulcer (95356008);
- 37016130 Lesion of oral mucosa.

About 25 concepts that also lie under comorbidity roots are removed: chronic rhinitis, Barrett ulcer, and keratoconjunctivitis sicca in Sjögren among them.

**Alternatives.** Rejected: a narrower oral-only set. Item 14 does not restrict the site of the mucosa.

**Main risk.**
- 4318379 is broad (a disorder class), so over-counting is possible.
- Infectious mucositis (for example herpetic stomatitis) is removed by the 432250 exclusion.

**Confidence.** low.

## s3_24 Tenesmus (item 33 = 7)
**Representation.**
- 4120294 Anorectal tenesmus (302770003, desc).
- 37205044 Tenesmus of urinary bladder (784285002, desc).
- Source concept 4149860 Tenesmus (267053000, non-standard and deprecated, no 'Maps to'), read from condition_source_concept_id and observation_source_concept_id (E2, G9).

**Alternatives.** Rejected: text matching on source values.

**Main risk.** The ETL leaves the record with concept 0 and no usable source concept.

**Confidence.** medium-low.

## s3_26 Tachycardia (item 38 Yes)
**Representation.**
- 444070 Tachycardia (3424008, desc).
- LA 45877481 Tachycardia (LA17714-9).
- Vital branch: 3027018 Heart rate (8867-4) and 21490670 Heart rate Intra arterial line by Invasive (60978-4) with High, or with the finding as value.

**Alternatives.** Rejected: heart rate > 90 (G14).

**Main risk.** Descendants include tachyarrhythmia diagnoses (such as SVT). With no time window, a history of them is counted.

**Confidence.** medium.

## s3_27 Hypoxaemia (item 44 Yes)
**Representation.**
- Roots with desc: 437390 Hypoxemia (389087006), 4306572 Hypoxia (389086002), 40493512 Oxygen saturation below reference range (449171008, Measurement domain).
- LA 45883922 Hypoxia (LA17396-5).
- Vital branch: 3016502 (2708-6), 40762499 (59408-5), 3013502 (20564-1) and 4011919 Hemoglobin saturation with oxygen, with Low.
- Removed: chronic hypoxemic respiratory failure (chronic lung disease) and hepatopulmonary syndrome 4159144 (liver).

**Alternatives.** Rejected: SpO2 < 90% or pO2 thresholds (G14).

**Main risk.** Acute respiratory failure concepts outside these roots are missed.

**Confidence.** medium.

## s3_28 Hypotension (item 42 Yes)
**Representation.**
- 317002 Low blood pressure (45007003, desc).
- LA 45876625 Hypotension (LA7443-0).
- Vital branch, with Low: SBP 3004249 (8480-6) and 4152194; mean BP 3027598 (8478-0), 4108289 and 21490852 (76214-6); BP 4326744; DBP 3012888 (8462-4) and 4154790.
- Septic shock is under 432250, so it is removed.

**Alternatives.** Rejected: SBP <= 90 or 100 (G14). Septic shock is not used as a proxy (it is item 47).

**Main risk.** Orthostatic or drug-induced hypotension history is counted, because there is no time window.

**Confidence.** medium.

## s3_29 Fever (sign: hyperthermia > 38 ºC, item 36 = 2)
**Representation.**
- Roots with desc: 4178904 Body temperature above reference range (50177009), 37162916 Hyperthermia (1197782006).
- Level-0 roots: 4141062 Fever greater than 100.4 Fahrenheit (426000000, Measurement domain); LA 45879562 Hyperthermia (LA9540-1).
- Vital branch: temperature tests with High: 3020891 (8310-5), 3006322, 3025085, 3022060, 3025163, 3025704, 3025926, 46235152, 4302666, 4174894, 4188706, 4215364, 4218834.
- 437663 Fever is a child of 4178904, but it is a level-0 root of s3_09, so the nearest-root rule keeps it in s3_09.

**Alternatives.** Rejected:
- Temperature > 38 from item 35 (G14; E11 says follow item 36).
- Counting 437663 here: it would merge the symptom row and the sign row.

**Main risk.** High.
- If the ETL maps item 36 = 2 to Fever 437663, these patients land in s3_09.
- If it stores only item 35, this row is empty.

**Confidence.** low-medium.

## s3_30 Tachypnoea (item 40 Yes)
**Representation.**
- 317376 Tachypnea (271823003, desc).
- LA 45879564 Tachypnea (LA18267-7).
- Vital branch: 3024171 Respiratory rate (9279-1) and 4313591, with High.

**Alternatives.** Rejected: respiratory rate >= 22 (G14).

**Main risk.** The flag is stored only as a number.

**Confidence.** medium.

## s3_31 Altered mental status (item 59 Yes)
**Representation.**
- 436222 Altered mental status (419284004, Observation domain, desc).
- LA 45883054 Altered mental status (LA17392-4).
- No vital branch. Dementia concepts are removed (4182210).

**Alternatives.** Rejected: GCS < 15 (a score, not the item).

**Main risk.** Confusion or delirium concepts outside 436222 are missed.

**Confidence.** medium.

## s3_32 Hypothermia (item 36 = 1)
**Representation.**
- 3661548 Body temperature below reference range (846676008, desc; its only child is 435371 Hypothermia).
- LA 45884826 Hypothermia (LA9541-9).
- Vital branch: the s3_29 temperature tests, with Low.

**Alternatives.** Rejected: temperature < 36 from item 35 (G14).

**Main risk.** The flag is stored only as a number.

**Confidence.** medium.

---

## Family comorbidities (s3_34 to s3_50): shared parts
**Concept set (G4, plain descendants).**
- desc of the row roots, plus LA answers checked through 'Answer of', minus desc of the exclusions.
- Items 10-27 are independent Yes/No items, so the nearest-root rule is not used. A combined concept (for example CKD due to diabetes) counts in every row whose set holds it.
- Default exclusions:
  - 432250 Infectious disease: infections belong to the site and previous-infection items.
  - 438112 Neoplastic disease: tumours of an organ belong to item 20, not to the organ comorbidity.
- Row exceptions are listed in the row entries.

**Tables.**
- CONDITION_OCCURRENCE.condition_concept_id in the set.
- OBSERVATION, not negated (G7), in either shape: event shape, or value_as_concept_id in the set under one of these attributes:
  - desc(1340204 History of event);
  - 3001062 History of Past illness (11349-8);
  - 46235351 Comorbid condition (75618-9);
  - 36032409 Immune status (96381-9);
  - 21495004 Paralysis [Type] (80326-2);
  - 3001410 Primary diagnosis (18630-4);
  - the ac list.
- No MEASUREMENT branch: none of the roots is in the Measurement domain.

**Time window.** None. Comorbidities are the patient's background state (E4, E7).

**Alternatives.**
- Rejected:
  - Charlson-based inference;
  - ICD-10 ranges of items 21 and 26 matched by text;
  - drug proxies (for example insulin for diabetes), which are not the item (E11).

**Basis.** E1, E3, E4, E5, E6, E7, E11; G4, G6, G7.

**Shared risks.**
- A comorbidity recorded only in a table not read here.
- A combined Charlson LA answer used for another row.

| Row | Item | Roots (desc) | LA answers | Exclusions |
|---|---|---|---|---|
| s3_34 Diabetes | 27 = 1 or 2 | 201820 Diabetes mellitus (73211009) | 1620753 Diabetes with end organ damage (LA31451-0), 1620816 Diabetes without complications (LA31448-6), 1990377 Diabetes (Type I or II) (LA32902-1), 36210383 Diabetes mellitus (DM) (LA27539-8) | 432250, 438112 |
| s3_35 Immunosuppression | 29 Yes | 4242843 Immunosuppression (38013005), 433740 Immunodeficiency disorder (234532001) | 36032707 Immunosuppressed (LA31420-5; answer of 36032409) | 432250, 438112 |
| s3_36 Neoplasia | 20 = 2 or 3 | 438112 Neoplastic disease (55342001) | 1620406 Any tumor (LA31454-4), 1621181 Metastatic solid tumor (LA31457-7) | 432571 Malignant lymphoma, 317510 Leukemia, 432250 |
| s3_37 Chronic kidney disease | 19 Yes | 46271022 Chronic kidney disease (709044004) | 1990140 Chronic kidney disease (LA32626-6), 1472181 Renal Disease (LA34606-6) | 432250, 438112 |
| s3_38 Congestive heart failure | 11 Yes | 316139 Heart failure (84114007) | 1620328 Congestive heart failure (LA31449-4), 1472251 Heart Failure (LA34605-8), 1177289 History of heart failure (LA29579-2) | 432250, 438112 |
| s3_39 Chronic lung disease | 15 Yes | 4186898 Chronic lung disease (413839001), 255573 COPD (13645005), 4063381 Chronic disease of respiratory system (17097001) | 1620830 Chronic pulmonary disease (LA31452-8), 1472264 COPD (LA34603-3), 1177335 History of chronic lung disease (LA29580-0) | 432250, 438112 |
| s3_40 Cerebrovascular disease | 13 Yes | 381591 Cerebrovascular disease (62914000) | 1620551 Cerebrovascular disease (LA31446-0) | 432250, 438112 |
| s3_41 Peripheral vascular disease | 12 Yes | 321052 Peripheral vascular disease (400047006) | 1620458 (LA31447-8), 36309918 Peripheral vascular disease (LA25514-3) | 432250, 438112 |
| s3_42 Dementia | 14 Yes | 4182210 Dementia (52448006) | 36210750 Dementia (LA20372-1), 1472175 Dementia (including Alzheimer's disease) (LA34601-7) | 432250, 438112 |
| s3_43 Liver disease | 25 = 1 or 2 | 194984 Disease of liver (235856003), 4148231 Hereditary hemochromatosis (35400008) | 1621281 Mild liver or renal disease (LA31453-6), 1620421 Moderate or severe liver or renal disease (LA31456-9), 21499348 Liver disease (LA25810-5), 1472237 Liver disease (e.g., cirrhosis) (LA34763-5) | 438112 only |
| s3_44 Myocardial infarction | 10 Yes | 4329847 Myocardial infarction (22298006) | 1620969 Previous myocardial infarction (LA31445-2) | 432250, 438112 |
| s3_45 Lymphoma | 22 Yes | 432571 Malignant lymphoma (118600007) | none found | 432250 |
| s3_46 Leukaemia | 23 Yes | 317510 Leukemia (93143009) | none found | 432250 |
| s3_47 Collagenopathy | 17 Yes | 255334 Collagen disease (81573002) | 1620946 Connective tissue disease (LA31455-1) | 432250, 438112 |
| s3_48 Peptic ulcer | 16 Yes | 4027663 Peptic ulcer (13200003) | none found | 432250, 438112 |
| s3_49 AIDS | 24 Yes | 4267414 AIDS (62479008), 439727 HIV infection (86406008) | 1989955 HIV (LA32622-5) | 438112 only |
| s3_50 Hemiplegia | 18 Yes | 374022 Hemiplegia (50582007) | 21499273 Hemiplegia (LA25274-4; answer of 21495004), 36210710 Hemiplegia or hemiparesis (LA27523-2) | 432250, 438112 |

## s3_34 Diabetes
**Representation.** Per the table. Any form under 201820 is counted, secondary and pregnancy-related forms included: item 27 lists no exclusion. Organ damage is not required, because the row accepts both 1 and 2.

**Alternatives.** Rejected: HbA1c values and antidiabetic drugs as proxies (E11).

**Main risk.** Low. Pre-diabetes is not under 201820, which is correct.

**Confidence.** medium-high.

## s3_35 Immunosuppression
**Representation.** Per the table.
- AIDS and HIV lie under 432250, so they are removed: AIDS is item 24.
- Item 30 lists the causes (transplant, neutropenia, immunosuppressive treatment, corticosteroids, chemotherapy, radiotherapy, primary immunodeficiency). They are not used as proxies, because item 29 = Yes is expected to produce its own record (E7).

**Alternatives.** Rejected: transplant status, drug-exposure or neutropenia concepts on their own.

**Main risk.** The ETL records only the cause (item 30), for example "Kidney transplant present" or "Long-term steroid use". Such patients are missed.

**Confidence.** low-medium.

## s3_36 Neoplasia (solid)
**Representation.** Per the table.
- Benign and in-situ neoplasms are kept, because item 21 covers ICD-10 C00-D49.
- Lymphoma and leukaemia are removed (items 22 and 23).
- Infectious neoplasm-like concepts are removed.

**Alternatives.** Rejected: restricting the set to malignant neoplasms (item 21 includes D codes).

**Main risk.**
- Myeloma and myeloproliferative neoplasms stay in the set and count as "solid".
- 1620406 "Any tumor (including lymphoma or leukemia)" can bring in haematological cases.

**Confidence.** medium.

## s3_37 Chronic kidney disease
**Representation.** Per the table.

**Alternatives.** The combined LA answers "Mild/Moderate or severe liver or renal disease" (1621281, 1620421) are assigned to s3_43, not here. Item 25 is graded mild or moderate-severe, as those answers are; item 19 is not graded.

**Main risk.** A CKD patient recorded only with a combined answer is missed here and counted in s3_43.

**Confidence.** medium.

## s3_38 Congestive heart failure
**Representation.** Per the table. All heart failure is counted; "congestive" is not required.

**Alternatives.** Rejected: restricting the set to 319835 Congestive heart failure. That is narrower than the clinical item, and SNOMED places most HF types under 316139.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_39 Chronic lung disease
**Representation.** Per the table. Three roots are used because SNOMED splits COPD, chronic lung disease and chronic respiratory disease.

**Alternatives.** Rejected:
- acute or infectious lung disease (432250);
- lung neoplasms (438112).

**Main risk.** Asthma or bronchiectasis concepts outside these roots are missed.

**Confidence.** medium.

## s3_40 Cerebrovascular disease
**Representation.** Per the table.

**Alternatives.** Rejected: hemiplegia as a proxy (item 18).

**Main risk.** Low.

**Confidence.** medium-high.

## s3_41 Peripheral vascular disease
**Representation.** Per the table. The 1620458 LA name has a typo ("Perhipheral").

**Alternatives.** None.

**Main risk.** Aortic aneurysm or venous disease is coded outside 321052.

**Confidence.** medium.

## s3_42 Dementia
**Representation.** Per the table.

**Alternatives.** Rejected: cognitive impairment without dementia.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_43 Liver disease
**Representation.** Per the table.
- 432250 is not excluded, so viral hepatitis (ICD-10 B15-B19 in item 26) is counted.
- 4148231 Hereditary hemochromatosis (E83.110 in item 26) is added because it is not under 194984.
- Liver neoplasms are removed (438112).

**Alternatives.** Rejected: alcohol use disorder without liver disease.

**Main risk.** The combined liver-or-renal LA answers can bring in renal patients.

**Confidence.** medium.

## s3_44 Myocardial infarction
**Representation.** Per the table. Old and acute MI are both counted.

**Alternatives.** Rejected: ischaemic heart disease without infarction.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_45 Lymphoma
**Representation.** Per the table. Hodgkin (4038835) and non-Hodgkin (4038838) lie under 432571.

**Alternatives.** Rejected: the broader 4147164 "Malignant tumor of lymphoid hemopoietic and related tissue", which would include leukaemia.

**Main risk.** Lymphoproliferative disorders that are not malignant lymphoma (such as CLL/SLL) depend on where SNOMED places them.

**Confidence.** medium-high.

## s3_46 Leukaemia
**Representation.** Per the table.

**Alternatives.** As in s3_45.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_47 Collagenopathy
**Representation.** Per the table.

**Alternatives.** Rejected: a list of named rheumatic diseases. That would not be parsimonious (E7) and has no single standard root.

**Main risk.** Some connective-tissue diseases (rheumatoid arthritis, vasculitides) may not lie under 255334, so they would be missed.

**Confidence.** medium-low.

## s3_48 Peptic ulcer
**Representation.** Per the table.

**Alternatives.** Rejected: GERD and gastritis.

**Main risk.** A peptic ulcer concept that is also under 432250 (for example H. pylori ulcer) is removed by the exclusion.

**Confidence.** medium.

## s3_49 AIDS
**Representation.** Per the table. 432250 is not excluded, because both roots lie under it.

**Alternatives.** HIV infection without AIDS is counted. Sites usually code the condition as HIV, and the LOINC comorbidity answer is "HIV".

**Main risk.** Over-counting of HIV without AIDS.

**Confidence.** medium-low.

## s3_50 Hemiplegia
**Representation.** Per the table. The LA answers are used under 21495004 Paralysis [Type] and the other comorbidity questions.

**Alternatives.** Rejected: paraplegia and tetraplegia, which are not the item.

**Main risk.** Hemiparesis concepts outside 374022 are missed (only the LA answer 36210710 covers hemiparesis).

**Confidence.** medium.

---

## Family qSOFA (s3_54 to s3_57)
**Representation.**
- Values are value_as_number not null, read from these sources in this priority order:
  1. MEASUREMENT 506600 qSOFA - quick Sequential Organ Failure Assessment (SNOMED 1052121000000102);
  2. MEASUREMENT 1616732 Quick SOFA score SOFA.quick (LOINC 96791-9);
  3. OBSERVATION with the same two concepts.
- No descendants.
- One value per person: priority, then latest date, then highest id.
- Row s3_54 is round(value) = 0, s3_55 = 1, s3_56 = 2, s3_57 = 3.
- No time window.

**Alternatives.** Rejected:
- Computing qSOFA from respiratory rate, SBP and mental status (E11: the reference is item 58).
- Counting patients without a value as 0 (E6).

**Basis.** E6, E11; G13.

**Main risk.**
- A qSOFA stored as a value_as_concept_id or a string is missed.
- A score concept outside the two used is missed.

**Confidence.** medium.
