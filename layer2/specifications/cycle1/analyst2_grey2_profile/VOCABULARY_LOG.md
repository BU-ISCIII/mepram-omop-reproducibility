# Vocabulary log

## Setup
- **Release:** OMOP vocabulary v5.0 27-AUG-25 (`vocabulary/vocabulary.tsv`).
- **Files used:** concept.tsv, concept_ancestor_direct.tsv, concept_relationship.tsv, concept_synonym.tsv, relationship.tsv, vocabulary.tsv, domain.tsv.
  - concept_ancestor_direct.tsv holds only direct parent-child edges. Descendant sets and overlaps between sets were computed by breadth-first transitive closure in awk.
- **Tools:** awk and grep with `LC_ALL=C.UTF-8`. `grep -P` failed ("supports only unibyte and UTF-8 locales") and was replaced by awk regular expressions.
- **Custom concepts:**
  - No concept_id ≥ 2,000,000,000 exists, and there are no study-specific (MePRAM) concepts.
  - The IMPACT-COHORTE concepts (ids 8000000+) belong to another cohort and were ignored.
- **Each search:** name, synonym or code search in concept.tsv and concept_synonym.tsv; then standard flag, domain and class; 'Maps to' and 'Maps to value' in concept_relationship.tsv for non-standard hits; then descendants and overlaps.

## 1. Visits and index date
- 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, 9201 Inpatient Visit. There is no hierarchy link between 262 and 9203. Both are used.

## 2. Answer values
- **Yes/No/Positive:** 4188539 Yes, 4188540 No, 9191 Positive (SNOMED 10828004, the value DD gives for positive cultures), 9189 Negative, 4139623 No growth, 4148441 Resistant, 4038110 Susceptible.
- **NEG list** (SNOMED and LOINC answers): 4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4272339, 45880729, 35818789, 4139623, 42530718, 4142856, 42531041, 4069590, 45884153, 4124462, 45878582, 45878588, 4129922, 45877986, 45884595, 4294169, 45882470.
- **POS list:** 9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994, 4135944, 45879152, 4186921, 42530751, 36032835.
- **Susceptible or intermediate:** 4038110, 36210475, 4307105, 45884178, 4043352, 45881795, 4122854, 4223437, 4120896, 4225195, 45879260. **Resistant:** 4148441, 45878594, 4122853, 4223910.
- **High/Low (Meas Value):** 4328749 High (SNOMED), 45876384 High (LOINC LA9193-9), 4267416 Low (SNOMED), 45881666 Low (LOINC LA9194-7).

## 3. Attributes for OBSERVATION
- **History of event family (OMOP Extension, standard):**
  - 1340204 History of event;
  - 1340205-1340215 "longer than …";
  - the "within" windows: 1340216 1 month, 1340217 1 week, 1340218 1 year, 1340219 10 years, 1340220 2 months, 1340221 2 weeks, 1340222 3 months, 1340223 3 weeks, 1340224 3 years, 1340225 5 years, 1340226 6 months.
- **Non-standard history concepts that map to 1340204:** 4214956 History of clinical finding in subject, 4215685 History of procedure. Others: 3001062 History of Past illness (LOINC), 40770405 History of Procedure (LOINC). 40481925 "No history of clinical finding" is a negation and is never accepted.
- **Examples of "History of X" mapping to 1340204 + X:**
  - 4163874 History of MI → 4329847;
  - 761997 History of hemodialysis → 4120120;
  - 600783 History of PD → 4324124;
  - 759832 History of infection caused by MDR bacterium → 37016308;
  - 765465 "Hospital inpatient stay within past 30 days" → 1340216 + 4205408.
  - These confirm the attribute + value pattern (E4).
- **PRESENT attributes:** 4160001 Clinical finding present, 4160039 Co-morbid conditions, 46234706 Clinical finding, 46234708 Condition, 46234710 Symptom, 46234711 Problem, 37158808 Chief complaint, 3027027 Diagnosis (LOINC), 4234469 Diagnosis (SNOMED), 3025141 Reason for visit.
- **4084383 "Source of infection":** a non-standard Attribute with no 'Maps to'. It is an E2 source case, used in the site rows.

