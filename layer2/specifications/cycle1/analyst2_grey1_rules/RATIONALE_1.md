# RATIONALE, part 1 of 2: special files, S4/S5 rows, S3 rows s3_04 to s3_50

Each entry gives these fields:
- **Rep:** the representation.
- **Concepts:** the concept sets. `<<` = the concept and its descendants through `concept_ancestor`; `=` = the exact concept only.
- **Alt:** alternatives covered or rejected.
- **Basis:** the rules relied on.
- **Risk:** the main risk.
- **Conf:** confidence.

G1-G12 refer to ASSUMPTIONS.md.

## Shared templates
- **T-FIND** (a Yes/No finding, any date). It has three branches:
  - (1) CONDITION_OCCURRENCE.condition_concept_id is in the set;
  - (2) OBSERVATION.observation_concept_id is in the set, with no negation in the value, qualifier, number or string (G5);
  - (3) OBSERVATION.value_as_concept_id is in the set, under a HIST or PRESENT attribute (G4).
  - Alternatives covered by construction: a condition record; a Yes/No question with the finding as the question; attribute + value; the OMOP Extension "History of event" mapping.
  - Rejected for all T-FIND rows:
    - a visit restriction (G6);
    - free text;
    - a MEASUREMENT branch, because every chosen concept has Condition or Observation domain (checked in VOC).
  - Basis: E1, E3, E4, E5, E6, CDM CONDITION_OCCURRENCE and OBSERVATION, CONV (the domain of the standard concept decides the table).
- **T-SIGN** = T-FIND plus a MEASUREMENT of the matching vital sign whose value_as_concept_id is High or Low, or is the finding itself (G2).
  - Rejected: thresholds on the numeric values, because items 35, 37, 39, 41 and 43 are separate items.

## cohort.sql (s3_04 Patients and the four groups)
- **Rep:**
  - one row per PERSON, with index_date from `idx` (G1);
  - sepsis = T-FIND restricted to PRESENT attributes;
  - bc_positive = the person has an isolate under the isolates.sql logic (G8, G9).
- **Concepts:**
  - sepsis: << 132797 Sepsis, minus << 196236 Septic shock (a separate item, 47) and << 4102318 Puerperal sepsis (an obstetric-gynaecological site concept);
  - visits: = 9203 Emergency Room Visit, = 262 Emergency Room and Inpatient Visit.
- **Alt:**
  - Covered: sepsis as a condition, as an observation question, or as the value under Diagnosis, Problem or Clinical-finding attributes.
  - Rejected:
    - deriving sepsis from SOFA ≥ 2 or from septic shock (BRIEF defines it as item 46);
    - history attributes for sepsis (they would mean a past sepsis).
- **Basis:** BRIEF §3, DD items 2, 46, 95; E1, E3, E5, E8, E9, E10.
- **Risk:** a site of infection coded with a sepsis-hierarchy concept (for example "urosepsis") would add false sepsis cases.
- **Conf:** medium (index date high, sepsis high, bc_positive medium).

## age.sql (s3_05)
- **Rep:** the recorded age (item 4) as value_as_number of OBSERVATION or MEASUREMENT, taking the record closest to the index date and accepting values from 0 to 120. When there is none, completed years from the PERSON birth fields up to the index date.
- **Concepts:** = 3022304 Age (LOINC 30525-0), = 3007191 Age - Reported, = 4265453 Age (SNOMED).
- **Alt:**
  - Covered: a recorded age or a computed one.
  - Rejected: age computed at the date of the first observation period.
- **Basis:** DD items 3 and 4; CDM PERSON; G10.
- **Risk:** small. If the age is recorded under another concept, the computed age gives the same completed years.
- **Conf:** high.

## charlson.sql (s3_51)
- **Rep:** value_as_number in MEASUREMENT or OBSERVATION, one per patient (G10).
- **Concepts:** = 42538860 Charlson Comorbidity Index (preferred), = 715970 Age-adjusted CCI (OMOP Extension).
- **Alt:**
  - Covered: both tables, and both CCI concepts.
  - Rejected: recomputing the index from the comorbidity rows, because item 28 is a recorded value.
- **Basis:** DD item 28; E1; CONV (scores as numeric values).
- **Risk:** the index stored under some other concept would give an empty result.
- **Conf:** medium.

