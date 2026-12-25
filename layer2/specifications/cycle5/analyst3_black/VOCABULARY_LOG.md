# Vocabulary search log

## Material and method
- Files: vocabulary/concept.tsv, concept_relationship.tsv, concept_ancestor_direct.tsv (parent-child pairs only), concept_synonym.tsv, domain.tsv, vocabulary.tsv. Release v5.0 27-AUG-25.
- Tools: the Grep tool, and in the shell `LC_ALL=C grep -E $'^id\t'` and `LC_ALL=C awk -F'\t'` (`grep -P` fails in this locale). Descendant sets were computed by a breadth-first walk over concept_ancestor_direct.tsv. The queries themselves use @cdm.concept_ancestor.
- Web: none used.
- Files were never read whole; every search was by id or by name pattern.

## 1. Custom and local vocabularies
- Searched concept_id 2000000000 and above, and non-OHDSI vocabulary_ids. No 2-billion concepts were found.
- One custom vocabulary, "IMPACT-COHORTE" (concept_ids 8000000+), belongs to an unrelated population cohort. Searches for sepsis, culture, organism, MDRO and the eCRF items found nothing there, so it is not used.

## 2. Visits and index date
- Found 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, 9201 Inpatient Visit, 32037 Intensive Care, 32760 Isolation in inpatient setting (child of 9201), 32036 Laboratory and 581478 Ambulance.
- 8870 and 581381 do not exist; 9203 has no children in the direct file.
- Condition status: 32890-32911 (32906 Resolved condition). Type concept: 32809 Case Report Form.

## 3. Assertion, history and negation
- **History of event family (OMOP Extension).** 1340204 History of event. Time-bounded descendants: 1340219 within 10 years > 1340225 5y > 1340224 3y > 1340218 1y > 1340226 6m > 1340222 3m > 1340220 2m > 1340216 1m > 1340223 3w > 1340221 2w > 1340217 1w. Separate "longer than" branch: 1340206 and its children 1340205, 1340207-1340215.
- **SNOMED history concepts.** 4214956 History of clinical finding in subject, 4215685 History of procedure and 4058419 History of surgery are non-standard and map to 1340204 with Maps to value (4058419 to 4301351 Surgical procedure).
- **Negated history.** 40481925 No history of clinical finding in subject (parent of "No history of X"), 4032324 No history of, 4030249 No past history of, 4201922 Diabetes mellitus excluded, 1243831 No history of diabetes mellitus. None of these are descendants of the disease concepts.
- **Absence values.** 4188540 and 45878245 No, 9189 and 45878583 Negative, 4132135 and 45884086 Absent, 4253629 Known absent, 9190 and 45880296 Not detected, 45878588 Not present, 4124462 and 45878582 None, 4272339 and 45880729 False, 763692 and 45876662 Never, 4139623 and 42530718 No growth, 4129922 and 45877986 Unknown, 4301433 and 45878559 Not done.
- **Affirmative values.** 4188539 and 45877994 Yes, 4181412 and 45879438 Present, 4253628 Known present, 9191 and 45884084 Positive, 4126681 and 45877985 Detected, 4135944 and 45879152 True.
- **Attributes.** 46234710 Symptom (75325-1), 46234706 Clinical finding (75321-0), 3019237 Chief complaint - Reported, 37158808 Chief complaint, 4303401, 762456 Clinical finding present on admission, 4084383 Source of infection (non-standard Attribute), 4167217 Family history (rejected).
- **ICD10CM device Z-codes.** Z99.2 maps to 1340204 + 4019967; Z95.2 to 1340204 + 42538119; Z98.2 to 1340204 + 40492327; Z96.89 and Z97.8 to 1340204 + 37204304; Z95.828 to 1340204 + 4040722; Z96.0 to 1340204 + 4042840. The last two are too generic and were not used.

