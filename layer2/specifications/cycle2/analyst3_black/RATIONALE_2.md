# RATIONALE, part 2 of 2

This part covers rows s3_43 to s3_90. The fields, templates (T-SYM, T-COM, T-RF, T-SITE) and shared blocks (idx, neg, hist, W12, W1) are defined in RATIONALE_1.md §0. "desc." means the concept and all its descendants.

## 0. Corrections to part 1

1. **s3_29 and s3_32: value branch added** (corrected files sent with this part). Item 36 is a three-level category, and a category may be stored as a temperature record whose value_as_concept_id carries it (E3). The value set is:
   - for s3_29: the s3_29 concept set plus LOINC answer 45879562 "Hyperthermia";
   - for s3_32: desc. 3661548 plus LOINC answer 45884826 "Hypothermia".

   Records whose attribute is in desc. 1340204, 4214956, 40481925 or 4032324 are left out of this branch (E4: history is not the current sign).
2. **s3_32 risk statement.** Part 1 says the row misses "Hypothermia" coded outside the tree. That is wrong: 435371 Hypothermia (SNOMED) is a descendant of 3661548. The remaining risk is a local code or a free-text value. Confidence for s3_32 is now medium.

## 1. Comorbidity rows s3_43 to s3_50 (template T-COM, no date window)

| Row | Concept set | Alternatives / exclusions | Main risk | Conf. |
|---|---|---|---|---|
| s3_43 Liver disease (item 25 = 1 or 2) | desc. 194984 Disease of liver and 4163735 Hemochromatosis, minus desc. 438112 Neoplastic disease | Cirrhosis, chronic liver disease and viral hepatitis are under 194984. Hemochromatosis is not, so it is listed explicitly. Liver neoplasms are removed because they belong to s3_36. Mild and severe are not separated (rows.csv takes both) | Over-counting: acute or minor liver disorders in the broad parent | Medium |
| s3_44 Myocardial infarction | desc. 4329847 Myocardial infarction | Old MI and AMI are both under it | An index-episode infarction recorded as a condition | High |
| s3_45 Lymphoma | desc. 432571 Malignant lymphoma | Also removed from s3_36 | — | High |
| s3_46 Leukaemia | desc. 317510 Leukemia | Also removed from s3_36 | — | High |
| s3_47 Collagenopathy | desc. 255334 Collagen disease | SLE is under it; rheumatoid arthritis is not. RA was not added, because "collagenopathy" in the CRF names the collagen group (E7) | The CRF follows the Charlson "connective tissue disease" scope, which includes RA | Medium-low |
| s3_48 Peptic ulcer | desc. 4027663 Peptic ulcer | — | — | High |
| s3_49 AIDS | desc. 439727 HIV infection (4267414 AIDS is under it) | An AIDS-only set was rejected: the ETL may map item 24 to the HIV parent. HIV is removed from s3_35 so it is not counted twice | HIV without AIDS counted as AIDS | Medium |
| s3_50 Hemiplegia | desc. 374022 Hemiplegia | — | Coded as hemiparesis outside the tree | Medium |

**Basis:** E1, E3, E4, E5, E11. Comorbidities are read from CONDITION_OCCURRENCE (OHDSI convention for diagnoses), from OBSERVATION as an attribute, and from "History of event" with the disease as value.

## 2. qSOFA rows s3_54 to s3_57 (item 58 = 0, 1, 2, 3)

**Representation.**
- One value per person from value_as_number, in MEASUREMENT or OBSERVATION.
- Concepts: 506600 "qSOFA - quick Sequential Organ Failure Assessment" (SNOMED, Staging / Scales) and 1616732 "Quick SOFA score SOFA.quick" (LOINC 96791-9). The non-standard 506601 is read through *_source_concept_id (E2).
- The value is chosen as in charlson.sql and sofa.sql: MEASUREMENT first, then the date closest to index_date, then the row id.
- Each row selects one value: s3_54 selects 0, s3_55 1, s3_56 2, s3_57 3.

**Alternatives.** Rebuilding qSOFA from respiratory rate, blood pressure and mental status was rejected. Item 58 is recorded (E6, E11), and items 40, 42 and 59 are Yes/No, not the qSOFA thresholds.