## sofa.sql (s3_53)
- **Rep:** as for charlson.sql.
- **Concepts:** = 1616852 SOFA Total Score (LOINC 96790-1), = 36684937 SOFA (SNOMED), = 1616328 SOFA panel (LOINC 96789-3, used only if it carries a number). 604789 is non-standard and maps to 36684937.
- **Alt:**
  - Rejected: summing the component items 49-54. The row uses item 48, and patients without a value are excluded (ROWS).
- **Basis:** DD item 48; E1, E6.
- **Risk:** the score stored under a component or other concept.
- **Conf:** medium.

## isolates.sql (s4_02 to s4_10, s5_16 to s5_18)
- **Rep:** see G8 and G9. It uses blood-culture measurements dated on or after index − 1, positive values and organism values, organism records linked to positive cultures, organism observations linked to a blood specimen, and positive cultures with no organism.
  - The MDRO flag is found in the isolate's anchors or in records linked to them.
  - Aetiology uses the exact species codes, then Enterobacterales, then everything else as "Other bacteria".
- **Concepts:**
  - culture tests: << 1092812, << 1092738, << 4107893 (these name blood), and << 4189544, << 37046498, = 3002619, 3024461, 3013867, 3042936, 3033740 (these need a blood specimen);
  - blood specimen: << 4001225;
  - organisms: << 4259632, with the flag organisms << 4249826 excluded as the organism of a record;
  - species: = 4011683 E. coli, = 4209452 K. pneumoniae, = 4149419 S. aureus, = 4198675 P. aeruginosa, = 4321152 S. pneumoniae; << 4166716 Enterobacterales;
  - MDRSET: << 37017134, << 37016308, = 36307673, 1621092, 36304673.
- **Alt:**
  - Covered: organism as a measurement value; organism as a separate linked record (measurement or observation); organism as an observation concept with a non-negative answer; the MDRO flag as a concept, a value, a qualifier or an MDR organism concept; links through FACT_RELATIONSHIP and through event fields in both directions.
  - Rejected: linking by person and date (E8); counting cultures with an unknown specimen.
- **Basis:** BRIEF §3, DD items 93-99, E8, E9, E11, CDM SPECIMEN, MEASUREMENT and FACT_RELATIONSHIP.
- **Risk:**
  - an ETL that stores the organism only in `value_source_value`, or links the organism only through the visit;
  - a polymicrobial culture coded as one measurement with an organism value plus extra linked organism records gives one isolate per record, which is intended.
- **Conf:** medium.

## phenotypes.sql (s5_03 to s5_15)
- **Rep:** records reachable from an isolate's anchors (1 hop, or 2 hops through an MDRO record), that are not themselves organism records. Each must carry the phenotype's susceptibility test with a non-susceptible value, or a resistant-organism concept, mapped to codes 1-12 (G9).
- **Concepts** (all the LOINC Hierarchy and LOINC Group ancestors are verified in VOC):
  - Ph1: ampicillin 37042456/40657747, penicillin 37074113/40657990, penicillin G 37052798/40657986, PRSP 4253018, ampicillin-resistant bacteria 37118023.
  - Ph2: methicillin 37060998/40657946, oxacillin 37025855/40657979, MRSA 4019195, 36716392, 37017617.
  - Ph3: vancomycin 37042923/40658078, VRE 4034133, VRSA 4225532, 4249133.
  - Ph4: amoxicillin/clavulanate 37038447/40657742.
  - Ph5: piperacillin/tazobactam 37055082/40657994.
  - Ph6: ceftriaxone 37050543/40657820, cefotaxime 37030670/40657795.
  - Ph7: cefepime 37022081/40657783.
  - Ph8: ceftazidime 37061061/40657813.
  - Ph9: ciprofloxacin 37048138/40657836.
  - Ph10: meropenem 37070099/40657944.
  - Ph11: ceftolozane/tazobactam 37071989/40657818.
  - Ph12: ceftazidime/avibactam 37075895/40657810.
- **Alt:**
  - Covered: the drug's susceptibility test with value R; the resistant-organism concept as a value or concept; the phenotype hanging from the MDRO flag record.
  - Rejected:
    - inferring a phenotype from the species (for example, all Enterobacterales resistant to ampicillin);
    - restricting output to MDRO isolates. The table divides by MDRO isolates, and item 99 exists only when item 98 is Yes.
