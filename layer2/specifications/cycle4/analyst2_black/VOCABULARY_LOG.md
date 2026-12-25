# VOCABULARY_LOG.md

## Source and method
- **Files.** vocabulary/concept.tsv, concept_relationship.tsv, concept_ancestor_direct.tsv (direct parent-child pairs only) and concept_synonym.tsv. Release v5.0 27-AUG-25. RxNorm Extension, dm+d, OMOP Genomic, HemOnc and Cohort were excluded (README.txt).
- **Tools.** Searches used grep -E and awk -F'\t' under LC_ALL=C.UTF-8, because grep -P failed with "unibyte/UTF-8 locales only". Exact-name matching was done on the name column ($2), because whole-line grep matched domain names such as "Condition".
- **Descendants.** concept_ancestor_direct.tsv only has direct links, so I computed descendants with a breadth-first walk over it. This was used to check the contents of sets and possible collisions. The SQL itself uses `@cdm.concept_ancestor`.
- **Mappings.** For non-standard candidates, I followed 'Maps to' and 'Maps to value' in concept_relationship.tsv (E2, E4).

## Answer, negation and qualifier concepts
- **Searches.** Exact names "No", "Yes", "Negative", "Positive", "Not detected", "Detected", "Absent", "Present", "Unknown", "Not done", "Normal", "Resistant", "Susceptible", "Growth" and "No growth", in the SNOMED and LOINC answer classes.
- **Negative answers kept:** 4188540/45878245, 9189/45878583, 9190/45880296, 4132135/45884086, 4253629, 45878588, 4124462/45878582, 4272339/45880729, 4139623/42530718, 4129922/45877986, 4301433/45878559, 4294169/45882470, 4069590/45884153 and 4038110/36210475.
- **Positive answers kept:** 9191/45884084, 4126681/45877985, 4181412/45879438, 4188539/45877994, 36032835/44803518, 4135944/45879152, and Resistant 4148441/45878594.
- **Negating attributes:** 4189457 Clinical finding absent, 40481925 No history of clinical finding in subject, 4166732 No history of procedure, 4030249 No past history of and 4032324 No history of.
- **Direction flags:** High 4328749/45876384, Above reference range 4084765, Low 4267416/45881666, Below reference range 4083207.

## Attribute (question) concepts
- **History.** Searched "History of" across the Observation domain.
  - 1340204 History of event is the standard target. 4214956 History of clinical finding in subject, 4215685 History of procedure, 4207283 History of drug therapy and 4058419 History of surgery are non-standard and map to 1340204. 4058419 also has 'Maps to value' 4301351.
  - **Key finding:** 1340204-1340226 is a family of temporal variants. Examples: 1340216 within 1 month, 1340217 within 1 week, 1340218 within 1 year, 1340222 within 3 months, 1340205 longer than 1 month ago, 1340207 longer than 1 year ago.
  - Evidence of use: 765465 "Hospital inpatient stay within past 30 days" maps to 1340216 with value 4205408, and 4207160/40302153 "H/O: Admission in last year…" map to 1340218 with value 8715.
  - Other history attributes: LOINC 3021806/3027619 History of Medication use, 40770405 History of Procedure, 3002660 History of Past illness Narrative, 3019044 History of Hospitalization and 3035885 Problem list - Reported; SNOMED 4160039 Co-morbid conditions and 4160001 Clinical finding present; LOINC 46234706 Clinical finding.
  - Family-history concepts were found and excluded.
- **Symptom attributes.** 3019237 Chief complaint - Reported, 37158808 Chief complaint, 37158809 and 46234707 Complaint, 46234710 Symptom, 4303401 Finding reported by subject or history provider, 3025141 Reason for visit. Sign attribute: 4217210 Sign. Diagnosis attribute: 3009860 Hospital admission diagnosis.
- **Not found.** No standard "site of infection" observable exists, so P3 for sites accepts any non-history attribute.

## CDM metadata concepts
- **Field concepts** (two ids each):

  | Field | Ids |
  |---|---|
  | measurement_id | 1147138, 1147729 |
  | observation_id | 1147165, 1147762 |
  | specimen_id | 1147049, 1147822 |
  | condition_occurrence_id | 1147127, 1147663 |
  | procedure_occurrence_id | 1147082, 1147810 |
  | drug_exposure_id | 1147094, 1147707 |
  | device_exposure_id | 1147115, 1147693 |

