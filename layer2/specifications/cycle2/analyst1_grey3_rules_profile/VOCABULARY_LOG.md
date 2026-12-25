# Vocabulary log

The searches used the vocabulary files of the instance (release v5.0 27-AUG-25) in `vocabulary/`, read with grep and
awk only. Descendant and ancestor checks walked `concept_ancestor_direct.tsv` (direct parent-child pairs) recursively;
the queries themselves use `@cdm.concept_ancestor`. "Not under X" means that no chain of direct 'Is a' pairs leads
from the concept to X.

## Answers, attributes and links
- **Negative, positive and unknown answers:** the SNOMED and LOINC answer concepts were searched for No, Negative,
  Absent, Not detected and Unknown (NEG, 17 concepts), and for Yes, Positive, Detected and Present (POS). Resistant
  is 4148441 (SNOMED) and 45878594 (LOINC).
- **Finding and diagnosis attributes:** 46234710 Symptom, 46234706 Clinical finding, 46234711 Problem and 3027027
  Diagnosis (LOINC); 4160001 Clinical finding present, 37158808 Chief complaint and 4234469 Diagnosis (SNOMED).
- **History pattern:**
  - In this release, SNOMED "History of X", "X in situ" and "Presence of X" concepts are non-standard and map to
    1340204 History of event (OMOP Extension), with 'Maps to value' X.
  - The windowed variants form a chain: 1340216 within 1 month, then 1340220, 1340222, 1340226, 1340218 (1 year),
    1340224, 1340225 and 1340219, up to 1340204.
  - The "longer than" variants sit under 1340206.
  - 4214956, 4215685 and 4058419 are non-standard history concepts. 3002660 is History of Past illness Narrative
    (LOINC).
- **CDM field concepts:**
  - 1147138 and 1147729 are measurement.measurement_id.
  - 1147165 and 1147762 are observation.observation_id.
  - 1147127 and 1147663 are condition_occurrence.condition_occurrence_id.
  - 1147049 and 1147822 are specimen.specimen_id.
  - All are resolved by name in the queries.
- **Site-of-infection attribute:** the search for "site of infection", "source of infection" and "focus of
  infection" found only 4084383 Source of infection, a non-standard SNOMED Attribute. No standard attribute exists.

## Cohort, sepsis and microbiology
- **Visits:** 9203 Emergency Room Visit and 262 Emergency Room and Inpatient Visit.
- **Sepsis:**
  - 196236 Septic shock is not under 132797 Sepsis, but some septic-shock co-occurrence concepts and the
    catheter-sepsis concepts 763164, 763165, 1076394 and 37395591 are under 132797.
  - 4102318 Puerperal sepsis and 4009954 Sepsis during labor are under 132797.
- **Cultures and specimens:** 4107893 Blood culture (Measurement) and 4001225 Blood specimen.
- **Organisms:** 4259632 Organism is the root. E. coli 4011683, K. pneumoniae 4209452, S. aureus 4149419,
  P. aeruginosa 4198675, S. pneumoniae 4321152 and MRSA are all under it. E. coli and K. pneumoniae are under
  4166716 Enterobacterales.
- **MDRO markers:** desc(37017134 Multidrug-resistant bacteria) has 26 descendants, and MRSA is not among them. Also
  used: 45770553 Multidrug resistant organism and 37018321 Extensively drug resistant bacteria, plus the LOINC
  concepts 36307673 MDRO (answer), 1621092 Multi-resistant (answer), 1988251 and 21491103.
- **Infections caused by MDR organisms:** 37016308 Infection caused by multi drug resistant bacteria has only two
  descendants (Acinetobacter). The other MDR infection concepts were therefore found by name: 440940 MRSA infection,
  4228938 VRE infection, 4229404 VRSA infection, 4260333 and 37394468 ESBL infection, 37016724 and 37171368
  CRE/CPE infection, 45768770 and 40492698 carbapenem-resistant infection, and 37017354 Drug resistant
  S. pneumoniae disease. 759832 History of infection caused by MDR bacterium maps to 1340204 with value 37016308.
- **Susceptibility tests:** LOINC names of the form "<drug> [Susceptibility]..." were checked for every drug of
  item 99.

## Scores and age
- **Scores:** 42538860 Charlson Comorbidity Index (no descendants) and 715970 Age-adjusted Charlson (OMOP Extension).
  For SOFA, 36684937 Sequential Organ Failure Assessment (no descendants), 1616852 SOFA Total Score and 1616328
  (LOINC).
- **qSOFA:** 506600 is standard. 506601 and 506602 map to 506600, and 1616732 is the LOINC Quick SOFA score.
- **Age:** 3022304, 3007191, 3023631, 4314456, 4265453 and 40766621. 4010349 is Age more than 65 years.

## Symptoms and signs
- **Fever:**
  - 437663 Fever is a child of 4178904 Body temperature above reference range.
  - 4141062 Fever greater than 100.4 F (Measurement domain) is a child of Fever.
  - 37162916 Hyperthermia is not under Fever.
  - 4328373 Pyrexia of unknown origin is not under 432250.