**Main risk.** qSOFA stored as a value concept (for example an answer "2") rather than a number. That is not read.

**Confidence.** Medium-high.

## 3. Previous risk factors for MDRO, s3_59 to s3_77

Items 60 to 73 are Yes/No answers with no date. The data dictionary has no item for a hospital or ICU admission during the index episode, so these rows use no date window (E11). Only negated records are excluded (E5).

| Row | Representation | Alternatives | Main risk | Conf. |
|---|---|---|---|---|
| s3_59 Hospital admission < 12 months | Exactly 8715 Hospital admission and 3019044 History of Hospitalization (LOINC 11337-3). Searched in condition, procedure, observation used as an attribute, and history with W12 attributes. No device branch: the set holds no Device concepts | A prior inpatient VISIT_OCCURRENCE was rejected: the CRF answer has no date, so no visit can be built from it (E8) | — | Medium |
| s3_60 Antibiotics < 3 months | DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id in desc. 21602795 ATC J "Antiinfectives for systemic use"; plus history with an ATC J value. Date rules below the table | The 3-month window is not re-checked (rows.csv) | Empirical antibiotics dated after the index date on a null visit | Medium |
| s3_61 Infection < 12 months | Set INF, defined below the table, in condition or observation used as an attribute (dated before the index date, or after it on another visit), or history with an INF value (any date). Records on the index date are excluded: they are the current infection | A pure date window was rejected: rows.csv applies no date restriction | Previous-infection records dated on the index date (missing item 74) are lost | Medium |
| s3_62 Hospital admission < last month | Only history with W1 attributes (within 1 week, 2 weeks, 3 weeks or 1 month) and value 8715 or 3019044 | The generic attribute was rejected: it would make item 61 the same as item 60 | The ETL stores both items with the generic attribute, which makes this row empty | Low |
| s3_63 Venous catheter | desc. 4124377 Venous catheter, 4121349 Vascular catheter, 4008499 Implantable venous catheter; template T-RF with device | Vascular catheter is kept because CVC and PICC lines can be coded under it | Arterial lines counted | Medium |
| s3_64 Other indwelling devices | Any DEVICE_EXPOSURE (concept 0 included) not in the device sets of s3_63, s3_67, s3_73, s3_76 and s3_77, and not exactly 4033677 Prosthetic implant. Plus exactly 4272314 Biomedical device and 4060422 Catheter in condition, procedure, observation and history | A residual definition was chosen because item 73 is "other": no positive concept set can list every device (E7) | Device records created for other reasons (for example peritoneal-dialysis catheters) | Medium-low |
| s3_65 Ambulatory invasive procedures < last month | desc. 4155973 Outpatient procedure and 4004517 Ambulatory surgery, plus exactly 4322976 Procedure and the source concept 40573496 Invasive procedure (E2), which maps to 4322976. History with W1 or the generic attribute | The generic attribute is accepted because no other item uses this set | Generic "Procedure" records made by other ETL steps | Low |
| s3_66 MDRO infection < 12 months | Described below the table | Pairing by dates was rejected (E8) | No links in the ETL means nothing is found except MDR-infection conditions | Low |
| s3_67 Urinary catheter | desc. 4070667 Urinary catheter, 4145603 Urethral catheter, 4035421 Indwelling urinary catheter, 4145656 Indwelling urethral catheter; T-RF with device | — | — | Medium-high |
| s3_68 Prosthetic surgery < 12 months | Exactly 37204304 Implantation procedure and 4033677 Prosthetic implant, plus desc. 1242869 Prosthetic arthroplasty of joint; T-RF; history W12 | Exact matches only, so that heart-valve replacement (s3_73) and other implants are not counted here | Prosthetic surgery mapped to a specific procedure outside these concepts | Low |
| s3_69 Colonisation < 12 months | Described below the table. No date restriction (rows.csv) | Organism cultures with no carrier record cannot be told apart from previous-infection cultures, so they are not counted | Colonisation stored only as microbiology | Medium-low |
| s3_70 Non-prosthetic surgery < 12 months | Exactly 4301351 Surgical procedure; T-RF without device; history W12 | Descendants rejected: they would take in ambulatory surgery (s3_65) and heart-valve replacement (s3_73) | The ETL maps item 63 to a more specific procedure | Medium-low |
| s3_71 ICU admission < 12 months | desc. 4138933 Admission to intensive care unit; history W12 | VISIT_DETAIL rejected: there is no dated ICU stay in the CRF | — | Medium |
| s3_72 MDRO colonisation < 12 months | Described below the table. The MDRO item (86) is not used (rows.csv) | — | The colonisation date (item 81) stored only on an unlinked record | Low-medium |
| s3_73 Prosthetic cardiac valve | desc. 4102679 Cardiac valve prosthesis (device), 42538119 Transplanted heart valve present (target of ICD10 Z95.2), 4145119 Heart valve replacement (procedure); T-RF | — | — | Medium-high |
| s3_74 Permanent haemodialysis | desc. 4120120 Hemodialysis and 40480136 Dependence on hemodialysis, plus exactly 4019967 Dependence on renal dialysis and 4146536 Renal dialysis | Exact matches for the generic dialysis concepts, so that peritoneal dialysis (s3_75) is not counted | Index-episode emergency dialysis | Medium |
| s3_75 Peritoneal dialysis | desc. 4324124 Peritoneal dialysis and 40482357 Dependence on peritoneal dialysis | — | — | Medium-high |
| s3_76 Nasogastric tube | desc. 4063122 Nasogastric tube | — | — | Medium-high |
| s3_77 VP shunt | desc. 4107114 Ventriculoperitoneal shunt (device) and 4188466 Ventriculoperitoneal shunt (procedure) | — | — | Medium-high |

