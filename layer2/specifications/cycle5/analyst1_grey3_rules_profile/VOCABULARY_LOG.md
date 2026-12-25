# VOCABULARY_LOG

Source: `vocabulary/` (release v5.0 27-AUG-25).
- concept.tsv: concept_id, name, domain, vocabulary, class, standard, code, invalid_reason.
- concept_relationship.tsv: valid relationships other than Is a / Subsumes.
- concept_ancestor_direct.tsv: one-level parent-child pairs.
- concept_synonym.tsv.

Method:
- Single-pass `awk` (LC_ALL=C) over concept.tsv, by id list or by name regex.
- Breadth-first descent over concept_ancestor_direct.tsv to build desc() sets, measure their size and test overlaps.
- `Maps to` / `Maps to value` lookups in concept_relationship.tsv.
- Web: OMOP CDM v5.4 pages and conventions under ohdsi.github.io only.

## 1. Global checks
- The local vocabulary IMPACT-COHORTE (concept ids 8xxxxxx) belongs to another population cohort. It has no concept for any item of this eCRF and is not used.
- There are no 2-billion custom concepts.
- Condition Status domain (32890-32911): 32906 Resolved condition is used for history. 32902 Primary diagnosis, 32901 Primary admission diagnosis and 32890 Admission diagnosis are used to choose the ED site.
- Units: 9289 degree Fahrenheit; 586323 and 8653 degree Celsius.
- Visits: 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, 9201 Inpatient Visit, 32037 Intensive Care.

## 2. Negation and value concepts (G5)
- NEG: 4188540 No, 45878245 No (LOINC), 9189 Negative, 9190 Not detected, 4132135 Absent, 4124462 None, 4139623 No growth, 4142856 Not isolated, 4272339 False, 763692 / 45876662 Never, 4032324 No history of, 4211787 No evidence of, 4301433 Not done, 4294169 Not applicable, 4129922 Unknown, 4069590 Normal.
- POSITIVE: 9191 Positive, 45884084 Positive (LOINC), 4126681 Detected, 4188539 Yes, 45877994 Yes (LOINC), 4181412 Present.
- Susceptibility values:
  - Resistant 4148441 / 45878594, Non-susceptible 1472120 (LA34661-1);
  - Susceptible 4038110 / 36210475, Sensitive 4307105 / 45884178, Intermediate 4043352 / 45881795, Susceptible-dose dependent 1472220 (LA34662-9).
- Absence attributes never read: 4199812 Disorder excluded, 4168192 Procedure not done.
- THEMIS: no negation convention was found (the tag_negative page is about negative numbers).

## 3. History and "in situ" mappings (Maps to + Maps to value)
- 1340204 History of event (OMOP Extension, standard) is the target of "History of X". For example, 4163874 History of myocardial infarction maps to 1340204 with value 4329847.
- 4214956 History of clinical finding in subject and 4215685 History of procedure are non-standard (both read as attributes).
- Device and status mappings:
  - Urinary catheter in situ maps to 1340204 + 36715149. Z96.0 maps to 1340204 + 4042840 (rejected as too broad).
  - Central venous catheter in situ maps to 1340204 + 4052413.
  - Nasogastric tube in situ maps to 1340204 + 4227418.
  - Device in situ maps to 1340204 + 37204303. Z97.8 maps to 1340204 + 37204304.
  - Z98.2 maps to 1340204 + 40492327 Drainage of cerebrospinal fluid.
  - Z95.2 Presence of prosthetic heart valve maps to 42538119 Transplanted heart valve present.
  - Z99.2 maps to 4019967 Dependence on renal dialysis.
  - History of surgery maps to 1340204 + 4301351.
  - History of infection caused by MDR bacterium maps to 1340204 + 37016308.
- Procedure mappings:
  - 40573496 Invasive procedure (non-standard, U) maps to 4322976 Procedure.
  - 4041259 Implantation of prosthetic device (D) maps to 37204304 Implantation procedure.
  - 40563754 (deprecated) Catheterization of urinary bladder maps to 4257824.
  - 40313068 maps to 4145119 Heart valve replacement.
- Tenesmus: 4149860 Tenesmus (SNOMED 267053000) is deprecated with no valid Maps to, and 45908185 Tenesmus (CIEL) is non-standard. Both are used as source concepts (E2).

