# VOCABULARY LOG

**Source.** vocabulary/ (OMOP vocabulary v5.0, 27-AUG-25): concept.tsv, concept_relationship.tsv, concept_ancestor_direct.tsv (direct parent and child pairs only) and concept_synonym.tsv.

**Method.** All searches were read-only, with grep and awk over these files:
- **(N) Name search:** case-insensitive substring or exact match on concept_name, usually restricted to standard_concept = 'S' and the expected domain.
- **(R) Relationships:** "Maps to" and "Maps to value" for non-standard candidates, to find their standard targets (E2).
- **(A) Hierarchy:** descendant closures computed by breadth-first search over concept_ancestor_direct.tsv. The queries themselves use @cdm.concept_ancestor, which holds the same closure.
- **(X) Overlap checks:** the intersection of two closures, used to decide exclusions.

**Web.** Only ohdsi.github.io pages were consulted: the CDM v5.4 specification and the Themis convention pages (index, negative tags, records with values).

**Local vocabulary.** The IMPACT-COHORTE concepts (ids above 8,000,000) belong to another cohort and are not used. No item of this study is defined in them, and using them would mean guessing how this ETL was built.

## 1. Visits and the index date
- (N) "Emergency Room": 9203 Emergency Room Visit; 262 Emergency Room and Inpatient Visit; 9201 Inpatient Visit.
- (A) 262 is not a descendant of 9203, so both are listed in idx.

## 2. Answers and negation (E5)
- (N) Answer and Qualifier Value concepts named No / Yes / Absent / Present / Negative / Positive / Not detected / Detected / None / False / True / Unknown / Never / No growth / Not isolated, in SNOMED and LOINC.
  - Yes: 4188539, 45877994.
  - The negative set, and the positive set 9191, 45884084, 4126681, 45877985, 36032835, 4181412 and 45879438, are listed in ASSUMPTIONS.md.
- (N) "No history of": 4032324. "No history of clinical finding": 40481925. Both are kept out of hist.
- (N) "Resistant" / "Susceptible" / "Intermediate":

| Result | Concept ids |
|---|---|
| Resistant | 4148441, 45878594 |
| Susceptible | 4038110, 36210475 |
| Intermediate | 4043352, 45881795 |

## 3. History attributes (E4)
- (N) "History of event": 1340204 (OMOP Extension).
- (A) Its children are "History of event within 1 week ... 10 years" (1340216 to 1340226) and "History of event longer than ..." (1340205 to 1340215). Window ids:

| Window | Concept id |
|---|---|
| 1 month | 1340216 |
| 1 week | 1340217 |
| 1 year | 1340218 |
| 10 years | 1340219 |
| 2 months | 1340220 |
| 2 weeks | 1340221 |
| 3 months | 1340222 |
| 3 weeks | 1340223 |
| 3 years | 1340224 |
| 5 years | 1340225 |
| 6 months | 1340226 |

- (R) 4214956 "History of clinical finding in subject" is non-standard and maps to 1340204. ICD10 "Presence of device" codes map to 1340204 with a "Maps to value" of a procedure.
- (R) Z95.2 maps to 42538119 "Transplanted heart valve present" (used in s3_73).

## 4. Age, scores
- (N) Age: 3022304 Age (LOINC), 4314456 Current chronological age, 3007191 Age - Reported, 3023631 Age calculated, 4265453 Age (Meas Value).
- (N) Charlson: 42538860 Charlson Comorbidity Index (SNOMED, Measurement); 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension).
- (N) SOFA:
  - standard: 36684937 Sequential Organ Failure Assessment, 1616852 SOFA Total Score, 1616328 Sequential Organ Failure Assessment SOFA;
  - non-standard: 37156961, 37394662, 37394663 (read through source_concept_id).
- (N) qSOFA: standard 506600 (SNOMED) and 1616732 (LOINC 96791-9); non-standard 506601 "qSOFA ... score".

## 5. Microbiology
- (N, A) Organism root: 4259632 Organism.
- Species, exact: 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae. Group: 4166716 Enterobacterales.
- (A) 4019195 MRSA is a child of S. aureus. With the exact rule of rows.csv it goes to "Other bacteria".
- (N) Blood-culture tests:
  - 3023368 Bacteria identified in Blood by Culture (LOINC 600-7), 3005745, 3006673, 3045060, 3045264, 4107893 Blood culture (SNOMED);
  - generic cultures: 3002619 (LOINC 6463-4, the code of items 77, 84 and 104), 3024461, 3013867, 3011298, 3042936, 3000494, 4189544 Microbial culture, 4016945 Bacterial culture.
