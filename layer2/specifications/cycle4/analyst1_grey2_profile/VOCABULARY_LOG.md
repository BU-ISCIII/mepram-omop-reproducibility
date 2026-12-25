# VOCABULARY_LOG

## Method

- **Files:** vocabulary release v5.0 27-AUG-25, read from the files under vocabulary/:
  - concept.tsv, concept_relationship.tsv, concept_ancestor_direct.tsv (direct parent and child pairs only), concept_synonym.tsv, vocabulary.tsv, domain.tsv, concept_class.tsv and relationship.tsv.
- **How I searched:** with grep and awk only; I never read a file whole.
  - Names: case-insensitive regular expressions over concept_name, filtered by vocabulary_id, domain_id and standard_concept.
  - Mappings: concept_relationship.tsv filtered on relationship_id "Maps to" and "Maps to value" (column 2).
  - Hierarchy: a breadth-first walk over concept_ancestor_direct.tsv, upward to test whether X sits under Y and downward to list or count a subtree. No full CONCEPT_ANCESTOR table was available offline. The SQL uses @cdm.concept_ancestor, which contains the same closure.
- **Web:** only ohdsi.github.io (the Themis pages); nothing there changed a decision.
- **ETL:** I made no attempt to find out how the ETL was built.

## 1. Release and local vocabularies

- README.txt and vocabulary.tsv: release v5.0 27-AUG-25.
- The only local vocabulary is "IMPACT-COHORTE" (concept_id 8000000 and above). It codes a Spanish population cohort; I checked its concepts and none concerns sepsis, cultures or MePRAM items. It is not used.
- There are no concept_ids of 2,000,000,000 or above.

## 2. Visit, gender, answers, attributes

- **Visits:** 9203 Emergency Room Visit and 262 Emergency Room and Inpatient Visit (Visit, standard).
- **Gender:** 8507 MALE.
- **Positive answers (POS):** 9191 and 45884084 Positive, 4188539 and 45877994 Yes, 4126681 Detected, 4181412 Present.
- **Negative answers (NEG):** 24 SNOMED and LOINC concepts named No, Negative, Absent, Not detected, Not present, False and similar (list in ASSUMPTIONS).
- **Current attributes:** 4160001 Clinical finding present, 3027027 Diagnosis, 3025141 Reason for visit, 4206460 Problem, 3049423 Symptoms [RFC], 3013360 History of Present illness.
- **History attributes:** 1340204 History of event (OMOP Extension, standard), 4214956, 4188893 and 4215685 (non-standard), 3001062 History of Past illness, 4160039 Co-morbid conditions, 3035885 Problem list – Reported.
- **CDM field concepts for event links:** 1147127 and 1147663 condition_occurrence_id; 1147138 and 1147729 measurement_id; 1147165 and 1147762 observation_id; 1147049 and 1147822 specimen_id.

## 3. Sepsis and microbiology

- **Sepsis:** 132797 Sepsis (standard); 196236 Septic shock, which is excluded because it is a separate item; the non-standard Observation concepts 3545371, 3545372 and 3573860 "Sepsis", used as sources.
- **Blood cultures:**
  - LOINC and SNOMED tests named "identified in Blood by … culture": 3023368, 3005745 aerobe, 3006673 anaerobe, 3027095 #2, 3017348 #3, and so on; 24 concepts in total.
  - Generic culture tests, used only when linked to a blood specimen: 3002619, 3024461, 3013867, 4189544 Microbial culture, 3042936 (isolate).
- **Specimen and organisms:** 4001225 Blood specimen; 4259632 Organism, the root of organisms.
- **Species:** 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae.
- **Groups:** 4166716 Enterobacterales.
- **MDRO:** 45770553 Multidrug resistant organism, 37017134 Multidrug-resistant bacteria, 36307673 MDRO (LOINC answer), 1621092 Multi-resistant, 1988251 MDR gram-negative classification (Measurement), 44806682 Infection resistant to multiple antibiotics, 761972, 40486500.
- **Susceptibility:**
  - LOINC "<antibiotic> [Susceptibility]" tests. Their names mix letter case (cefTRIAXone, cefTAZidime), so a case-sensitive grep missed them; phenotypes.sql matches the names with ILIKE.
  - Resistant values: 4148441 and 45878594.
  - Resistant organisms: 4019195 MRSA, 46272514, 4034133 VRE, 4225532 VRSA, 4249133 VISA/VRSA, 4253018 penicillin-resistant S. pneumoniae, 37118023 ampicillin-resistant bacteria.
