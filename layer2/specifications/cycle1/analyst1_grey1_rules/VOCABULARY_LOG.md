# VOCABULARY_LOG

Vocabulary: release v5.0 27-AUG-25, files in vocabulary/. Method: Grep on concept.tsv by concept_id (pattern
`^<id>\t`) and by exact name (`\t<name>\t`, case-insensitive); Grep on concept_relationship.tsv for 'Maps to',
'Maps to value' and 'Concept replaced by'; concept_ancestor_direct.tsv for direct parents and children; transitive
"is X under Y" checks by a read-only breadth-first walk of concept_ancestor_direct.tsv (awk, no files written). No
query of the instance was run. Searches are grouped by topic; "under" means a descendant in the hierarchy.

## 1. Visits, demographics, age
- 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit (Visit, standard): index date (G1).
- 8507 MALE (Gender): s3_07.
- Age concepts, all standard Observation: 3022304 Age, 3007191 Age - Reported, 3023631 Age calculated (LOINC), 4314456
  Current chronological age (SNOMED), 40766621 Current age or age at death (LOINC).

## 2. Answers, negations, positives
- Negations and non-answers (Meas Value / Qualifier Value, standard): 4188540 No, 45878245 No, 4132135 Absent,
  45884086 Absent, 9189 Negative, 45878583 Negative, 9190 Not detected, 45880296 Not detected, 4124462 None, 45878582
  None, 4272339 False, 4032324 No history of, 4030249 No past history of, 4253629 Known absent, 4139623 No growth,
  4129922 Unknown, 45877986 Unknown, 4301433 Not done.
- Negated-history attributes found and kept out of every set: 40481925 No history of clinical finding in subject,
  4189457 Clinical finding absent.
- Positives: 9191 Positive, 45884084 Positive, 4126681 Detected, 45877985 Detected, 4188539 Yes, 45877994 Yes, 4181412
  Present, 45879438 Present, 45877737 Yes, positive.
- High and low values: 4328749 High, 45876384 High, 4084765 Above reference range, 4155142 Abnormally high; 4267416 Low,
  45881666 Low, 4083207 Below reference range, 4155143 Abnormally low.

## 3. History and "in situ" mappings (G4)
- 1340204 History of event (OMOP Extension, standard, Observation) and 40770405 History of Procedure (LOINC).
- 4214956 History of clinical finding in subject -> Maps to 1340204. 4215685 History of procedure -> Maps to 1340204
  (no value). 4058419 History of surgery -> 1340204 + value 4301351 Surgical procedure. 4207283 History of drug therapy
  -> 1340204 + value 4216752 (generic drug therapy, not the drug).
- "In situ" findings (non-standard) -> 1340204 + value: 40486191 Central venous catheter in situ -> 4052413; 4208026
  Urinary catheter in situ -> 36715149; 42709970 Nasogastric tube in situ -> 4227418; 45763675 Ventriculoperitoneal shunt
  in situ -> 4188466; 42539099 Prosthetic heart valve in situ -> 4145884; 4265443 Device in situ -> 37204303 Insertion
  procedure.
- 4041259 Implantation of prosthetic device (deprecated) -> Maps to 37204304 Implantation procedure.
- 3021806 History of Medication use (LOINC, standard): added for s3_60.

## 4. Symptoms and signs
- Question attributes: 46234710 Symptom, 46234707 Complaint (LOINC), 37158809 Complaint, 37158808 Chief complaint,
  3019237 Chief complaint - Reported.
- Symptom ancestors (standard SNOMED): 437663 Fever, 312437 Dyspnea, 254761 Cough, 200219 Abdominal pain, 441408
  Vomiting, 197684 Dysuria, 196523 Diarrhea, 77074 Pain of joint, 31967 Nausea, 4316083 Skin lesion, 378253 Headache,
  4182327 Rib pain, 4012368 Increased frequency of urination, 4318379 Disorder of mucous membrane, 442121 Mucosal ulcer,
  37016130 Lesion of oral mucosa, 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder; renal fossa pain:
  4167250 Renal pain, 4012551 Renal angle pain, 4152353 Loin pain, 4090433 Flank pain.