- **Domain ids:** Measurement 21, Observation 27, Specimen 36, Condition 19, Procedure 10, Drug 13, Device 17.
- **FACT_RELATIONSHIP concepts:** 32668/32669 Measurement↔Specimen, 581410/581411 Observation↔Measurement, 581436/581437 parent/child measurement. All relationship ids are accepted.
- **Visits and person:** 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, 9201 Inpatient Visit, 32037 Intensive Care. Gender 8507 MALE.
- **Condition status 32890-32911:** 32906 Resolved condition is used. The admission, primary and secondary statuses were reviewed and not needed.

## Sepsis and bloodstream infection
- 132797 Sepsis. Its children include septic-shock concepts that are also under 196236 Septic shock, and 196236 is not a descendant of 132797. Hence the set desc(132797) EXCEPT desc(196236).
- 4102318 Puerperal sepsis is under 132797 only.
- 132736 Bacteremia, whose parent is 4199233 Infectious agent in bloodstream, is not under Sepsis. 4202922 Fungemia and 4331364 Candidemia were also found.
- 'Has causative agent' exists in concept_relationship (for example 4327861 → 4149419).
- Hierarchy check: 42537216 CRBSI and 42537043 CLABSI are not under Bacteremia.

## Symptoms and signs
- **Symptom concepts:**
  - Fever 437663. Its parent is 4178904 Body temperature above reference range. Children include 4141062 Fever greater than 100.4 Fahrenheit (Measurement domain) and 4328373 Pyrexia of unknown origin.
  - Cough 254761, Dyspnea 312437, Vomiting 441408, Dysuria 197684, Diarrhea 196523, Nausea 31967.
  - Abdominal pain 200219, whose children include 4167250 Renal pain and 4164371 Ureteric pain. 4152353 Loin pain and 4090433 Flank pain are not under 200219. 4010657 is Renal angle tenderness.
  - Pain of joint 77074, Headache 378253, Rib pain 4182327, Increased frequency of urination 4012368 (Observation domain).
  - Skin lesion 4316083 has 216 descendants, including cellulitis, carbuncle and skin neoplasm, so it is used exact.
  - Mucosa: 4077967 Lesion of mucosa (its descendants include carcinomas), 4318379 Disorder of mucous membrane, 37016130 Lesion of oral mucosa.
- **Tenesmus.** Standard concepts are 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder. These are deprecated (D) and have no valid Maps to: 4149860 Tenesmus, 4012228 and 40304491 Tenesmus present, 4118585, 40319943 and 44813617 [D]Tenesmus. These map to 4120294: 4279274, 4012229 and 3532823. 4012365 No tenesmus is a negation.
- **Sign concepts:** Tachycardia 444070, Hypoxemia 437390, Low blood pressure 317002, Tachypnea 317376, Altered mental status 436222 (Observation domain). Hypothermia 435371, whose parent is 3661548 Body temperature below reference range. Hyperthermia 37162916, whose parent is 4166729 and which is not under Fever.
- **Vital-sign concepts:**
  - Temperature: 3020891, 4302666, 3006322, 3025085, 3022060, 4143731, 4174894, 4215364.
  - Heart rate: 3027018, 4301868. Respiratory rate: 3024171, 4313591.
  - Blood pressure: 3004249, 4152194, 3027598, 4239021, 4326744, 3012888, 3031203, 36203185, 40758413.
  - Oxygen saturation: 3016502, 40762499, 3013502, 4196147, 40483579, 4011919.