- **Carriers:** 4280828 Carrier of infectious organism, plus the colonisation findings 36684426, 36684433, 37174492, 37174493.

## 4. Scores and age

- **Charlson:** a grep for "charlson" returns only 42538860 Charlson Comorbidity Index and 715970 Age-adjusted Charlson comorbidity index. There are no component concepts.
- **SOFA:** 36684937, 1616852, 1616328 (standard); 37156961, 37394662, 37394663, 604789 (non-standard).
- **qSOFA:** 506600 and 1616732 (standard); 506601 and 506602 (non-standard); 1619525 is a LOINC component and is not used.
- **Age:** 3022304, 3007191, 40766621, 4314456, 4265453 (standard); 40266879 and 40567867 (non-standard); 4010349 Age more than 65 years.

## 5. Symptoms and signs

- **Symptom roots, all verified as standard:** 437663 Fever, 312437, 254761, 200219, 441408, 197684, 196523, 77074, 31967, 4316083, 378253, 4182327, 4012368, 4077967, 4120294, 37205044.
  - The renal-fossa set is 4152353, 4167250, 4090433, 4012551, 4010657.
  - Exclusions from Fever: 4328373 Pyrexia of unknown origin and 4141062 Fever greater than 100.4 °F (Measurement domain).
  - Tenesmus: 15 non-standard source concepts are listed explicitly; "No tenesmus" (4012365, 40304490) is excluded.
- **Signs:**
  - Roots: 444070 Tachycardia, 437390 Hypoxemia, 4306572 Hypoxia, 317002 Low blood pressure, 37162916 Hyperthermia, 4178904 Body temperature above reference range, 4166729, 317376, 436222, 435371, 3661548.
  - Non-standard or answer concepts: 40316030, 40350983, 40478545, 40510985, 40616788, 45876625, 45877010, 45883922, 36307852.
  - Vital-sign attributes:
    - heart rate: 3027018, 3003841, 4239408, 4301868;
    - respiratory rate: 3024171, 4313591;
    - SpO2: 40762499, 3016502, 3013502, 4011919, 4196147, 3024385;
    - blood pressure: 3004249, 4152194, 3027598, 4239021, 4326744, 36203185, 40758413;
    - temperature: 3020891, 4302666, 45771331, 3006322, 3022060, 3025085, 3025163.
  - Directional values: High 4328749 and 45876384; Above reference range 4084765; Increased 4146067 and 36032515; Elevated 1620380; Low 4267416 and 45881666; Below reference range 4083207; Decreased 4053347 and 1990315.

## 6. Comorbidities

- **Roots verified as standard Condition concepts:** 201820, 4242843, 4153516 (Observation), 433740, 438112, 46271022, 316139, 4186898, 381591, 321052, 3654996, 4182210, 194984, 4329847, 432571, 317510, 255334, 253549, 4027663, 4267414, 439727, 374022.
- **Cross-ancestry walk among the roots:**
  - 443392 and 432851 sit under 438112.
  - 432571, 317510 and 437233 sit under 438112, 4147164 and 4189640.
  - 4267414 AIDS sits under 433740 and 439727 (hence the exclusion in s3_35).
  - 3654996 sits under 321052.
  - 255334 and 4179877 sit under 253549.
  - 374022 and 4065756 sit under 43531639.
  - 4186898 and 255573 sit under 4063381.
  - No other root sits under another.
- **Haematological exclusion roots:**
  - 4147164 Malignant tumor of lymphoid hemopoietic and related tissue has 3,043 direct children.
  - 4189640 Neoplasm of hematopoietic cell type has 322 direct children.
  - Among those direct children, the only name matching secondary, metastatic, carcinoma, sarcoma or melanoma is 140967 Myeloid sarcoma, which is haematological.
  - 40294169 Hematologic malignancy is non-standard and maps to 4147164.