- 4149860 Tenesmus: non-standard, deprecated, no valid 'Maps to' (E2, G12).
- Temperature: 4178904 Body temperature above reference range is the parent of 437663 Fever, 37162916 Hyperthermia and
  4260205 Hyperpyrexia; 4328373 Pyrexia of unknown origin is under 437663. 3661548 Body temperature below reference range
  is the parent of 435371 Hypothermia. Temperature attributes: 3020891 Body temperature (LOINC), 4302666 Body temperature
  (SNOMED), 45771331 Temperature.
- Signs: 444070 Tachycardia, 437390 Hypoxemia, 317002 Low blood pressure, 317376 Tachypnea, 436222 Altered mental
  status (Observation domain).

## 5. Comorbidities
- 201820 Diabetes mellitus, 4242843 Immunosuppression, 4153516 Patient immunocompromised, 433740 Immunodeficiency
  disorder, 438112 Neoplastic disease, 46271022 Chronic kidney disease, 316139 Heart failure, 4186898 Chronic lung
  disease, 255573 Chronic obstructive lung disease, 381591 Cerebrovascular disease, 321052 Peripheral vascular disease,
  4182210 Dementia, 194984 Disease of liver, 4329847 Myocardial infarction (314666 Old myocardial infarction under it),
  432571 Malignant lymphoma, 317510 Leukemia, 255334 Collagen disease, 253549 Disorder of connective tissue, 4027663
  Peptic ulcer, 4267414 AIDS, 439727 Human immunodeficiency virus infection, 374022 Hemiplegia.
- Haematological neoplasm ancestors removed from s3_36: 4189640, 4147164, 4212328, 4173971.
- Data dictionary item 21 lists ICD-10 C and D00 to D49 codes (so benign and in-situ neoplasms count in s3_36).

## 6. Scores
- 42538860 Charlson Comorbidity Index (SNOMED), 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension); no
  LOINC Charlson concept found.
- 36684937 Sequential Organ Failure Assessment (SNOMED), 1616852 SOFA Total Score, 1616328 Sequential Organ Failure
  Assessment SOFA (LOINC).
- 506600 qSOFA - quick Sequential Organ Failure Assessment (SNOMED), 1616732 Quick SOFA score SOFA.quick (LOINC).

## 7. Risk factors
- 8715 Hospital admission (Observation, under 4128596 Admission to establishment); 4205408 Inpatient stay; 3019044
  History of Hospitalization; 4138933 Admission to intensive care unit (under 4137915 Admission to department, not under
  8715).
- 4301351 Surgical procedure; 37204304 Implantation procedure and 37204303 Insertion procedure are siblings under
  4027403 (one shared direct child, 44808437). 43531648 Total knee replacement and 37157471 Total replacement of hip joint
  are under 37204304; 40481840 Arthroplasty is not. 4145119 and 4165384 (valve) are under 37204304 and 4301351;
  4188466 VP shunt is under 4301351 only; 4052413, 4227418, 4214115, 4322380, 4257824 are under 37204303.
- 4155973 Outpatient procedure, 4004517 Ambulatory surgery (under 4301351), 4322976 Procedure; 40573496 Invasive
  procedure is non-standard and maps to 4322976.
- Devices and procedures: 4124377 Venous catheter, 4179206 Central venous catheter, 4214115 Catheterization of vein,
  4052413 Central venous cannula insertion, 4322380 Insertion of peripherally inserted central catheter, 4070667 Urinary
  catheter, 4035421 Indwelling urinary catheter, 4145656 Indwelling urethral catheter, 36715149 Introduction of urinary
  catheter, 4257824 Insertion of catheter into urinary bladder, 4063122 Nasogastric tube, 4227418 Insertion of
  nasogastric tube, 4107114 / 4188466 Ventriculoperitoneal shunt, 4145119 Heart valve replacement, 4102679 Cardiac valve
  prosthesis, 4014682 Prosthetic valve, 42538119 Transplanted heart valve present, 4165384 Implantation of heart valve
  prosthesis or synthetic device, 4164278 Catheterization, 4169265 Device, 4060422 Catheter.