## Comorbidities
- **Concepts:**
  - Diabetes mellitus 201820.
  - Immunosuppression 4242843, Patient immunocompromised 4153516, Immunodeficiency disorder 433740. AIDS 4267414 sits under 433740 through 4140977.
  - Neoplastic disease 438112. Haematological groupers: 4189640, 4185782, 432571, 37151896, 317510, 437233, 4175485, 4079147, 4186240. I confirmed that 432571, 317510 and 437233 are under 4189640.
  - Chronic kidney disease 46271022. Heart failure 316139, with 319835 Congestive heart failure as a child. Chronic lung disease 4186898, and COPD 255573, which is not under it.
  - Cerebrovascular disease 381591, PVD 321052, Dementia 4182210.
  - Disease of liver 194984, which contains Viral hepatitis 4291005. Hereditary hemochromatosis 4148231 (E83.110). Cirrhosis 4064161.
  - Myocardial infarction 4329847. Malignant lymphoma 432571, Hodgkin lymphoma 37151896, Leukemia 317510.
  - Collagen disease 255334, which contains SLE, Sjogren, PMR and MCTD. 253549 Disorder of connective tissue (synonym "Connective tissue disease") has broad descendants, so it is used exact. Also 134442, 80182, 80800, 80809.
  - Peptic ulcer 4027663, HIV infection 439727, Hemiplegia 374022.
- **Collision check.** I walked the descendants of all 29 comorbidity, sepsis and carrier roots and tested them against about 70 symptom, sign, site and infection roots. The only hit was 194984 ⊃ 4291005 Viral hepatitis, which is intended.

## Scores and age
- **Charlson:** 42538860 (SNOMED 762713009, Measurement) and 715970 Age-adjusted Charlson comorbidity index (OMOP Extension).
- **SOFA:** 36684937 (SNOMED), 1616852 SOFA Total Score (LOINC 96790-1), 1616328 SOFA panel (96789-3). 1617469 Modified SOFA was rejected.
- **qSOFA:** 506600 (SNOMED) and 1616732 (LOINC).
- **Age:** 3022304 Age (LOINC 30525-0), 3007191 Age - Reported, 4314456 Current chronological age.

## Risk factors
- **Hospital admission.**
  - 8715 Hospital admission (Observation domain) has 207 descendants, including emergency-room admission variants: 4176269, 4248556, 762839 and others. 4138933 Admission to intensive care unit is not under 8715.
  - 4205408 Inpatient stay has 16 descendants (stay durations).
  - Searches for "recent", "last month/year" and "within" with hospital or admission found 765465 (see above), 4207160 and 40302153. 915647/915648 (HCPCS) and 45879055 (LOINC answer) were not used.
- **ICU:** 4138933 and its 8 descendants. LOINC 1259883 and 1260097 are identifiers or timestamps, and were not used.
- **Surgery:** 4301351 Surgical procedure. Many concepts map to 1340204 with value 4301351, including H/O: surgery, Personal history of surgery and Past surgical history of.
- **Prosthetic surgery:** 1242869 (293 descendants), 40481840 (862), 37204304 Implantation procedure (10,246, so used exact), and 4152780 Presence of orthopedic joint implant.
- **Ambulatory procedures:** 4004517 Ambulatory surgery, 4155973 Outpatient procedure.
- **ICD-10 Z-code mapping checks:**

  | Codes | Maps to | Value |
  |---|---|---|
  | Z95.2, Z95.4 | 42538119 | |
  | Z95.8, Z95.828 | 1340204 | 4040722 |
  | Z96.0 | 1340204 | 4042840 |
  | Z97.8, Z96.89 | 1340204 | 37204304 |
  | Z98.2 | 1340204 | 40492327 |
  | Z99.2 | 4019967 | |
  | Z99.8 | 437758 | |
  | Z49.1, Z49.2 | 4032243 | |
  | Z49.0 | 4301680 | |
  | Z45.2 | 4112122 | |
  | Z46.6 | 4047347 | |

- **Device and catheter sets:**
  - Venous: devices 4124377 (10 descendants), 4219637, 4179206, 4008499; procedures 4214115 (50), 4311035 (33), 4322380, 42536500, 4052413.
  - Urinary: 4070667 (66), 4145603 (49), 4250000, 4076762, 4222407.
  - Nasogastric: 4063122, 4227418, 4047288, 3657523.
  - VP shunt: 4107114, 4188466, 4003037 (63), 40492327 (18).
  - Valve: 4102679 (30), 42538119, 4165384, 4013355 (199), 44783274, 4145119 (166), 4145884 (106), 4290755.
  - Haemodialysis: 4120120 (32), 40480136, 4181476, 46273700, 4019967 (11), 4146536 (45), 4179226. 4032243 Dialysis procedure is the parent of both renal and peritoneal dialysis, so it is used exact.
  - Peritoneal: 4324124, 40482357, 4080169, 4323627, 4177685.
  - Generic devices: 4060422 Catheter (423), 4223622 Implant (1,238), 4033677 (459), 4272314 Biomedical device (6,364, including specimen containers), 4139147 Drain, 437758 (29), 439388.
  - I checked the descendants of these sets for blood-sampling or specimen concepts. Only the generic device groupers and dialysis-circuit procedures matched, and the generic groupers are used exact.