## 4. Symptoms (item 33)
| Search | Result | Decision |
|---|---|---|
| fever | 437663 Fever (Condition, S). Contains 4328373 Pyrexia of unknown origin and 4260205 Hyperpyrexia | << 437663 minus << 4328373 |
| dyspnoea | 312437 Dyspnea. Does not contain 317376 Tachypnea | << 312437 |
| cough | 254761 Cough | << 254761 |
| abdominal pain | 200219. Contains 4167250 Renal pain and 201690 Renal colic | subtract the renal-fossa candidates |
| renal fossa | candidates 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness, 201690 Renal colic | four candidates kept, renal colic excluded |
| vomiting, nausea, diarrhoea | 441408, 31967, 196523 | descendants |
| dysuria | 197684 | descendants |
| pollakiuria | 4012368 Increased frequency of urination (Observation domain); 79936 Polyuria is a different symptom | << 4012368 |
| joint pain, headache | 77074 Pain of joint, 378253 Headache | descendants |
| skin lesions | 4316083 Skin lesion (7,086 descendants; contains Eruption 140214; does not contain SSTI, cellulitis or skin infection) | << 4316083 |
| mucous membrane lesions | 4077967 Lesion of mucosa (contains 37016130 and 442121 Mucosal ulcer; no pharyngitis, sinusitis, cystitis or peptic ulcer) | << {4077967, 37016130} |
| rib pain | 4182327 Rib pain, 4330445 Pleuritic pain | both |
| tenesmus | 4149860 (SNOMED 267053000) is deprecated and non-standard with no 'Maps to', only 'poss_eq' to 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder. 4012229, 3532823 and 4279274 map to 4120294. 4012365 "No tenesmus" is standard (a negation) | E2: standard pair + source 4149860 |
- **Overlap check:** no symptom subtree contains a site-of-infection concept.

## 5. Signs (items 35-44, 59)
- **Findings:** 444070 Tachycardia, 317376 Tachypnea, 317002 Low blood pressure (27 descendants, no septic shock), 437390 Hypoxemia, 436222 Altered mental status (Observation domain, 4 descendants, no dementia).
- **Temperature:**
  - 4178904 Body temperature above reference range (SNOMED 50177009, which has "hyperthermia" as a synonym; contains Fever, PUO and 37162916 Hyperthermia);
  - 3661548 Body temperature below reference range (contains 435371 Hypothermia).
- **Domains:** all are Condition, except 436222 and 4012368 (Observation). They are reachable with the finding template.
- **Data dictionary check:** items 35, 37, 39, 41 and 43 are numeric vital signs; 36, 38, 40, 42 and 44 are categorical. Item 51 (SOFA cardiovascular) is "MAP < 70 mmHg".
- **Vital-sign concepts** (standard, Measurement):
  - temperature 3020891 (LOINC 8310-5), 4302666;
  - heart rate 3027018, pulse rate 4301868;
  - respiratory rate 3024171, 4313591;
  - systolic BP 3004249, 4217013;
  - blood pressure 4326744, panel 3031203;
  - mean BP 3027598, 4239021 (excluded); diastolic 3012888, 4154790 (not used);
  - O2 saturation 3013502, 3016502, 4196147, 40483579, 40762499.

## 6. Comorbidities
| Item | Concepts found | Notes |
|---|---|---|
| MI | 4329847 (contains 314666 Old MI) | |
| CHF | 316139 Heart failure (contains 319835 CHF) | |
| PVD | 321052 | no infection or neoplasm overlap |
| CVD | 381591 (732 descendants) | overlap with Infectious disease: 16 concepts (septic intracranial thrombophlebitis, syphilitic or tuberculous arteritis), subtracted; 8 neoplasm overlaps kept |
| Dementia | 4182210 | 9 infectious overlaps (HIV, prion or syphilitic dementia) kept |
| Chronic lung | 4186898 (88 descendants; does not contain COPD 255573); 4063381 rejected as too broad | 10 and 2 infectious overlaps kept (chronic infections of lung or COPD) |
| Peptic ulcer | 4027663 | |
| Collagenopathy | 255334, 253549 (contains SLE 257628, 255891, MCTD 4134867; not RA, dermatomyositis or SSTI), 4134537 | minus neoplasm and infection |
| Hemiplegia | 374022 | |
| CKD | 46271022 (contains 198185 CRF, 193782 ESRD) | |
| Neoplasia | 443392 (contains 432851, 439392, 4147164 haematological, 432571, 317510), 438112 Neoplastic disease | |
| Lymphoma, leukaemia | 432571 (contains NHL 4038838), 317510 | |
| AIDS | 4267414; 439727 HIV (contains AIDS) | |
| Liver | 194984 (992 descendants), 4291005 Viral hepatitis (90) | 194984 ∩ neoplasm = 385 concepts; 194984 ∩ 4028062 = 145 (90 viral hepatitis + abscesses, parasitic and syphilitic liver). 201901 Abscess of liver is the parent of the abscess concepts and is not under Infectious disease |
| Diabetes | 201820 | |
| Immunosuppression | 4242843 (1 descendant), 4153516, 433740 (contains AIDS) | minus HIV |