- **Basis:** DD item 99, E3, E5, E8, BRIEF §5.
- **Risk:** an ETL that codes the phenotype as a free-standing observation with a local value, or with a concept not in the 12 maps (for example "ESBL-producing" as a single flag), would be missed. The ESBL phenotype corresponds to codes 6-8 but has no single code here.
- **Conf:** low.

## s3_06 Over 65 years (item 8)
- **Rep:** age.sql age ≥ 66 completed years, ∪ a non-negated observation of = 4010349 "Age more than 65 years".
- **Alt:**
  - Rejected: age ≥ 65, because ROWS says 66+ completed years.
- **Basis:** ROWS, DD items 4 and 8, E5.
- **Risk:** the item-8 flag and the computed age disagree for patients who turn 66 on the index date. Both branches use completed years.
- **Conf:** high.

## s3_07 Men
- **Rep:** PERSON.gender_concept_id = 8507 MALE.
- **Basis:** CDM PERSON.
- **Conf:** high.

## Symptoms (item 33), template T-FIND
| Row | Concepts | Risk | Conf |
|---|---|---|---|
| s3_09 Fever | << 437663 Fever minus << 4328373 Pyrexia of unknown origin (item 75 = 14) | the ETL used "hyperthermia" for the symptom; it would then fall to s3_29 | high |
| s3_10 Shortness of breath | << 312437 Dyspnea (does not contain Tachypnea 317376) | low | high |
| s3_11 Cough | << 254761 Cough | low | high |
| s3_12 Abdominal pain | << 200219 minus << {4167250 Renal pain, 201690 Renal colic, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness} | the renal-fossa answer coded under abdominal pain is excluded on purpose | medium |
| s3_13 Vomiting | << 441408 Vomiting | low | high |
| s3_14 Dysuria | << 197684 Dysuria | low | high |
| s3_15 Diarrhoea | << 196523 Diarrhea | low | high |
| s3_16 Renal fossa pain | << {4167250, 4152353, 4090433, 4010657} minus << 201690 Renal colic | which "renal fossa" concept the ETL chose; all four candidates are covered | medium |
| s3_17 Joint pain | << 77074 Pain of joint | low | high |
| s3_18 Nausea | << 31967 Nausea | low | high |
| s3_19 Skin lesions | << 4316083 Skin lesion (contains Eruption; does not contain SSTI, cellulitis or skin infection) | the ETL used a "rash" concept outside the subtree | medium |
| s3_20 Cephalalgia | << 378253 Headache | low | high |
| s3_21 Rib pain | << {4182327 Rib pain, 4330445 Pleuritic pain} | pleuritic pain, if the ETL used it for another answer (none plausible) | medium |
| s3_22 Pollakiuria | << 4012368 Increased frequency of urination (Observation domain) | polyuria 79936 is not included, because it is a different symptom | medium |
| s3_23 Mucous membrane lesions | << {4077967 Lesion of mucosa, 37016130 Lesion of oral mucosa} | the ETL chose a specific "oral ulcer" or "stomatitis" concept outside it | medium |
| s3_24 Tenesmus | << {4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder} ∪ source = 4149860 Tenesmus (E2) | 4149860 is deprecated with no 'Maps to'; a record may carry concept 0 and only the source | medium |

Basis for all symptom rows: DD item 33, T-FIND, E1, E2 (s3_24).

## Signs, template T-SIGN unless stated
| Row | Concepts | Vital sign / value | Conf |
|---|---|---|---|
| s3_26 Tachycardia (item 38) | << 444070 Tachycardia | heart rate 3027018, pulse rate 4301868 / High | high |
| s3_27 Hypoxaemia (44) | << 437390 Hypoxemia | O2 saturation 3013502, 3016502, 4196147, 40483579, 40762499 / Low | high |
| s3_28 Hypotension (42) | << 317002 Low blood pressure (contains no septic shock) | systolic 3004249, 4217013 and their descendants; generic blood pressure 4326744 and panel 3031203; minus mean arterial pressure 3027598, 4239021 / Low | high |
| s3_29 Fever sign = hyperthermia > 38 °C (item 36 = 2) | << {4178904 Body temperature above reference range, 37162916 Hyperthermia} minus << 437663 Fever | temperature 3020891, 4302666 / High | medium |
| s3_30 Tachypnoea (40) | << 317376 Tachypnea | respiratory rate 3024171, 4313591 / High | high |
| s3_31 Altered mental status (59), T-FIND only | << 436222 Altered mental status (Observation domain; contains no dementia) | none: the Glasgow scale (item 50) is a separate item | high |
| s3_32 Hypothermia (36 = 1) | << {3661548 Body temperature below reference range, 435371 Hypothermia} | temperature / Low | high |