## 4. Symptoms and signs: hierarchy checks (desc size; relevant contents)
- 437663 Fever: 110 concepts; contains 4328373 PUO.
- 4178904 Body temperature above reference range: 171; contains Fever and 37162916 Hyperthermia (6).
- 3661548 Body temperature below reference range: 12; contains 435371 Hypothermia (11).
- 200219 Abdominal pain: 120; contains 4167250 Renal pain.
- 312437 Dyspnea: 60; contains neither Tachypnea nor Hypoxemia.
- Other sizes: 254761 Cough 68, 441408 Vomiting 67, 31967 Nausea 23, 378253 Headache 188, 77074 Pain of joint 113, 4182327 Rib pain 2, 4012368 Increased frequency of urination 4 (Observation; synonym Pollakiuria), 197684 Dysuria 4, 196523 Diarrhea 75.
- 4316083 Skin lesion: 7,086; none of the mucous roots or skin and soft tissue infection roots is inside.
- Mucous roots (4318379, 4239322, 442121, 37016130): 2,549 combined; Skin lesion, Peptic ulcer, COPD, urinary and ENT infections are not inside.
- Signs:
  - 444070 Tachycardia 142; 317376 Tachypnea 6; 317002 Low blood pressure 27 (no shock concept); 437390 Hypoxemia 18; 4306572 Hypoxia 23; 40493512 Oxygen saturation below reference range 1 (Measurement).
  - 436222 Altered mental status 4 (Observation).
- Altered mental status alternatives: 381273 Confusional state (62, includes delirium), 4038794 Acute confusion, 40481424 Decreased level of consciousness (118), 4164633 Clouded consciousness, 4268911 Disorientated; 373995 Delirium not used separately.
- Symptom question attributes: 46234710 Symptom (75325-1), 46234707 Complaint (75322-8), 46234706 Clinical finding (75321-0), 3019237 Chief complaint - Reported (8661-1), 37158808 Chief complaint, 37158809 Complaint, 4303401 Finding reported by subject or history provider.
- Temperature: 3020891 (8310-5), 3006322 (8331-1), 3022060 (8332-9), 3025085 (8328-7), 3025163 (8333-7), 3025926 (8329-5), 4302666, 4143731, 4174894, 4188706, 4218834.

## 5. Comorbidities
- Searched concepts: 4329847 MI (131), 316139 Heart failure (133), 321052 PVD (301), 381591 CVD (732), 4182210 Dementia (215), 4186898 Chronic lung disease (88), 255573 COPD (46), 4063381 Chronic disease of respiratory system, 4027663 Peptic ulcer (296), 255334 Collagen disease (49), 134442 Systemic sclerosis, 80809 Rheumatoid arthritis, 253549 Disorder of connective tissue (rejected), 374022 Hemiplegia (47), 46271022 CKD (152).
- Neoplasms: 438112 Neoplastic disease (66,426), 443392 Malignant neoplastic disease (54,190), 432851 Metastatic malignant neoplasm, 36769180 Metastasis (Cancer Modifier, Measurement). Haematological exclusions: 4147164, 4212328, 4079147, 437233.
- Haematological and infectious: 432571 Malignant lymphoma (11,483), 317510 Leukemia (607), 4267414 AIDS (75), 439727 HIV infection, 194984 Disease of liver (992), 4291005 Viral hepatitis (90), 201820 Diabetes mellitus (132).
- Immunosuppression: 4242843 Immunosuppression (1), 433740 Immunodeficiency disorder (601), 4157007 Patient immunosuppressed, 4153516 Patient immunocompromised. Cause concepts (4314777 Immunosuppressive therapy, 4012260 Immunodeficiency secondary to corticosteroid, ...) were found and not used.
- Overlap of each set with the infection set (9,411 concepts): MI, PVD, CKD, Hemiplegia, Diabetes 0; HF 3; CVD 17; Dementia 9; Chronic lung disease 10; COPD 2; Peptic ulcer 23; Collagen 1; Lymphoma 8; Leukemia 1; Liver 161. All the overlaps are combination concepts.

## 6. Scores
- Name search "charlson" found only 42538860 Charlson Comorbidity Index (SNOMED 762713009) and 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension).
- Name search "sofa / sequential organ failure assessment" found 1616852 SOFA Total Score (96790-1), 1616328 Sequential Organ Failure Assessment SOFA (96789-3), 36684937 Sequential Organ Failure Assessment (SNOMED), 1616732 Quick SOFA score (96791-9) and 506600 qSOFA (SNOMED).
- Age: 3022304 Age (30525-0), 3007191 Age - Reported (21612-7), 4314456 Current chronological age, and 4010349 Age more than 65 years (SNOMED 102528008, Observation).

## 7. Risk factors
- Admissions:
  - 8715 Hospital admission, 4205408 Inpatient stay, 4150408 Previous multiple hospital admissions, 3019044 History of Hospitalization, 1002132 Hospitalized in the last 6 months (93680-7).
  - Excluded: 4176269 Emergency room admission, 4224134, 4197818, 4123930, 4138933 Admission to ICU.
  - Name search for hospitalisation with month, year, recent, last or previous found no concept that separates "last month" from "last 12 months". Hence the date or count rule in s3_62.