## 4. Microbiology
- **Organism.** 4259632 Organism (410607006). Species found as exact concepts: 4011683 E. coli (112283007), 4209452 K. pneumoniae (56415008), 4149419 S. aureus (3092008), 4198675 P. aeruginosa (52499004), 4321152 S. pneumoniae (9861002). 4166716 Enterobacterales (417937002).
- **Culture identification tests.** Pattern "identified in (Blood|Specimen|Isolate|Unspecified specimen) by (Culture|Aerobe culture|Anaerobe culture)" returned 57 LOINC tests. The blood ones and the generic ones are listed in RATIONALE_1. 1176227 (90423-5) was confirmed as a blood culture panel. 3023439 and 3033722 are deprecated and were not used.
- **Other tests and specimens.** 4107893 Blood culture (30088009), 4189544 Microbial culture, 4001225 Blood specimen (119297000), 4048506 Specimen.
- **v5.4 event field concepts.** 1147138 and 1147729 measurement_id; 1147165 and 1147762 observation_id; 1147049 and 1147822 specimen_id; 1147127 and 1147663 condition_occurrence_id; 1147082 and 1147810 procedure; 1147094 and 1147707 drug; 1147115 and 1147693 device; 1147070 and 1147869 visit; 756290 and 798885 episode. Relationship concepts 32668 and 32669 link Measurement and Specimen.
- **MDRO.**
  - Organism-type concepts: 45770553 Multidrug resistant organism, 37017134 Multidrug-resistant bacteria, 37018321 Extensively drug resistant bacteria, 37018324 Pandrug-resistant bacteria.
  - Infection concepts: 37016308 Infection caused by multi drug resistant bacteria, 44806682 Infection resistant to multiple antibiotics, 37394537 Infection resistant to multiple antimicrobial drugs, 761972, 40486500.
  - LOINC answers and tests: 36307673 MDRO (LA27848-3), 1621092 Multi-resistant (LA31908-9), 1988251 (99780-9), 21491103 (78702-8).
  - Rejected: 4249827 Infection caused by antimicrobial resistant bacteria (single resistance).
- **Susceptibility.**
  - Searched LOINC Hierarchy "<drug> | Isolate | Antibiotic susceptibilities" for the 12 phenotype drugs case-insensitively, because LOINC uses tall-man lettering (cefTRIAXone, cefTAZidime, cefOXitin). The parents found are listed in RATIONALE_1.
  - Children checked: 37042456 includes Ampicillin [Susceptibility] 3009403 and its MIC, disk, gradient and MLC variants; 37061061 includes the cefTAZidime tests.
  - Resistant values: 4148441 (30714006), 45878594 (LA6676-6), 1075633 (EUCAST R 2019).

## 5. Scores and age
- Charlson: 42538860 Charlson Comorbidity Index (762713009), 715970 Age-adjusted Charlson Index (OMOP Extension), 1616381 Comorbidity score (96750-5).
- SOFA: 1616852 SOFA Total Score (96790-1), 36684937 Sequential Organ Failure Assessment (SNOMED), 1616328 (96789-3). Components rejected: 1616355, 1616439, 1616896, 1616907, 1617043, 1617534. Modified SOFA 1617469 rejected.
- qSOFA: 1616732 Quick SOFA score (96791-9) and 506600 (standard). 506601 and 506602 are non-standard and map to 506600.
- Age: 3022304 Age (30525-0), 3007191 Age - Reported (21612-7), 3023631 Age calculated (29553-5), 4314456 Current chronological age; 4265453 Age (qualifier) not used.

