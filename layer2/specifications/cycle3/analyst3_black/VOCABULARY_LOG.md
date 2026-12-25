# VOCABULARY LOG

Searches ran over vocabulary/concept.tsv, concept_ancestor_direct.tsv (direct parent-child pairs, climbed or descended level by level), concept_relationship.tsv ('Maps to' and others) and concept_synonym.tsv. Tools: awk or grep -F in the C locale; the files have CRLF line endings. Release v5.0 27-AUG-25. The custom IMPACT-COHORTE vocabulary (8000000+) belongs to another cohort and was ignored.

## Answers and negation
- Yes/No: 4188539 Yes and 4188540 No (SNOMED); 45877994 Yes and 45878245 No (LOINC LA33-6 and LA32-8).
- Absent, Negative, Not detected, None, Not present, False, Unknown, Not applicable, No growth: SNOMED and LOINC forms, as in A5.
- Positive, Detected, Present: SNOMED and LOINC forms.
- Susceptibility interpretations: 4038110 and 36210475 Susceptible; 4307105 and 45884178 Sensitive; 4043352 and 45881795 Intermediate; 4148441 and 45878594 Resistant.

## Visits, history and windows
- 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit and 9201 are present; 8870 does not exist in this release.
- 1340204 History of event; 1340205-1340215 are the 'longer than' variants; 1340216-1340226 are the 'within' variants (1 month, 1 week, 1 year, 10 years, 2 months, 2 weeks, 3 months, 3 weeks, 3 years, 5 years, 6 months). All are standard (OMOP Extension).
- 4214956 History of clinical finding in subject and 4215685 History of procedure are non-standard and map to 1340204.
- 759832 maps to 1340204 plus value 37016308; 602609 maps to 1340204 plus value 37016724.

## Sepsis, symptoms and signs
- 132797 Sepsis.
- 196236 Septic shock is not under Sepsis; its parents are 201965 Shock and Acute infectious disease.
- Under Sepsis: the nine 'Septic shock co-occurrent ...' concepts and the site- or device-specific sepsis concepts (36715430, 44805136, 45768767, 1076394, 763165, 37395591).
- 437663 Fever: parent 4178904 Body temperature above reference range. Children include 4328373 Pyrexia of unknown origin, 4141062 Fever greater than 100.4 Fahrenheit (Measurement domain) and 4260205 Hyperpyrexia (children: 440285 Malignant hyperthermia, 4226022 Drug-induced hyperpyrexia).
- 37162916 Hyperthermia: parent 4166729; children 4181404 Heat stroke and 4320940 Hyperthermia in newborn. LOINC answers: 45879562 Hyperthermia, 45878866 Fever, 45884826 Hypothermia.
- 435371 Hypothermia: parent 3661548 Body temperature below reference range.
- Temperature concepts: 3020891, 4302666, 3006322, 4218834, 3025163, 3025085, 3022060, 4174894.
- Symptom concepts: 312437 Dyspnea, 254761 Cough, 200219 Abdominal pain (child 4167250 Renal pain, whose child is 4012551 Renal angle pain), 4152353 Loin pain, 4090433 Flank pain, 441408 Vomiting, 31967 Nausea (children include 27674 Nausea and vomiting), 197684 Dysuria, 196523 Diarrhea, 77074 Pain of joint, 4316083 Skin lesion (child 140214 Eruption), 378253 Headache, 4182327 Rib pain, 4012368 Increased frequency of urination (synonym pollakiuria), 4077967 Lesion of mucosa, 37016130 Lesion of oral mucosa, 4318379 Disorder of mucous membrane, 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder.
- Sign concepts: 444070 Tachycardia, 437390 Hypoxemia, 317376 Tachypnea, 317002 Low blood pressure (children are hypotension types only), 436222 Altered mental status (Observation domain; children 4162499 and 4027314).

## Comorbidities
- 201820 Diabetes mellitus; 4242843 Immunosuppression; 4122339 Drug-induced immunodeficiency; 433740 Immunodeficiency disorder; 4140977 Secondary immune deficiency disorder; 439727 HIV infection; 4267414 AIDS.
- 4329847 Myocardial infarction (child 314666 Old MI); 316139 Heart failure (child 319835 CHF); 321052 PVD; 3654996 PAD; 381591 CVD; 4182210 Dementia; 4186898 Chronic lung disease; 4063381 Chronic disease of respiratory system; 4027663 Peptic ulcer; 255334 Collagen disease (child of 253549); 374022 Hemiplegia; 46271022 CKD.
- 194984 Disease of liver. 4291005 Viral hepatitis and 198964 Chronic hepatitis C are under both 194984 and 432250. E83.110 maps to 4148231 Hereditary hemochromatosis (not under 194984). P78.81 maps to 4064161 Cirrhosis and 200524.
- Neoplasms:
  - 443392 Malignant neoplastic disease, 438112 Neoplastic disease, 432851 Metastatic malignant neoplasm, 439392 Primary malignant neoplasm.
  - 432571 Malignant lymphoma and 317510 Leukemia sit under 4147164, which is under 443392 and 4189640. 437233 Multiple myeloma.
  - Malignant neoplasm of spleen 193418 (C26.1) and of thymus 438368 (C37) are under 4212328, so 4212328 is not removed.
  - C77, C77.9 and C79.9 map to the Cancer Modifier concepts 36768587 Spread to lymph node and 36769180 Metastasis. C78 maps to 35225597 and C79.51 to 36769301 (both under 36769180). C78.00 maps to 36770283, which is under 36769180 through 35226181. C80.1 maps to 439392; D36.9 to 435506; D48.9 to 432582.