- (N, A) Specimen: 4001225 Blood specimen and its descendants (item 96: SNOMED 119297000).
- (N) MDRO:
  - 37017134 Multidrug-resistant bacteria, 37018321 Extensively drug resistant bacteria, 37016308 Infection caused by multi drug resistant bacteria;
  - plus explicit MDRO-related measurement and observation concepts: 36307673, 1621092, 1988251, 21491103, 3032808, 3034634, 3035240, 36311052, 4201099.
- (N) Susceptibility tests: LOINC names "<drug> [Susceptibility] ...". The first search missed the tall-man spellings (cefTRIAXone, cefTAZidime), so matching was changed to lower().

## 6. Symptoms and signs (sections 8 and 9 of RATIONALE_1)
- (N) English names of the item 33 values, plus their synonyms, among standard SNOMED Condition and Observation concepts: Fever 437663, Dyspnea 312437, Cough 254761, Abdominal pain 200219, Vomiting 441408, Dysuria 197684, Diarrhea 196523, Joint pain 77074, Nausea 31967, Skin lesion 4316083, Headache 378253, Rib pain 4182327, Increased frequency of urination 4012368.
- **Renal fossa pain.** (N) "renal pain" 4167250, "loin pain" 4152353, "flank pain" 4090433. (X) Renal pain and renal angle pain 4012551 are under Abdominal pain 200219, so they are removed from s3_12.
- **Tenesmus.**
  - (N) 4149860 Tenesmus is deprecated with no "Maps to", so it and its related source codes are read through source_concept_id (E2): 4012229, 3532823, 4279274, 4010540, 4118585, 4012228.
  - Standard descendants used: 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder.
  - 4012365 "No tenesmus" is a negation and is excluded.
- **Mucous membranes.** (N) 4318379 Disorder of mucous membrane, 442121 Mucosal ulcer, 37016130 Lesion of oral mucosa. (X) Stomatitis is under 4318379.
- **Fever, symptom versus sign.** (X) 4328373 PUO and 4141062 "Fever greater than 100.4 Fahrenheit" (Measurement domain) are under Fever 437663. Both are removed from s3_09; 4141062 is used in s3_29.
- **Signs.** (N) 444070 Tachycardia; 437390 Hypoxemia, 4306572 Hypoxia, 40493512 Oxygen saturation below reference range (Measurement domain); 317002 Low blood pressure; 37162916 Hyperthermia, 4178904 Body temperature above reference range; 317376 Tachypnea; 436222 Altered mental status; 3661548 Body temperature below reference range.
- **Temperature answers.** (A) 435371 Hypothermia is under 3661548. (N) LOINC answers 45879562 Hyperthermia and 45884826 Hypothermia (Meas Value), used for the value branches of s3_29 and s3_32.
- **Cross-check (X).** The symptom and sign sets were compared with the site-of-infection sets. Only PUO overlapped (with Fever), and it is removed.

## 7. Comorbidities
- (N) 201820 Diabetes mellitus; 4242843 Immunosuppression, 4153516 Patient immunocompromised, 433740 Immunodeficiency disorder; 438112 Neoplastic disease; 46271022 Chronic kidney disease; 316139 Heart failure; 4186898 Chronic lung disease; 381591 Cerebrovascular disease; 321052 Peripheral vascular disease, 317309 Peripheral arterial occlusive disease, 3654996 Peripheral arterial disease; 4182210 Dementia; 194984 Disease of liver; 4163735 Hemochromatosis; 4329847 Myocardial infarction; 432571 Malignant lymphoma; 317510 Leukemia; 255334 Collagen disease; 4027663 Peptic ulcer; 439727 HIV infection; 374022 Hemiplegia.
- Overlap and placement checks (X):
  - AIDS 4267414 is under 433740 Immunodeficiency, 439727 HIV and 432250 Infectious disease, so HIV is removed from s3_35.
  - Lymphoma and leukaemia are under Neoplastic disease, so they are removed from s3_36.
  - Old MI and AMI are under MI.
  - Chronic renal failure is under CKD. Dependence on haemodialysis is not.
  - Cirrhosis and chronic liver disease are under 194984. Hemochromatosis is not, so it is added explicitly.
  - Viral hepatitis 4291005 is under 194984, 4028062 Infectious disease of abdomen and 432250.
  - SLE is under Collagen disease 255334. RA is not.
  - COPD 255573, asthma 317009, bronchiectasis 256449 and ILD 4119786 are not under Chronic lung disease 4186898, so they are added explicitly. The descendants of 432250 are removed.