## 7. Scores, age, sex
- **Charlson:** 42538860 Charlson Comorbidity Index; 715970 Age-adjusted CCI (OMOP Extension).
- **SOFA:** 1616852 SOFA Total Score (LOINC 96790-1), 36684937 SOFA (SNOMED), 1616328 SOFA panel (LOINC 96789-3). 604789 is non-standard and maps to 36684937.
- **qSOFA:** 506600 (SNOMED, Measurement), 1616732 Quick SOFA score (LOINC 96791-9). 506601 is non-standard and maps to 506600.
- **Age:** 3022304 Age (LOINC 30525-0), 3007191 Age - Reported, 4265453 Age; 4010349 Age more than 65 years (Observation finding).
- **Sex:** 8507 MALE.

## 8. Windowed risk factors
- **Admission:**
  - 8715 Hospital admission (Observation domain, procedure class, 207 descendants);
  - 4205408 Inpatient stay;
  - 4138933 Admission to intensive care unit (Observation domain).
- **Surgery and procedures:**
  - 4301351 Surgical procedure (75,335 descendants) contains 4145884 Prosthetic replacement of heart valve, 4003037 Creation of CSF shunt, 4004517 Ambulatory surgery, 1242869 and 40481840;
  - 37204304 Implantation procedure (10,246 descendants) contains 4145884 and 1242869, but not 4003037;
  - 37204303 Insertion procedure contains 4214115, 40482732, 42709988, 4250000 and 4227418.
- **Invasive and outpatient procedures:** 40573496 Invasive procedure is non-standard and maps to 4322976 Procedure (the root). Also 4155973 Outpatient procedure and 4179713 Endoscopic procedure (not used).
- **Decision:** the DEVP subtraction set for the surgery rows (see ASSUMPTIONS G3).

## 9. Devices and dialysis
| Item | Device | Procedure | "In situ" or ICD-10 source → target |
|---|---|---|---|
| Venous catheter | 4124377 (contains CVC 4179206, 4008499), 4219637 PIV (under 4121349 Vascular catheter) | 4214115 Catheterization of vein (50 descendants, none venepuncture), 40482732, 42709988 | 3558697 → 1340204 + 4214115; 4231223/3556123 → 40482732; 4234785/3556122 → 42709988 |
| Urinary catheter | 4070667 (contains 4035421, 4145603) | 36715149, 4250000 | 4208026/3564680 → 36715149; 764927 → 4250000; 4234631, 3555913 suprapubic |
| NG tube | 4063122 | 4227418 | 3558950 → 4227418 |
| VP shunt | 4107114 | 4003037, 40492327 Drainage of CSF | 3586481, 3558896 → 4003037; Z98.2 35225434 → 1340204 + 40492327 |
| Prosthetic valve | 4102679 | 4145884 | 3558892 → 4145884; 3558910; Z95.2 35225415/45542495 → 42538119 |
| Other devices | generic 4169265, 4223622, 4205702, 4306146, 4139147, 45767987, 4280677, 4060422 | 37204303 | 4265443 Device in situ → 1340204 + 37204303; Z97.8 35225431 → 1340204 + 37204304; Z96.89 45547380 |
| Haemodialysis | — | 4120120 (contains 46273700), 4146536 Renal dialysis (contains HD) | 4019967 Dependence on renal dialysis (contains 40480136 HD and 40482357 PD; Z99.2 maps here); 761997 |
| Peritoneal dialysis | — | 4324124 (contains 4080169 CAPD) | 40482357; 600783 |

## 10. Previous infection, colonisation, MDR
- **Infectious disease 432250** (8,346 descendants):
  - contains UTI 81902, LRTI 4175297, pneumonia 255848, URTI 4181583, 4028062, 3655135, CRBSI 42537216, septic shock 196236, AIDS, HIV and 37016308;
  - does not contain peritonitis 196152, cholangitis 195856, cholecystitis 192956, cellulitis 435613, endocarditis 441589, meningitis 435785, PUO 4328373, the carrier states, sepsis 132797, bacteraemia 132736, pharyngitis 4226263, sinusitis 4283893, otitis media 372328 or abscess of liver 201901.
- **Carriers:** 4280828 Carrier of infectious organism (40 descendants, including 1243997, MRSA carrier 4160859, ESBL carrier 35621751, VRE carrier 4160574; not under Infectious disease); 1076330 Asymptomatic carrier on skin.
- **MDR:**
  - 37017134 Multidrug-resistant bacteria (26 descendants, including MDR E. coli 37017619, MDR K. pneumoniae 37017940, 37396650);
  - 4249826 Resistant bacteria (93 descendants, including MRSA 4019195, VRE 4034133, PRSP 4253018, 37118023, VRSA 4225532, 4249133, 36716392, 37017617 and 37017134);
  - 37016308 Infection caused by MDR bacteria;
  - 36307673 MDRO (LA27848-3), 1621092 Multi-resistant (LA31908-9), 36304673 Known bacterial drug resistant infection (LOINC 88096-3).