## Scores and age
- 42538860 Charlson Comorbidity Index; 715970 Age-adjusted Charlson.
- 1616852 SOFA Total Score; 36684937 SOFA (SNOMED); 1616328 SOFA panel; 37156961 maps to 36684937.
- 1616732 Quick SOFA score; 506600 qSOFA; 506601 maps to 506600.
- 3022304 Age (LOINC, Observation domain); 4265453 Age (SNOMED, Meas Value).

## MDRO risk factors
- 8715 Hospital admission (Observation domain, parent 4128596); 4205408 Inpatient stay; 3019044 History of Hospitalization.
- 4138933 Admission to intensive care unit, under 4137915 and then 4128596, so not under 8715. 45877945 is its LOINC answer.
- 4301351 Surgical procedure; 4121697 Surgery (Qualifier Value); 37204304 Implantation procedure; 1242869 Prosthetic arthroplasty of joint; 40481840 Arthroplasty; 4155973 Outpatient procedure; 4004517 Ambulatory surgery.
- Devices and procedures: 4124377, 4179206, 4121349, 4008499, 4214115; 4070667, 4035421, 4250000, 4222407; 4063122, 45772272, 4227418; 4107114, 4188466; 4102679, 4145884, 4145119, 42538119; generic 4169265 Device, 4223622 Implant, 4205702 Prosthesis, 4060422 Catheter, 4033677 Prosthetic implant.
- Dialysis: 4120120, 40480136, 4019967, 4146536, 4032243; 4324124, 40482357, 4021976, 4080169.
- 21602795 ATC J (classification). ATC 5th-level codes have no 'Maps to'; CONCEPT_ANCESTOR links ATC to RxNorm.

## Carriers and MDRO
- 4280828 Carrier of infectious organism has many children, including 35621751 ESBL carrier. 4160859 MRSA carrier and 4160574 VRE carrier are carrier-specific concepts.
- 4084877 Carrier state, disease not expressed has no children (parent 4106092).
- MDRO concepts: 45770553 Multidrug resistant organism and 37017134 Multidrug-resistant bacteria (Organism class); 37016308 Infection caused by multi drug resistant bacteria; 37017452 Drug resistance to antibacterial agent; 36307673 and 1621092 (LOINC answers); 1988251 and 21491103 (LOINC tests); 4249826 Resistant bacteria (Organism class).
- 37017619 MDR E. coli is under both E. coli and 37017134. 4019195 MRSA is under S. aureus.

## Microbiology
- 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa and 4321152 S. pneumoniae (all match the SNOMED codes of rows.csv). 4166716 Enterobacterales (417937002). 4259632 Organism (root). SNOMED Organism class: 34773 standard and 7829 non-standard concepts.
- Specimens: 4001225 Blood specimen, 4045667 Venous blood specimen (under 4001225), 4048506 Specimen.
- Culture tests: the bct and gct lists (see RATIONALE_1, isolates.sql). LOINC '[Susceptibility]' names were checked for the twelve drugs of item 99.

## Sites of infection
- 81902 (children include 4311853 upper UTI, 4220328 lower UTI, 198199 Pyelonephritis, 195588 Cystitis); 4175297; 255848; 4170143; 4181583; 4044878; 4028062; 3655135; 195856; 192956; 201093; 4320030; 4029043; 43021283; 4181811; 4149606; 42537216; 42537043; 4258835 (has urinary-catheter descendants); 4028265; 4119460; 72410; 141663; 4262590; 4308690; 4028070.
- Genital and obstetric: 4193988 Genital infection (children include 4207302 Male genital infection and 4193182 Female genital infection); 4129391 Female genital tract infection; 4102318 Puerperal sepsis; 4021397 Chorioamnionitis.
- Unknown site: 432250; 44790687; 4327875.
- Not used: 132736 Bacteremia, 4331670 Infection of bloodstream, and 4084383 Source of infection (non-standard).