- **Risk** for s3_29: if item 36 = 2 was coded with 437663 Fever, it goes to the symptom row s3_09 instead. That is accepted, because the symptom row has its own item. The alternative of adding Fever to s3_29 would put every fever symptom into the sign row.
- **Basis:** DD items 35-44 and 59, E3, E7.

## Comorbidities (items 10-27, 29), template T-FIND
| Row | Concepts | Main risk | Conf |
|---|---|---|---|
| s3_34 Diabetes (27 = 1/2) | << 201820 Diabetes mellitus | low | high |
| s3_35 Immunosuppression (29) | << {4242843 Immunosuppression, 4153516 Patient immunocompromised, 433740 Immunodeficiency disorder} minus << 439727 HIV infection | the ETL coded only the cause (item 30, for example a drug or transplant); that is rejected, because item 30 is a different item | medium |
| s3_36 Neoplasia, solid (20 = 2/3) | << 443392 Malignant neoplastic disease ∪ = 438112 Neoplastic disease, minus << {4147164 haematological malignancy, 432571 lymphoma, 317510 leukaemia} | item 21 (cancer type, ICD-10 C/D) carries the subtype; benign D codes outside 443392 are not counted | medium |
| s3_37 CKD (19) | << 46271022 Chronic kidney disease (contains CRF 198185 and ESRD 193782) | low | high |
| s3_38 CHF (11) | << 316139 Heart failure (contains CHF 319835) | low | high |
| s3_39 Chronic lung disease (15) | << {4186898 Chronic lung disease, 255573 COPD}. 4186898 does not contain COPD; 4063381 "Chronic disease of respiratory system" was rejected as too broad | asthma or bronchiectasis coded outside both subtrees | medium |
| s3_40 Cerebrovascular disease (13) | << 381591 minus << 432250 Infectious disease (16 septic or infective cerebrovascular concepts) | low | high |
| s3_41 PVD (12) | << 321052 Peripheral vascular disease | low | high |
| s3_42 Dementia (14) | << 4182210 Dementia | low | high |
| s3_43 Liver disease (25 = 1/2) | << {194984 Disease of liver, 4291005 Viral hepatitis} minus << {438112 neoplasms (385 concepts), 201901 Abscess of liver} | the abscess subtraction loses a rare "K75.0" comorbidity | medium |
| s3_44 Myocardial infarction (10) | << 4329847 MI (contains Old MI 314666; "History of MI" maps to 1340204 + 4329847, covered) | low | high |
| s3_45 Lymphoma (22) | << 432571 Malignant lymphoma | low | high |
| s3_46 Leukaemia (23) | << 317510 Leukemia | low | high |
| s3_47 Collagenopathy (17) | << {255334 Collagen disease, 253549 Disorder of connective tissue, 4134867 MCTD, 4134537 CTD overlap} minus << {438112, 432250} | the subtree contains SLE, but not rheumatoid arthritis or dermatomyositis; if the ETL used RA for "collagenopathy" it is missed | medium |
| s3_48 Peptic ulcer (16) | << 4027663 Peptic ulcer | low | high |
| s3_49 AIDS (24) | << {4267414 AIDS, 439727 HIV infection} | HIV without AIDS is counted, if the ETL coded item 24 as HIV infection | high |
| s3_50 Hemiplegia (18) | << 374022 Hemiplegia | the Charlson item "hemiplegia/paraplegia" coded as paraplegia is missed | medium |

Basis for all comorbidity rows: DD items 10-29, T-FIND, the G3 breadth rule, E1, E4 (history form), E5.