**s3_60 date rules.**
- Records dated more than 365 days after the index date are excluded (rows.csv).
- Records dated on the index date are excluded, because the empirical antibiotic (item 92) is given that day.
- Records dated after the index date count only if their visit is not the index visit (E10).

**s3_61, set INF.**
- Included: desc. 432250 Infectious disease, 4328373 PUO, 4181583 URI, and the ancestors of every site set (§4).
- Excluded: desc. 439727 HIV, 4291005 Viral hepatitis, 132797 Sepsis, 196236 Septic shock, 132736 Bacteraemia, 4280828 Carrier. These are other rows' concepts or describe the bloodstream infection itself.

**s3_66, MDRO infection.** A person counts if an MDRO-positive row is reached from either kind of start record (E8, links only).
- **MDRO-positive rows** are:
  - a MEASUREMENT or OBSERVATION whose value is in the MDRO set;
  - an MDRO attribute that is not negated;
  - a CONDITION with an MDRO concept.
- **(B) Previous-infection records:**
  - a condition or observation attribute in INF dated strictly before the index date (item 74 before the ED date);
  - a history record with an INF value dated on or before the index date.
  
  The MDRO row can be the record itself or up to 2 links away. The planned branch (A), desc. 37016308 "Infection caused by multi drug resistant bacteria", is covered by (B) at 0 links, because 37016308 is in both INF and the MDRO set.