## 8. Risk-factor concepts
- **Hospital admission.** (N) 8715 Hospital admission (Observation domain, SNOMED procedure); 3019044 History of Hospitalization (LOINC 11337-3). (X) ICU admission 4138933 is not under 8715.
- **Antibiotics.** (N) 21602795 ATC J "Antiinfectives for systemic use"; its child 21602796 J01 "Antibacterials for systemic use" is not used alone, because item 89 is coded to the J hierarchy.
- **Surgery and procedures.**
  - (N) 4301351 Surgical procedure; 37204304 Implantation procedure; 4033677 Prosthetic implant (Device); 1242869 Prosthetic arthroplasty of joint; 4155973 Outpatient procedure; 4004517 Ambulatory surgery; 4322976 Procedure.
  - (R) 40573496 Invasive procedure (non-standard) maps to 4322976.
  - (X) Ambulatory surgery, the VP shunt procedure and heart-valve replacement are under 4301351. Heart-valve replacement is also under 37204304. Cardiac valve prosthesis is under 4033677. These overlaps are why s3_68 and s3_70 use exact matches.
- **Devices.**
  - (N) 4124377 Venous catheter, 4121349 Vascular catheter, 4008499 Implantable venous catheter; 4070667 Urinary catheter, 4145603 Urethral catheter, 4035421 Indwelling urinary catheter, 4145656 Indwelling urethral catheter; 4102679 Cardiac valve prosthesis; 4063122 Nasogastric tube; 4107114 VP shunt (device), 4188466 VP shunt (procedure); 4272314 Biomedical device; 4060422 Catheter.
  - (X) The venous and urinary catheters are under Catheter 4060422, and the CVC is under Venous catheter.
- **Dialysis.** (N) 4120120 Hemodialysis, 40480136 Dependence on hemodialysis, 4019967 Dependence on renal dialysis, 4146536 Renal dialysis, 4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis.
- **Carriers.** (N, X) 4280828 Carrier of infectious organism (Observation domain). Carrier of MRSA and asymptomatic carrier are under it, and 4280828 is not under 432250.
- **MDR infection.** (X) 37016308 is under 432250.

## 9. Infection and site concepts
- (N) Generic: 432250 Infectious disease; 4181583 Upper respiratory infection; 4328373 Pyrexia of unknown origin.
- (N) Site ancestors, with names as in concept.tsv:
  - 81902 Urinary tract infectious disease, 192964, 198199 Pyelonephritis, 195588 Cystitis, 4311853 Upper UTI;
  - 4028389, 4175297, 255848 Pneumonia, 4173813;
  - 4028062, 196152 Peritonitis;
  - 3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis;
  - 201093, 4320030, 435613 Cellulitis, 4029043, 4028864;
  - 4181811, 4149606, 4326841, 4258835;
  - 4044878, 4283893 Sinusitis, 372328 Otitis media, 4226263 Pharyngitis, 4234533 Tonsillitis;
  - 4028265, 4134889, 4119460 Infective endocarditis;
  - 72410 Infection of bone, 4180167, 4262590 Infective arthritis, 141663 Osteomyelitis;
  - 4028070, 4029499, 435785 Meningitis;
  - 4193988 Genital infection, 4129391, 199067 Female PID, 4200518 Infection of uterus.
- Placement checks (X, A):
  - Pneumonia is under LRTI and under Infectious disease of lung.
  - Infective arthritis is under joint infection. Osteomyelitis is under infection of bone.
  - Infection of the biliary tract, kidney infection and uterus infection are under 4028062. Cholangitis and cholecystitis are not under liver disease, and not under abdominal infection.
  - UTI 81902 is under 432250 only.
  - Bacteraemia and sepsis are not under cardiovascular infection.
  - Cellulitis and skin infections are not under Skin lesion. Stomatitis is under Disorder of mucous membrane.
  - Septic shock 196236 is not under Sepsis 132797. Its parents are Shock and Acute infectious disease.
  - None of the site ancestors has a descendant under Bacteraemia. 81902 and 4028062 each have one descendant under Sepsis.
- **Catheter infections** (A, closure of 4258835, 31 concepts):
  - The urinary-catheter infections are 4159655, 45763849 (both also under UTI), 43021260, 43021343, and the nephrostomy-catheter infection 37169696.
  - The peritoneal-dialysis-catheter infections are 43021985, 4330222, 4128368, 4126450, 46271136, 763528, 765865 and 4198021.
  - CLABSI 42537043, haemodialysis-catheter infections (764921 and others), 1077006 and 43021262 are not under 4181811 Infection of vascular catheter. This is why s3_85 uses the whole 4258835 tree minus the urinary and peritoneal-dialysis ones.
- **Liver.** (X) 55 concepts are under both 4028062 and 194984 once viral hepatitis is set aside. They include 3655650 Bacterial liver abscess and 194560 Amebic liver abscess. So 194984 is not removed from s3_82.
- **Male genital.** (X) desc. 4193988 Genital infection includes 4207302 Male genital infection. 161 descendants lie outside the female tract, and prostatitis concepts (1449990 and others) are under 4028062. Male genital infection therefore moves from s3_82 and s3_90 to s3_79.