- **Tenesmus:** 4149860 Tenesmus (SNOMED 267053000) is deprecated with no 'Maps to'. Its possible equivalents are
  4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder. Related non-standard codes are listed in
  s3_24.
- **Pollakiuria:** "Pollakiuria" is a synonym of 4012368 Increased frequency of urination.
- **Renal fossa pain:** 4012551 Renal angle pain, 4152353 Loin pain, 4090433 Flank pain and 4167250 Renal pain.
- **Skin lesion:** 4316083 Skin lesion has about 7,086 descendants, including burns and infected injuries.
  201093 Infection of skin is not among them.
- **Mucosa:** 4077967 Lesion of mucosa and 4318379 Disorder of mucous membrane.
- **Mental status:**
  - Dementia (4182210) is not under 436222 Altered mental status.
  - 381273 Confusional state contains delirium concepts and "Multi-infarct dementia with delirium".
- **Hypoxaemia:** 437390 Hypoxemia, 4306572 Hypoxia and 40493512 Oxygen saturation below reference range
  (Measurement).
- **Hypothermia:** 435371 Hypothermia and 3661548 Body temperature below reference range.

## Comorbidities
- **Lung disease:**
  - 255573 COPD is under 4063381 Chronic disease of respiratory system but not under 4186898 Chronic lung disease,
    which is itself under 4063381.
  - 317009 Asthma is not under 4063381.
- **Liver disease:**
  - 201901 Liver abscess is under 194984 Disease of liver.
  - 4291005 Viral hepatitis and 4012113 Chronic viral hepatitis are under 194984 and also under 432250 and 4028062.
  - 4148231 Hereditary hemochromatosis is not under 194984.
- **Neoplasms:**
  - 437233 Myeloma, 432851 Metastatic malignant neoplasm, 432571 Malignant lymphoma and 317510 Leukemia are under
    443392 and 438112.
  - Hodgkin 4038835 and non-Hodgkin 4038838 are under 432571.
- **HIV and AIDS:** 4267414 AIDS is under 432250, 433740 and 439727.
- **Collagen disease:**
  - 255334 Collagen disease has 49 descendants, including SLE 257628 and 4134867 Mixed collagen vascular disease.
  - 80809 Rheumatoid arthritis is not under it.
- **Other hierarchy checks:**
  - 314666 Old MI is under 4329847.
  - 198185 and 36716947 are under 46271022 Chronic kidney disease.
  - 381316 CVA is under 381591.
  - Peptic ulcer 4027663, PVD 321052, CVD 381591, MI 4329847, Immunosuppression 4242843, hemiplegia and hemiparesis
    have no ancestor among the other comorbidity sets.

## Risk factors
- **Hospital admission:**
  - 8715 Hospital admission (Observation domain, 206 descendants) includes 762839 Hospital admission, transfer from
    emergency department and the emergency-admission concepts. 4176269 Emergency room admission is under 8715.
  - 4205408 Inpatient stay has 15 descendants.
  - 765465 Hospital inpatient stay within past 30 days is non-standard and maps to 1340216 with value 4205408.
  - 3019044 is History of Hospitalization (LOINC).
- **ICU:** 4138933 Admission to intensive care unit has 8 descendants, including 4134750.
- **Surgery:**
  - 4058419 History of surgery maps to 1340204 with value 4301351 Surgical procedure.
  - 4041259 Implantation of prosthetic device (deprecated) maps to 37204304 Implantation procedure.
  - 4229604 Prosthetic procedure is deprecated with no mapping.
  - 40598218 Replacement of joint maps to 1242869 Prosthetic arthroplasty of joint.
- **Ambulatory procedures:** 4155973 Outpatient procedure and 4004517 Ambulatory surgery (descendant 46273093 Minor
  ambulatory surgery). 40573496 Invasive procedure (upgraded) maps to the generic 4322976 Procedure.
- **Dialysis:**
  - Haemodialysis: 40480136 Dependence on hemodialysis and 4120120 Hemodialysis.
  - Generic: 4019967 Dependence on renal dialysis, the target of Z99.2.
  - Peritoneal: 40482357 Dependence on peritoneal dialysis and 4324124 Peritoneal dialysis.
  - 4146536 Renal dialysis is the generic procedure.
- **Venous catheter:**
  - Devices: 4124377 Venous catheter has 9 descendants, including 4179206 Central venous catheter and PICC.
    4121349 is Vascular catheter.
  - Procedures: 4214115 Catheterization of vein contains 42709988 and 40482732. 4052413 is under 4311035
    Intravenous cannulation.
  - In-situ concepts: 40486191 maps to 1340204 plus 4052413, 3558697 to 4214115, 4231223 and 3556123 to 40482732,
    and 4234785 and 3556122 to 42709988.
- **Urinary catheter:**
  - Devices: 4070667 Urinary catheter has 65 descendants, including 4035421 and 4145656.
  - Procedures: 36715149 Introduction of urinary catheter contains 4076762, 4250000 and 4023112.
  - In-situ concepts: 4208026 and 3564680 map to 36715149, 4234631 to 4023112, 37109714 to 4076762 and 764927 to
    4250000.