## 6. Symptoms and signs
- **Symptom concepts confirmed** (concept_id, name, SNOMED code): 437663 Fever (386661006), 4011766 Feeling feverish, 4328373 Pyrexia of unknown origin (child of Fever), 312437 Dyspnea, 254761 Cough, 200219 Abdominal pain, 441408 Vomiting, 197684 Dysuria, 196523 Diarrhea, 4167250 Renal pain (child of Abdominal pain), 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness, 77074 Pain of joint, 31967 Nausea, 4316083 Skin lesion, 378253 Headache, 4182327 Rib pain, 4012368 Increased frequency of urination, 200843 Finding of frequency of urination, 4077967 Lesion of mucosa, 4318379 Disorder of mucous membrane, 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder.
- **Tenesmus.** 4149860 Tenesmus is deprecated, with no Maps to; it has "Concept poss_eq to" 4120294 and 37205044. 4279274 Rectal tenesmus maps to 4120294.
- **Sign concepts confirmed.** 444070 Tachycardia, 437390 Hypoxemia, 40493512 Oxygen saturation below reference range (Measurement domain), 4031959, 4306572 Hypoxia, 317002 Low blood pressure, 317376 Tachypnea, 436222 Altered mental status (Observation domain), 4178904 Body temperature above reference range (parent of Fever), 37162916 Hyperthermia, 435371 Hypothermia, 3661548 Body temperature below reference range, 3020891 and 4302666 Body temperature, 4328749 and 45876384 High, 4267416 and 45881666 Low, 3027018 Heart rate (not used).
- **Descendant checks.**
  - 4316083 Skin lesion (7085 descendants) includes Cellulitis of skin, Erysipelas, infected injuries and Scarlet fever, so infections were excluded.
  - 437663 Fever (109) includes PUO and Malignant hyperthermia.
  - 37162916 (5) contains no fever.
  - 4077967 (1921) contains no peptic ulcer, cystitis or pharyngitis.
  - 317002 (26) contains no shock.
  - 436222 has 3 descendants.
  - 200219 includes Renal colic and Ureteric colic.