- **"In situ" search.** I searched for "catheter, tube or shunt in situ / present / status" findings. There are no standard status concepts for items 68-71.
- **Antibiotics:** 21602795 ATC J (classification). ATC 5th-level codes have 'Maps to' RxNorm ingredients, for example 21602898 → 1777806.

## Infections, sites, colonisation, MDR
- **Infection roots.** 432250 Infectious disease has 8,346 descendants. It contains the site roots 255848, 4175297, 4170143, 4028062, 3655135, 81902, 4028265, 4119460, 201093, 4320030, 4029043, 443600, 4028070, 4181811, 4149606, 42537216, 42537043, 1077006, 4326841, 43021262, 4044878, 4181583, 257011, 72410, 4262590, 141663, 80482, 4129391, 4193988, 4200518, 199067 and 37016308, plus 196236 Septic shock.
- **Roots outside 432250:** 435613 Cellulitis, 195856 Cholangitis, 192956 Cholecystitis, 132797 Sepsis, 4280828 Carrier.
- **Exclusion roots** (132736, 4202922, 194984, 439727, 4267414) contain no site root.
- **Other site findings:**
  - 4311853 Upper urinary tract infection is under 4028062.
  - Obstetric searches: 4060296 and 45768620 are under 4129391 and 4193988. 4075295 Postnatal infection was added. 4060295 (kidney infection in pregnancy) is under 81902. 4102318 Puerperal sepsis is under Sepsis.
  - Unknown-site searches found no standard "infection of unknown site". 432545 Bacterial infectious disease was used exact.
- **Colonisation.** 4280828 Carrier of infectious organism (Observation domain) has 40 descendants, including 4016358 Staphylococcus carrier, 4160859 MRSA carrier, 4160574 VRE carrier, 1243997 and 3655685.
- **MDR.**
  - Organisms: 37017134 Multidrug-resistant bacteria (under 4249826), 37018321 XDR, 37018324 PDR.
  - Infection: 37016308 Infection caused by multi drug resistant bacteria.
  - Attributes: 40761210 MDRO (MDSv3) and 37154632 Type of antimicrobial resistant organism.

## Microbiology
- **Organisms.**
  - Root 4259632 Organism.
  - Named species: 4011683 E. coli (112283007), 4209452 K. pneumoniae (56415008), 4149419 S. aureus (3092008), 4198675 P. aeruginosa (52499004), 4321152 S. pneumoniae (9861002). 4166716 is Enterobacterales (417937002).
  - Resistance organisms: 4019195 MRSA, 36716392 MR coagulase-negative staphylococcus, 4034133 VRE, 4225532 VRSA, 4232582 GRSA, 37118023 Ampicillin resistant bacteria, 4253018 Penicillin resistant S. pneumoniae.
- **Culture tests.**
  - 4107893 Blood culture, with children 4016944, 4252846, 4252847, 4006847 and 4014500.
  - LOINC 3023368 (600-7), 3005745 (17928-3), 3006673 (17934-1), 3002619 (6463-4), 3024461 (11475-1), 3033740 (41852-5), 3013867 (634-6), 3042936 (43409-2), 46235829 (76346-6).
  - SNOMED 4189544 Microbial culture and 4016945 Bacterial culture (104178000).
  - Specimens: 4001225 Blood specimen (119297000). Urine culture 4024509 and urine specimen 4046280 were not used.
- **Susceptibility tests.** LOINC "[Susceptibility]" tests, none of which have descendants: 3009403, 3025242, 3024831, 3009016, 3004705, 3023852, 3014271, 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628.