- **Nasogastric tube:** 4063122 is the device and 4227418 the insertion. 42709970 Nasogastric tube in situ maps to
  1340204 plus 4227418.
- **Ventriculoperitoneal shunt:**
  - 4107114 is the device and 4188466 the procedure.
  - 3549386 (non-standard device) maps to 4107114.
  - 3558896 Hydrocephalic shunt catheter in situ maps to 1340204 plus 4003037 Creation of CSF shunt.
  - Z98.2 maps to 1340204 plus 40492327 Drainage of CSF.
- **Prosthetic valve:**
  - Standard concepts: 4102679 Cardiac valve prosthesis, 42538119 Transplanted heart valve present (Z95.2), 4145884,
    44783274 and 4165384.
  - Mappings: 4060089 maps to 1340204 plus 4145884, 37174659 to 1340204 plus 44783274, and 3558892 to 1340204 plus
    4145884.
- **Other devices:**
  - 4265443 Device in situ maps to 1340204 plus 37204303 Insertion procedure.
  - 4141771 Indwelling catheter inserted maps to 1340204 plus 4164278 Catheterization.
  - Z97.8 maps to 1340204 plus 37204304 Implantation procedure.
  - Generic devices are 4169265 Device, 4060422 Catheter and 4223622 Implant.
  - Most specific insertion procedures are under 37204303 and 4164278, so these two are used on their own.
- **Antibiotics:** 21602795 is ATC 1st level J, ANTIINFECTIVES FOR SYSTEMIC USE (classification).
- **Carriers:**
  - 4280828 Carrier of infectious organism has 39 descendants, including MRSA, VRE, ESBL, CPE and MDR Acinetobacter,
    Pseudomonas, Stenotrophomonas and S. pneumoniae carriers. It also includes hepatitis B and C, HIV and HTLV-1
    carriers, which are removed.
  - 4280828 is not under 432250.
  - The LOINC carrier answers are 37079177, 37079267, 37079307, 37079385 and 37079466.
  - 36684426 is Colonization of lower respiratory tract.

## Site of infection
- **Biliary:**
  - 3655135 Infection of biliary tract is under 4028062 Infectious disease of abdomen.
  - 195856 Cholangitis, 4267297 Acute cholangitis and 192956 Cholecystitis are not under 3655135 or 432250.
- **Concepts under 4028062 Infectious disease of abdomen:** 198199 Pyelonephritis, 4280571, 4159655 (infection of
  urinary bladder catheter), 4200518 Infection of uterus, 4291005 and 4012113 (viral hepatitis).
- **Concepts under 4028265 Infectious disease of cardiovascular system:** 42537216 Catheter related bloodstream
  infection and 42537043 CLABSI. Rubella, measles and varicella systemic forms are also there.
  4119460 Infective endocarditis is under it, and 441589 Endocarditis is not.
- **Bloodstream:** 132736 Bacteremia and 4331670 Infection of bloodstream are not under any site ancestor.
- **Catheter infections:**
  - 4181811 Infection of vascular catheter is under 4258835 Infection associated with catheter and 43021283
    Infection associated with vascular device.
  - 1077006 and 764921 (hemodialysis catheter) are under both.
  - 45763849 Catheter-associated UTI is under 81902 and 4258835.
  - ICD-10 T80.21 maps to 42537043.
- **Pneumonia:** 255848 Pneumonia is under 4028389 Infectious disease of lung, which is under 4175297 LRTI.
  4181583 Upper respiratory infection is not under 4175297.
- **Syndromes not under 432250:** 256451 Bronchitis, 260139 Acute bronchitis, 4283893 Sinusitis, 4226263
  Pharyngitis, 4234533 Tonsillitis, 24969 Laryngitis, 4214374 Epiglottitis, 374655 Mastoiditis, 440751 Peritonsillar
  abscess, 435785 Meningitis, 378143 Encephalitis, 196152 Peritonitis, 201901 Abscess of liver, 440448 Appendicitis,
  4302765 Endometritis and 4239651 Tubo-ovarian abscess. 436091 Bacterial meningitis is under 432250, 4028070 and
  435785.
- **Skin:** 201093 is under 4320030 Soft tissue infection. 435613 and 4299470 Cellulitis are not.
- **Osteoarticular:** 141663 Osteomyelitis, 4180167, 4262590, 4120327 Infective discitis and 4308690 Prosthetic joint
  infection are under 4193176 Musculoskeletal infective disorder.
- **Gynaecological:** 4129391, 199067, 45768620 and 4060296 are under 4193182 Female genital infection.
  4146482 UTI in pregnancy is under 81902.
- **Unknown:**
  - 44790687 Infection - uncertain origin and 4327875 Infection of uncertain etiology are standard.
  - ICD-10 A49 and A49.9 map to 432545 Bacterial infectious disease, and B99 maps to 432250.