## 7. Comorbidities
- **Concepts confirmed.** 4329847 MI, 316139 Heart failure, 321052 PVD, 381591 and 434056 Cerebrovascular, 4182210 Dementia, 4027663 Peptic ulcer, 255334 Collagen disease, 134442 Systemic sclerosis, 80809 RA, 80800 Polymyositis, 80182 Dermatomyositis, 253549 Disorder of connective tissue, 374022 Hemiplegia, 46271022 CKD, 443392 Malignant neoplastic disease, 4147164, 4189640, 438112 Neoplastic disease, 194984 Disease of liver, 4212540 Chronic liver disease, 4148231 Hereditary hemochromatosis, 201820 and 442793 Diabetes, 4242843 Immunosuppression, 4153516 Patient immunocompromised (Observation domain), 433740 Immunodeficiency disorder, 439727 HIV infection, 4267414 AIDS, 432571 Malignant lymphoma (includes Hodgkin's disease), 317510 Leukemia.
- **Chronic lung disease.** Children of 4063381 Chronic disease of respiratory system include chronic sinusitis, rhinitis, laryngitis and pharyngitis (ENT), COPD 255573 and bronchiectasis. 4186898 Chronic lung disease does not include COPD. Asthma 317009 is under Disorder of respiratory system. So 4063381 is used exact, and the roots are listed.
- **Disease of liver.** Its descendants include viral hepatitis and Abscess of liver 201901.

## 8. Risk factors
- **Admissions.** 8715 Hospital admission, 4205408 Inpatient stay, 4214577 Inpatient care, 4138933 Admission to ICU (8 children), 3019044 History of Hospitalization (11337-3).
- **Procedures.** 4301351 Surgical procedure, 37204304 Implantation procedure, 1242869 Prosthetic arthroplasty of joint, 40481840 Arthroplasty, 4165384 Implantation of heart valve prosthesis, 4155973 Outpatient procedure, 4004517 Ambulatory surgery, 4179713 Endoscopic procedure, 4322976 Procedure. 40573496 Invasive procedure is non-standard.
- **Devices.** 4179206 CVC, 4124377 Venous catheter, 4121349 Vascular catheter, 4219637 Peripheral IV catheter, 4008499 Implantable venous catheter, 4070667 Urinary catheter, 4035421 Indwelling urinary catheter, 4145603 Urethral catheter, 4145656 Indwelling urethral catheter, 4063122 Nasogastric tube, 4107114 VP shunt device, 4188466 VP shunt procedure, 40492327 Drainage of CSF, 4102679 Cardiac valve prosthesis, 42538119 Transplanted heart valve present.
- **Generic devices.** 4169265 Device, 4060422 Catheter, 4139147 Drain, 4306146 Tube, 4223622 Implant, 4205702 Prosthesis, 4106154 Shunt, 437758 Dependence on enabling machine or device, 4222407 Urinary catheterization status (rejected).
- **Dialysis.** 40480136, 4181476, 4120120, 4019967, 4179226, 4324124, 40482357, 4177685, 46269984, 37209515.
- **Antibiotics.** 21602795 ATC J (1st level), 21601245 J06, 21601278 J07, 21602796 J01. ATC 5th-level codes map to RxNorm ingredients (for example 21603009 to 1797513 ciprofloxacin), and concept_ancestor links ATC classes to RxNorm.
- **Carriers and colonisation.**
  - Under 4280828: 1243997, 1076330, 603228, 1448347, 1448435, 3655685, 4015717, 4160574 VRE, 4160859 MRSA, 35621751 ESBL, 37115786.
  - Not under 4280828: 4084877 and 4338506 (carrier state of disorders), and the genetic carriers.
  - "Colonization of ..." concepts: 36684426, 36684433, 37157406, 37174492, 37174493, 40488480 (none are under 4280828).

## 9. Sites of infection and previous infections
- **Roots confirmed.** 4175297 LRTI, 255848 Pneumonia, 4238808 Empyema of pleura, 4028062 Infectious disease of abdomen, 196152 Peritonitis, 4326255 Abdominal abscess, 201901 Abscess of liver, 3655135 Infection of biliary tract, 195856 Cholangitis, 81902 UTI, 4311853 Upper UTI, 194997 Prostatitis, 4028265, 4119460 Infective endocarditis, 201093, 4320030, 4029043, 435613 Cellulitis, 4029803, 133547 Pyoderma, 133566 Necrotizing fasciitis, the Eron classes 44810826/7/8 and 44811383, 4028070 CNS infection, 435785 Meningitis, 378143 Encephalitis, 40480849 Abscess of brain, 4181811 Infection of vascular catheter, 4258835 Infection associated with catheter, 43021283, 42537216 CRBSI, 42537043 CLABSI, 4181583 URI, 4044878, 4208784, 372328, 4283893, 4226263, 4234533, 374655 Mastoiditis, 4214374 Epiglottitis, 72410 Infection of bone, 4262590 Infective arthritis, 4308690 Prosthetic joint infection, 4129391, 199067, 4021397, 4302765, 4102318 Puerperal sepsis, 4063697 Obstetric infection of breast, 4193988 Genital infection, 432250 Infectious disease, 432545 Bacterial infectious disease, 4327875 Infection of uncertain etiology, 44790687 Infection - uncertain origin (both children of 432250), 4328373 PUO, 132797 Sepsis, 196236 Septic shock (not under Sepsis).
- **Ancestor checks that shaped the sets.**
  - Cellulitis 435613 is not under 432250 or the SSTI roots; Cellulitis of skin is under Cellulitis and Skin lesion.
  - Infection of vascular catheter is under 4258835 and not under 4028265; CRBSI and CLABSI are under both.
  - Infection of biliary tract and pyelonephritis are under 4028062.
  - Cholecystitis is under 195856.
  - Bacterial meningitis is under 4028070, but Meningitis 435785, Encephalitis and Abscess of brain are not.
  - Abscess of liver is under 194984 only.
  - Osteomyelitis is under 72410; Infective discitis is under 4262590; Prosthetic joint infection is under 432250 only.
  - Puerperal sepsis, Empyema of pleura, Mastoiditis and Epiglottitis are under none of the roots.
  - Bacteremia 132736, Appendicitis, Diverticulitis and Dental abscess are under none of the roots and were not added.
- **No standard "site of infection" attribute exists.** Only the non-standard SNOMED 4084383 Source of infection was found.