- **Liver:**
  - 4291005 Viral hepatitis sits under 194984 (through 194087 and 194990), so it is removed from the infection sets.
  - 4148231 Hereditary hemochromatosis sits under 4163735 and 4246084 Iron overload, not under 194984, so it is added to s3_43.
  - No "Mild liver disease" or "Moderate/severe liver disease" concept exists.
- **Chronic lung:** 4063381 has upper-airway direct children (24970 Chronic laryngitis, 26711 Chronic pharyngitis, 257012 Chronic sinusitis, 259848 Chronic rhinitis, 432347), so its descendants are not used. The lung roots are added individually: 256449, 317009, 314971, 4179670, 259044.
- **Connective tissue:**
  - 257628 SLE, 254443 Sjögren's and 255348 polymyalgia rheumatica sit under 255334.
  - 40352976 Scleroderma sits under 4179877.
  - 80182 and 80800 sit under 73001 Myositis.
  - 80809 Rheumatoid arthritis sits under Arthritis and Autoimmune disease only.
- **Others:** 314666 Old myocardial infarction sits under 4329847; 198185 and 193782 sit under 46271022; 4265600 Gastric ulcer sits under 4027663.

## 7. Risk factors

- **Hospital admission:** desc(8715 Hospital admission) includes ED-to-inpatient admission types (762839, 4014030, 4063290, 4079617 …), so 8715 is used exact. 3019044 History of Hospitalization and 4150408 Previous multiple hospital admissions are standard.
- **Time qualifiers:**
  - 765460 Within past year, 45876704 Within the past 12 months, 4274816 Recent, 764622 One month;
  - LOINC answers 45883457, 45884501, 1620668, 45883617, 45879055;
  - no concept for "within the past month" was found.
- **ICU:** 4138933 Admission to intensive care unit (Observation, Procedure class).
- **"X in situ" findings:** all are non-standard. Each maps to 1340204 History of event with a "Maps to value" pointing to the procedure that places X:
  - 4208026 and 3564680 → 36715149 Introduction of urinary catheter;
  - 37109714 → 4076762;
  - 764927 → 4250000;
  - 3558950 and 42709970 → 4227418 Insertion of nasogastric tube;
  - 3558896 → 4003037;
  - 42710014 and 44783516 → 4287375;
  - 44813961 and 45763675 → 4188466 VP shunt;
  - 37016178 → 4287375;
  - 3558892 → 4145884;
  - 42539099 → 4145884;
  - 42709971 → 4165384;
  - 3558910 → 4160418;
  - 42709974 → 4298105;
  - 37174659 → 44783274;
  - 3556122 and 4234785 → 42709988;
  - 3556123 and 4231223 → 40482732;
  - 3558697 and 40491445 → 4214115;
  - 40486191 → 4052413;
  - 44809276 and 42872380 → 4322380;
  - 3556124 and 4204620 → 37156340;
  - 4265443 Device in situ → 37204303 Insertion procedure;
  - 36717232 Prosthesis in situ → 37204304 Implantation procedure;
  - 4260268 → 4125310;
  - 3561568 → 4019967 (Maps to only, no value).
- **ICD-10 "presence of" codes:**
  - Z95.2 and Z95.4 → 42538119 Transplanted heart valve present.
  - Z98.2 → 1340204 with value 40492327 Drainage of CSF.
  - Z97.8 → 1340204 with value 37204304.
  - Z96.0 → 1340204 with value 4042840.
  - Z99.2 → 4019967 Dependence on renal dialysis.
  - Z99.89 → 437758.
  - Z45.2 → 4112122.