- Devices and procedures, desc sizes and checks:
  - 4033677 Prosthetic implant (459) contains 4102679 Cardiac valve prosthesis.
  - 4223622 Implant (1,238) contains the valve prosthesis and the VP and ventricular shunts.
  - 4060422 Catheter (423) contains all venous and urinary catheters.
  - 4169265 Device (13,456) contains every device of items 68-72. Hence these four are used as exact concepts in s3_64.
  - 40481840 Arthroplasty (862) contains 1242869.
  - Others: 4214115 Catheterization of vein (50), 4052413 (14), 4124377 Venous catheter (10; contains CVC and PICC), 4120120 Hemodialysis (32), 4145884 (106), 4102679 (30), 4155973 Outpatient procedure (4), 4004517 Ambulatory surgery (2).
- Dialysis: 40480136 Dependence on hemodialysis, 4019967 Dependence on renal dialysis, 4324124 Peritoneal dialysis, 4080169 CAPD, 40482357 Dependence on peritoneal dialysis.
- Antibiotics: 21602795 ATC J (class C). Example: ATC 21602823 amoxicillin; systemic (J01CA04) maps to RxNorm 1713332 amoxicillin.
- Carrier hierarchy (children of 4280828):
  - 1243842 STD carrier, 1243997 Asymptomatic carrier (generic);
  - organism-specific: 1448347, 1448435, 3655685, 4015717, 4015718, 4015841, 4016357, 4016358 Staphylococcus carrier, 4016359, 4016360, 4016890, 4160574 VRE, 35621751 ESBL, 37159778 Candida auris, 37159795, 37175236, 37175238, 37396170 CPE;
  - virus carriers excluded: 44783356 HIV, 4015842 viral hepatitis, 42535080 HTLV-1.
  - "Colonization of ..." concepts (36684426, 36684433, 37157406, 37174492, 37174493) were found and not used.
- MDRO concepts:
  - 37017134 Multidrug-resistant bacteria (Organism), 4249826 Resistant bacteria;
  - 37016308 Infection caused by multi drug resistant bacteria, 4249827 Infection caused by antimicrobial resistant bacteria;
  - LOINC 1988251 (99780-9), 21491103 (78702-8), 3032808 (42773-2 Urine), 3034634 (42774-0 Wound), 3035240 (42775-7 Sputum);
  - answers 36307673 MDRO (LA27848-3), 1621092 Multi-resistant (LA31908-9).

## 8. Infection, site and microbiology
- Site ancestors are listed in RATIONALE_3 Template T. All were verified as standard SNOMED Condition concepts.
- "Site of infection" attribute search: 4084383 Source of infection (SNOMED 246083009) is non-standard; 1011587 and 42870400 are ESRD vascular access terms. No usable standard attribute exists.
- Septic shock 196236: its parents are Shock and Acute infectious disease, not Sepsis 132797.
- Site-coded sepsis descendants: 36715430 Sepsis due to UTI, 44805136 Biliary sepsis, 4102318 Puerperal sepsis, 1076394 Sepsis caused by CVC, 763165 Sepsis associated with internal vascular access.
- Organisms:
  - 4259632 Organism (Observation, SNOMED 410607006 = the dictionary ECL root).
  - 4166716 Enterobacterales (SNOMED 417937002).
  - 4011683 E. coli (112283007), 4209452 K. pneumoniae (56415008), 4149419 S. aureus (3092008), 4198675 P. aeruginosa (52499004), 4321152 S. pneumoniae (9861002).
- Specimen: 4001225 Blood specimen (SNOMED 119297000, item 96).
- Culture LOINC:
  - Blood-specific: 3023368 600-7, 3053320 48727-2, 3049876 48724-9, 3005745 17928-3 (and numbered aerobe variants 3027095, 3017348, 3017879, 3004730, 3007827), 3006673 17934-1 (anaerobe variants 3027759, 3024543), 3009171 601-5 (fungus variants 1470017, 1469621).
  - Generic: 3002619 6463-4 (item 77/84 code), 3024461 11475-1, 3013867 634-6, 3033740 41852-5, 3042936 43409-2, 46235829 76346-6 MALDI-TOF, 3000494 580-1.
- Susceptibility LOINC (method-less): 3009403 18864-9, 3025242 18964-7, 3024831 18965-4, 3009016 18945-6, 3004705 18961-3, 3023852 18888-8, 3014271 19000-9, 3035366 18862-3, 3022324 18970-4, 3025361 18895-3, 3027141 18886-2, 3006072 18879-7, 3024521 18893-8, 3023143 18906-8, 3009196 18943-1, 43533627 73602-5, 43533628 73603-3.
- Linking field concepts (for *_event_id): 1147049/1147822 specimen.specimen_id, 1147138/1147729 measurement.measurement_id, 1147165/1147762 observation.observation_id, 1147127/1147663 condition_occurrence, 1147082/1147810 procedure_occurrence, 1147115/1147693 device_exposure, 1147094/1147707 drug_exposure, 1147070/1147869 visit_occurrence, 756290/798885 episode.episode_id. The target table is read from the text before the dot in the concept name.