- **ATC:** 21602795 J ANTIINFECTIVES FOR SYSTEMIC USE (classification), 21602796 J01. Fifth-level ATC codes have "ATC - RxNorm" relationships and no 'Maps to'.

## 11. Microbiology
- **Culture tests (Measurement):** 3023368 (600-7), 3005745 (17928-3), 3006673 (17934-1), 3002619 (6463-4, DD items 77, 84), 3024461 (11475-1), 3013867 (634-6), 3042936 (43409-2), 3033740 (41852-5), 3009171 Fungus in blood (601-5), 4107893 Blood culture (SNOMED; descendants 4016944, 4006847, 4014500, 4252846, 4252847), 4189544 Microbial culture, 4024509 Urine culture.
- **LOINC groups:** 1092812 "Bacteria | Blood | Microbiology", 1092738 "Fungus | Blood | Microbiology", 37046498 "Bacteria | XXX | Microbiology"; 45876016 MICRO class (not used).
- **Specimens:** 4001225 Blood specimen (DD item 96 = 119297000), 4048506 Specimen (DD items 76, 83, 101 = 123038009).
- **Organisms:** root 4259632 Organism, 4249833 Domain Bacteria; 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae; 4166716 Enterobacterales contains E. coli and K. pneumoniae.
- **Sepsis:** 132797 (136 descendants). Septic shock 196236 is not a descendant; puerperal sepsis 4102318 is. Also 4000938 Bacterial sepsis.
- **Links:**
  - fact_relationship concepts 32668 Measurement to Specimen, 32669 Specimen to Measurement, 581410/581411 Observation ↔ Measurement, 581436/581437 parent/child measurement;
  - domain concept ids 21, 27, 36, 19, 10, 17, 13;
  - CDM field concepts: specimen_id 1147049/1147822, measurement_id 1147138/1147729, observation_id 1147165/1147762, condition_occurrence_id 1147127/1147663, procedure_occurrence_id 1147082/1147810, device_exposure_id 1147115/1147693, drug_exposure_id 1147094/1147707. Two ids per field, so the queries resolve the field concepts by vocabulary 'CDM', class 'Field' and the name prefix.

## 12. Susceptibility (phenotypes)
- For each drug, the LOINC Hierarchy "<drug> | Isolate | Antibiotic susceptibilities" and the LOINC Group "<drug>Susc|Isolate":
  - ampicillin 37042456/40657747; penicillin 37074113/40657990; penicillin G 37052798/40657986;
  - methicillin 37060998/40657946; oxacillin 37025855/40657979; vancomycin 37042923/40658078;
  - amoxicillin+clavulanate 37038447/40657742; piperacillin+tazobactam 37055082/40657994;
  - cefTRIAXone 37050543/40657820; cefotaxime 37030670/40657795; cefepime 37022081/40657783; cefTAZidime 37061061/40657813;
  - ciprofloxacin 37048138/40657836; meropenem 37070099/40657944;
  - ceftolozane+tazobactam 37071989/40657818; cefTAZidime+avibactam 37075895/40657810.
- No two drug subtrees overlap (checked). LOINC uses tall-man names.
- The "[Susceptibility]" tests found include 3009403, 3025242, 3024831, 3009016, 3004705, 3014271, 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627 and 43533628.

## 13. Site of infection (item 45)
- Ancestors chosen: see RATIONALE_2. The overlaps checked:
  - 4028062 contains biliary 3655135, upper UTI 4311853, pyelonephritis 198199, infection of uterus 4200518, and all of viral hepatitis 4291005;
  - 4028265 contains 4119460 and CRBSI 42537216;
  - 4258835 contains 4181811, 4149606, 42537216 and 1077006;
  - 4193988 contains 4129391, 4060296, 199067 and 4200518;
  - 4320030 contains 201093 and 4029043;
  - 195856 contains 192956;
  - 81902 contains 4311853 and 198199;
  - 72410 contains 141663; 4180167 contains 4262590;
  - 4099350 GU infection contains UTI and genital infection (not used);
  - 4175297 LRTI contains 4028389 and 255848.
- **Decision:** subtraction directions as in ASSUMPTIONS G3; Unknown is the complement of the union of the 11 sets.

## 14. Concepts not found or not usable
- No standard "tenesmus" concept without a qualifier (E2 source used).
- No standard "Source of infection" attribute (E2 source used).
- No custom concepts for the eCRF items, the qSOFA components or the resistance phenotypes.
- No single standard concept for the "Other indwelling devices" item; generic device concepts are used.