- **Devices (standard):** 4124377 Venous catheter, 4179206 CVC, 4161814 PICC, 4134858 port, 4008499, 40482049, 42709987, 4219637 Peripheral IV catheter, 4070667 Urinary catheter, 4035421, 4145603, 4063122 Nasogastric tube, 4122288 Ventricular shunt, 4107114 VP shunt, 4102679 Cardiac valve prosthesis, 4205702 Prosthesis, 4223622 Implant, 4169265 Device, 4060422 Catheter, 4236069 Peritoneal dialysis catheter, 42872871 Hemodialysis catheter. Non-standard: 3549386 and 3549403.
- **Ancestry checks (upward walk):**
  - Under 4124377: 4179206, 4134858, 4161814, 4008499, 40482049, 42709987. Not under it: 4219637, which sits under 4121349 only.
  - Under 4070667: 4035421, 4145603.
  - Under 4122288: 4107114.
  - Under 4205702: 4102679.
  - 4145884, 44783274, 4160418, 4165384, 4298105 and 1242869 sit under 37204304 Implantation procedure (hence 37204304 is used exact in s3_68).
  - 4227418, 37156340, 4250000, 4076762, 4214115 and 4052413 sit under 37204303 Insertion procedure.
  - 4052413 does not sit under 4214115.
  - 4287375, 4003037, 4188466, 40481840 and 4004517 sit under 4301351 Surgical procedure.
  - 4155973 and 4138933 sit directly under 4322976 Procedure.
- **Surgery:**
  - 4301351 Surgical procedure.
  - 4058419 and 40302635 H/O surgery → 1340204 with value 4301351.
  - 4041259 Implantation of prosthetic device → 37204304.
  - 40573496 Invasive procedure → 4322976 Procedure.
  - 4155973 Outpatient procedure, 4004517 Ambulatory surgery, 1242869 Prosthetic arthroplasty of joint.
  - 4189532 → 1242869 is a possible equivalent.
- **Dialysis:**
  - Haemodialysis: 4120120 Hemodialysis, 46273700, 40480136 Dependence on hemodialysis, 4181476, 37397639.
  - Peritoneal dialysis: 4324124 Peritoneal dialysis, 4080169 CAPD, 4323627 APD, 40482357, 4177685, 37397621.
  - Generic: 4146536 Renal dialysis, 4032243 Dialysis procedure, 4019967, 4179226.
  - Non-standard: 3525711, 3525712, 3570529, 40313136, 40350725, 40513647.
- **Antibiotics:** 21602795 ATC J (classification concept), descendants reached through CONCEPT_ANCESTOR.

## 8. Site of infection and previous infections

- **Roots verified as standard:** 4175297, 4028389, 255848, 4170143, 4181583, 4028062, 196152, 3655135, 195856, 192956, 81902, 4028265, 4119460, 441589, 201093, 4320030, 435613, 4028070, 435785, 4258835, 72410, 4262590, 141663, 4129391, 4193988, 4044878, 432250, 4328373.
- **Downward walk sizes (descendants including the root):** ENT 270, GYN 140, CNS 632, PUL 348, OST 604, CAT 31, ABD 906, URI 167, SST 2,202, CV 293, BIL 95.
- **Pairwise overlaps that matter:**
  - ABD∩URI (58 + 32, pyelonephritis and cystitis);
  - ABD∩GYN (28 + 16);
  - BIL∩ABD, including the root 3655135;
  - CAT∩CV (42537216 CRBSI, 42537043 CLABSI, 42537495, 42537497, 42537540);
  - CAT∩URI (45763849 CAUTI);
  - CAT∩ABD (peritoneal-dialysis catheter infections);
  - ENT∩PUL (croup, laryngotracheobronchitis).

  The remaining overlaps involving SST are specific disorders, such as infected abrasions or systemic exanthems.
- **The 31 concepts under 4258835:** 15 vascular, 8 peritoneal-dialysis, 6 urinary or nephrostomy, and the root.
- **Outside the expected roots:**
  - Not under 4181583: 24660, 25297, 260123, 372328, 374655, 440751, 4214374, 4234533, 4226263, 4283893, 4183452 (tonsillitis, pharyngitis, sinusitis, otitis, mastoiditis, epiglottitis); 24969 Laryngitis was found separately.
  - Not under 4129391: 199067 PID, 436180, 4021397, 4062133, 4102318, 4302765; 4060296, 4034154, 74434 and 4063697 were found separately.
- **Not under any site root:** 132797 Sepsis, 196236, 763164, 763165. 4235812 Septic thrombophlebitis and 4121631 Mycotic aneurysm sit under 4028265.
- **Unknown site:** 45879852 Site unknown (LOINC answer) and 4328373 Pyrexia of unknown origin. No "infection of unknown site" concept exists.
- **Bacteraemia:** 132736 Bacteremia exists (Clinical Finding) but is not used for Unknown, because a positive blood culture could be coded with it.