- Dialysis: 4120120 Hemodialysis, 46273700 Maintenance hemodialysis, 40480136 Dependence on hemodialysis, 4019967
  Dependence on renal dialysis, 4324124 Peritoneal dialysis, 4080169 Continuous ambulatory peritoneal dialysis, 40482357
  Dependence on peritoneal dialysis.
- 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (ATC 1st, classification): items 89 and 92 are coded in ATC J.

## 8. Infections, colonisation, MDRO
- 432250 Infectious disease, 432545 Bacterial infectious disease. Not under 432250: 4328373 Pyrexia of unknown origin,
  195588 Cystitis, 195856 Cholangitis, 132797 Sepsis, 4280828 Carrier of infectious organism. Under 432250: 196236 Septic
  shock, 37016308 Infection caused by multi drug resistant bacteria, 255848 Pneumonia, the catheter infections, 4291005
  Viral hepatitis, 439727 HIV infection, 4267414 AIDS.
- Sites: 81902 Urinary tract infectious disease (198199 Pyelonephritis under it through 192964 and 4311853), 4175297
  Lower respiratory tract infection, 4028389 Infectious disease of lung, 4028062 Infectious disease of abdomen (contains
  3655135 Infection of biliary tract and 4291005 Viral hepatitis; does not contain 81902 or the gynaecological sets),
  4320030 Soft tissue infection, 201093 Infection of skin and/or subcutaneous tissue, 4181811 Infection of vascular
  catheter, 1077006, 4326841, 4258835 Infection associated with catheter, 4181583 Upper respiratory infection, 4044878
  Infection of ear, 4028265 Infectious disease of cardiovascular system (does not contain 4181811, 132797 or 196236),
  4193176 Musculoskeletal infective disorder, 72410 Infection of bone, 4262590 Infective arthritis, 4028070 Infectious
  disease of central nervous system, 4193182, 4129391, 433823 (obstetric-gynaecological).
- No standard "site of infection" attribute: 4084383 Source of infection is a non-standard SNOMED attribute; LOINC
  hits are ESRD survey items only.
- 4280828 Carrier of infectious organism (under 4106092 Carrier of disorder); its children are all Observation domain.
- Organisms: 4259632 Organism; 4011683 Escherichia coli, 4209452 Klebsiella pneumoniae, 4149419 Staphylococcus aureus,
  4198675 Pseudomonas aeruginosa, 4321152 Streptococcus pneumoniae, 4166716 Enterobacterales.
- MDRO: 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism, 37018321 Extensively drug
  resistant bacteria (Organism class), 36307673 Multidrug-resistant organism (MDRO), 1621092 Multi-resistant (LOINC
  answers), LOINC tests 1988251, 21491103, 3032808, 3034634, 3035240.

## 9. Cultures, specimens, susceptibility
- 4001225 Blood specimen. Blood-specific cultures: 4107893 Blood culture, 3023368, 3005745, 3006673. Generic cultures:
  3002619 Bacteria identified in Specimen by Culture (LOINC 6463-4, named in items 77 and 84), 3024461, 3013867, 3042936,
  4189544 Microbial culture, 4016945 Bacterial culture.
- Susceptibility LOINC hierarchy concepts "<antibiotic> | Isolate | Antibiotic susceptibilities" (classification): the
  16 concepts listed in G10. Results: 4038110 Susceptible, 36210475 Susceptible (LOINC), 4043352 Intermediate.

## 10. Searched and not found or not used
- No standard concept for "hospital admission in the last month", "ambulatory invasive procedure" (other than the
  mapping to 4322976), "renal fossa pain" or "mucous membrane lesion" as such.
- No MePRAM custom vocabulary; the custom vocabulary IMPACT-COHORTE in vocabulary.tsv belongs to another cohort and is
  not used.