- **(C') Organism rows** dated before the index date, on a visit that is not the index visit, and not within 2 links of a carrier record. The MDRO row can be up to 2 links away.

**s3_69 and s3_72, colonisation start records.**
- conditions in desc. 4280828 Carrier of infectious organism;
- observations with a carrier attribute that are not negated, or that are linked within 2 links to an organism row (item 85 filled);
- history records with a carrier value.

For s3_72, each record's date is the earliest date of a linked organism row (item 81 sits on the culture), or the record's own date if it has none. That date must fall in [index − 365, index], both ends included.

**Basis** for this section: E1, E2, E3, E4 (history and windowed attributes), E5, E8 (links: FACT_RELATIONSHIP and *_event_id; visits are never used as a link), E10 (visit to tell the index episode apart), E11.

## 4. Site of infection rows s3_79 to s3_90 (item 45; template T-SITE)

**Representation.**
- A person counts if, on or after the index date, they have a CONDITION_OCCURRENCE or a positive OBSERVATION whose concept is in the site set.
- Every set excludes X: desc. 439727 HIV, 4291005 Viral hepatitis, 132797 Sepsis, 196236 Septic shock, 132736 Bacteraemia, 4280828 Carrier, 4328373 PUO. This stops comorbidities and the sepsis or bacteraemia flags, recorded on the index date, from setting a site.
- The date rule separates the current episode from previous infections (s3_61 uses dates before the index date).

**Site sets.**

| Row | Site set |
|---|---|
| s3_79 Urinary | desc. 81902 Urinary tract infectious disease, 192964 Infectious disorder of kidney, 198199 Pyelonephritis, 195588 Cystitis, 4311853 Upper UTI, 43021260 / 43021343 (infections associated with an indwelling urinary catheter), 37169696 Infection of nephrostomy catheter, 4207302 Male genital infection (prostatitis and epididymo-orchitis, grouped as genitourinary) |
| s3_80 Pulmonary | desc. 4028389 Infectious disease of lung, 4175297 LRTI, 255848 Pneumonia, 4173813 Infection of lower respiratory tract and mediastinum |
| s3_81 Unknown | Every person in idx with no record in the union of the 11 site sets (constructed so that it equals that union exactly). rows.csv says every patient has one site, so the complement is the "Unknown" category and not imputation (E6) |
| s3_82 Intra-abdominal | desc. 4028062 Infectious disease of abdomen and 196152 Peritonitis, minus the biliary, urinary (with its additions), genital (desc. 4193988, 4129391, 199067, 4200518) and catheter sets. 194984 Disease of liver is not removed: liver abscess is intra-abdominal, and viral hepatitis is already in X |
| s3_83 Biliary | desc. 3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis (cholangitis and cholecystitis are not under 3655135) |
| s3_84 Skin and soft tissue | desc. 201093, 4320030, 435613 Cellulitis, 4029043, 4028864, minus the catheter set |
| s3_85 Venous catheter | desc. 4258835 Infection associated with catheter, minus desc. of urinary, nephrostomy and peritoneal-dialysis catheter infections (4159655, 45763849, 43021260, 43021343, 37169696, 43021985, 4330222, 4128368, 4126450, 46271136, 763528, 765865, 4198021). This keeps CLABSI 42537043, catheter-related BSI 42537216, haemodialysis-catheter infections, and 4181811 / 4149606 / 4326841 |
| s3_86 ENT | desc. 4181583 URI, 4044878 Infection of ear, 4283893 Sinusitis, 372328 Otitis media, 4226263 Pharyngitis, 4234533 Tonsillitis |
| s3_87 Cardiovascular | desc. 4028265, 4134889, 4119460 Infective endocarditis, minus the catheter set |
| s3_88 Osteoarticular | desc. 72410 Infection of bone, 4180167 Infectious disorder of joint, 4262590 Infective arthritis, 141663 Osteomyelitis |
| s3_89 CNS | desc. 4028070, 4029499, 435785 Meningitis |
| s3_90 Obstetric-gynaecological | desc. 4193988 Genital infection, 4129391 Female genital tract infection, 199067 Female PID, 4200518 Infection of uterus, minus desc. 4207302 Male genital infection |

**Alternatives.**
- A priority order to force one site per patient was rejected. The CRF holds one site, so overlaps can only come from non-CRF records (E7).
- The visit, rather than the date, as the episode marker was rejected. The ETL may set every CRF record on the index visit, including previous infections.

**Main risk.** Item 45 stored as an OBSERVATION "site of infection" whose value is an anatomical-site concept (Spec Anatomic Site), or a generic question with the disorder as its value. Neither is read. If every site row is empty, this is the first thing to check, and I can send value-branch versions.

**Confidence.**

| Rows | Confidence |
|---|---|
| s3_79, s3_80, s3_83, s3_89 | Medium-high |
| s3_82, s3_84, s3_85, s3_86, s3_87, s3_88, s3_90 | Medium |
| s3_81 | Medium-low; it inherits every miss of the other 11 rows |

## 5. Risks common to the binary rows

- **Value form not read.** A symptom (item 33) or site (item 45) stored only as a value under a generic question concept is not read; only the attribute form is. The temperature rows s3_29 and s3_32 now read both forms.
- **Yes/No coded 1/2.** A Yes/No answer stored as value_as_number 1/2 would read 2 (No) as positive (RATIONALE_1 §0.2).
