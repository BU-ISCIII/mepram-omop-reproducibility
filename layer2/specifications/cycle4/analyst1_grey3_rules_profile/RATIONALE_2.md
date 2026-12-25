# RATIONALE, part 2: comorbidities, severity and risk factors (s3_34 to s3_77)

Terms such as desc(X), exact, NEG, the current and history attributes, and Rules E and H are defined in RATIONALE_1, section 0.

## 11. Comorbidity rows s3_34 to s3_50 (items 10 to 27, 29)

These rows share one template:
- **Table/fields:**
  - CONDITION_OCCURRENCE (concept or source);
  - OBSERVATION with the concept or source in the set, non-negated (this catches "Yes/No" encodings such as a diabetes observation with value No);
  - OBSERVATION as attribute–value, with a current or history attribute (history concepts map to 1340204 History of event plus the disorder as value, E4) and a non-negated qualifier.
- **Window:** none. The items are the patient's baseline comorbidities, so the condition may be dated at diagnosis, at ED admission or not at all.
- **Alternatives:**
  - A date restriction was rejected (E4, E11).
  - Charlson-weighted subcategories were not needed, because the rows are the CRF Yes/No items.
  - Text matching was rejected (E1).
- **Rests on:** E1, E3, E4, E5, E11.
- **Shared risk:** a comorbidity that enters the CDM only through another item (for example an infection that is also a liver disease) can cross over into the row. The concept sets were checked against each other and against the site and infection sets with a parent-by-parent walk of the hierarchy (VOCABULARY_LOG).

One entry per row:

- **s3_34 Diabetes (item 27 = 1 or 2):** desc(201820 Diabetes mellitus). Diabetes with complications (target-organ damage) sits under it. Confidence: high.
- **s3_35 Immunosuppression (item 29):** desc(4242843 Immunosuppression, 4153516 Patient immunocompromised, 433740 Immunodeficiency disorder) EXCEPT desc(439727 HIV infection, 4267414 AIDS).
  - AIDS sits under 433740 and is a separate item (24), so it is removed.
  - The causes in item 30 (transplant, neutropenia, steroids, chemotherapy) are not used (E7, E11).
  - Risk: if the ETL coded item 29 only through its cause, the row is under-counted.
  - Confidence: medium.
- **s3_36 Neoplasia (item 20 = 2 or 3):** desc(438112 Neoplastic disease) EXCEPT desc(4147164 Malignant tumor of lymphoid, hemopoietic and related tissue; 4189640 Neoplasm of hematopoietic cell type).
  - The exception removes lymphoma, leukaemia and myeloma, which are separate items.
  - Benign and in-situ neoplasms are kept on purpose, because item 21 allows D00–D49.
  - Metastatic neoplasm (432851) and the generic primary or malignant neoplasm concepts sit under 438112.
  - Risk: a patient coded with item 20 = 2 and a haematological ICD-10 code in item 21 is missed.
  - Confidence: medium.
- **s3_37 Chronic kidney disease (item 19):** desc(46271022). Chronic renal failure and ESRD sit under it. Confidence: high.
- **s3_38 Congestive heart failure (item 11):** desc(316139 Heart failure). Confidence: high.
- **s3_39 Chronic lung disease (item 15):** desc(4186898 Chronic lung disease, 255573 COPD, 255841 Chronic bronchitis, 256449 Bronchiectasis, 317009 Asthma, 314971 Chronic respiratory failure, 4179670 Chronic respiratory insufficiency, 259044 Pneumoconiosis), plus 4063381 exact.
  - The descendants of 4063381 (Chronic disease of respiratory system) were rejected, because they include chronic sinusitis, pharyngitis, laryngitis and tonsil disease, which overlap ENT infections.
  - Risk: asthma may not be counted as "chronic lung disease" by the CRF authors.
  - Confidence: medium.
- **s3_40 Cerebrovascular disease (item 13):** desc(381591). Confidence: high.
- **s3_41 Peripheral vascular disease (item 12):** desc(321052). 3654996 Peripheral arterial disease sits under it. Confidence: high.
- **s3_42 Dementia (item 14):** desc(4182210). Confidence: high.
- **s3_43 Liver disease (item 25 = 1 or 2):** desc(194984 Disease of liver), plus desc(4148231 Hereditary hemochromatosis).
  - Item 26 lists E83.110, which does not sit under 194984.
  - Viral hepatitis (B15–B19) sits under 194984 through 194990, and is therefore removed from the infection set of s3_61 and s3_66.
  - Risk: a liver abscess recorded as an infection is counted here.
  - Confidence: medium-high.
- **s3_44 Myocardial infarction (item 10):** desc(4329847). 314666 Old myocardial infarction sits under it. Confidence: high.
- **s3_45 Lymphoma (item 22):** desc(432571 Malignant lymphoma). Confidence: high.
- **s3_46 Leukaemia (item 23):** desc(317510 Leukemia). Confidence: high.
- **s3_47 Collagenopathy (item 17):** desc(255334 Collagen disease, 4179877 Autoimmune connective tissue disorder, 80182 Dermatomyositis, 80800 Polymyositis, 4134537 Connective tissue disease overlap syndrome), plus 253549 Disorder of connective tissue exact.
  - SLE, Sjögren's and polymyalgia rheumatica sit under 255334; scleroderma sits under 4179877.
  - Rheumatoid arthritis was left out (E7). No other CRF item produces it, so the omission only matters if the ETL coded item 17 as RA.
  - Confidence: medium.
- **s3_48 Peptic ulcer (item 16):** desc(4027663). Gastric and duodenal ulcer sit under it. Confidence: high.
- **s3_49 AIDS (item 24):** desc(4267414 AIDS, 439727 HIV infection). Confidence: medium-high.
- **s3_50 Hemiplegia (item 18):** desc(43531639 Paralytic syndrome on one side of the body, 374022 Hemiplegia). 4065756 Hemiparesis sits under 43531639. Confidence: high.

## 12. Severity rows s3_54 to s3_57 (item 58 qSOFA)

- **Table/fields:** MEASUREMENT (value_as_number); OBSERVATION (value_as_number, or value_as_string when it is a plain number).
- **Concept set:** standard 506600 qSOFA and 1616732 Quick SOFA score; source concepts 506601 and 506602.
- **Descendants:** no.
- **Values:** whole numbers from 0 to 3. One value per patient: the record closest to index_date, then standard before source, then latest date, then highest value. Each row keeps patients whose value is k (0, 1, 2, 3).
- **Window:** closest to index.
- **Alternatives:** recomputing qSOFA from respiratory rate, systolic blood pressure and mental status was rejected (E11).
- **Rests on:** item 58; E11.
- **Risk:** if qSOFA = 0 is not stored, s3_54 is under-counted, because a patient with no value is not imputed (E6).
- **Confidence:** medium-high.

## 13. Risk-factor rows s3_59 to s3_77 (items 60 to 89)

Most device and procedure rows (s3_63, s3_64, s3_65, s3_67, s3_68, s3_70, s3_71, s3_73 to s3_77) share one five-branch template:
- **Table/fields:** CONDITION_OCCURRENCE; OBSERVATION (concept or source, non-negated); OBSERVATION attribute–value (current or history attribute); PROCEDURE_OCCURRENCE (concept or source); DEVICE_EXPOSURE (concept or source).
- **Window:** none. The items are Yes/No flags with no date in the CRF, so the ETL can only date them arbitrarily (E11, E6).
- **Shared alternative:** a date window was rejected because no date exists in the source.
- **Rests on:** E2, E3, E4, E11.
- **Shared risk:** an ETL concept outside the set; overlap between device rows, reduced by the checks recorded in VOCABULARY_LOG.

- **s3_59 Hospital admission in the last 12 months (item 60):**
  - Concept set: exact 8715 Hospital admission, 3019044 History of hospitalization, 4150408 Previous multiple hospital admissions. They are found in OBSERVATION (non-negated), as an attribute value, or in PROCEDURE_OCCURRENCE.
  - The descendants of 8715 were rejected, because they include ED-to-inpatient admissions of the index episode.
  - Each record is marked 12-month or last-month, in this order of precedence:
    - an explicit 12-month qualifier or value: 765460 Within past year, 45876704 Within the past 12 months, 45883457, 45884501, 1620668, 45883617, 45879055;
    - an explicit last-month qualifier or value: 4274816 Recent, 764622 One month;
    - otherwise the date: 32–366 days before index gives 12-month, 1–31 days before gives last-month;
    - otherwise the record stays unmarked.
  - The patient counts with any 12-month or unmarked record, or with two or more records (items 60 and 61 both Yes).
  - Risk: items 60 and 61 written with identical concepts and no marker are separated only by the number of records.
  - Confidence: medium-low.
- **s3_62 Hospital admission in the last month (item 61):** same records and marks as s3_59. The patient counts with any last-month record, or with two or more records that are not all 12-month. Same risk. Confidence: low.
- **s3_60 Antibiotics in the last 3 months (items 88–89):**
  - Table: DRUG_EXPOSURE, with drug_concept_id or drug_source_concept_id in desc(21602795 ATC J, anti-infectives for systemic use), which reaches RxNorm drugs through the ATC classification.
  - Rule H separates the previous antibiotic (item 89) from the empirical antibiotic of the ED (item 92).
  - Start date no later than index + 365, as rows.csv requires; the 3-month window is not re-checked.
  - Also counted: a history attribute whose value is an antibiotic.
  - Risk: a previous antibiotic dated on the ED day and linked to the ED visit is taken as empirical.
  - Confidence: medium.
- **s3_61 Infection in the last 12 months (items 74–75):**
  - Infection set: desc of the item-75 category roots, which are mostly the site roots:
    - 4170143 Respiratory tract infection, 4181583, 4175297, 4028389, 255848 (respiratory and lung);
    - 4028062, 196152 (abdominal);
    - 3655135, 195856, 192956 (biliary);
    - 81902 (urinary);
    - 4028265, 4119460, 441589 (cardiovascular);
    - 201093, 4320030, 435613 (skin and soft tissue);
    - 4028070, 435785 (CNS);
    - 4258835 (catheter);
    - 72410, 4262590, 141663 (bone and joint);
    - 4129391, 4193988 (genital);
    - 4044878 (ear);
    - 4328373 Pyrexia of unknown origin.
  - Plus 432250 Infectious disease exact, for category 13. Minus desc(132797 Sepsis, 439727 HIV, 4267414 AIDS, 4291005 Viral hepatitis).
  - Records: a condition or observation that passes Rule H, or one under a current attribute that passes Rule H, or one under an unambiguous history attribute (no Rule H needed, E4).
  - No date restriction, as rows.csv says.
  - Risk: a previous infection dated on the ED day and linked to the ED visit is indistinguishable from the site of infection.
  - Confidence: medium.
- **s3_63 Venous catheter (item 68):**
  - Concept set: desc(4124377 Venous catheter device, which includes CVC, PICC, tunnelled and implantable port; 4214115 Catheterization of vein; 4052413 Central venous cannula insertion). Plus 11 non-standard sources: 3549403, 44809295, 3556122, 3556123, 4231223, 4234785, 3558697, 40491445, 40486191, 44809276, 42872380 (the CVC, PICC and IV-catheter "in situ" concepts, which map to 1340204 with an insertion procedure as value).
  - Peripheral IV catheter (4219637) is not included; it sits outside 4124377.
  - Risk: a haemodialysis catheter recorded as "venous catheterization for renal dialysis" is counted here.
  - Confidence: medium.
- **s3_64 Other indwelling devices (item 73):**
  - Concept set (all exact): 37204303 Insertion procedure (the value of 4265443 Device in situ), 437758 Dependence on enabling machine or device, the generic devices 4169265 Device, 4060422 Catheter and 4223622 Implant, and the sources 4265443, Z97.8 (35225431, 45581095) and Z99.89 (45595570).
  - Exact only, because the descendants would absorb every specific device row.
  - Risk: the generic concept chosen by the ETL is not known.
  - Confidence: low.
- **s3_65 Ambulatory invasive procedures in the last month (item 65):** desc(4155973 Outpatient procedure, 4004517 Ambulatory surgery), plus source 40573496 Invasive procedure (which maps to the generic 4322976 Procedure; that target is not used). Confidence: low.
- **s3_66 MDRO infection in the last 12 months (item 79, date item 74 before index):**
  - A previous-infection record is one from the s3_61 infection set dated strictly before index.
  - MDRO evidence: concepts 45770553, 37017134, 36307673, 1621092, 1988251, 44806682 (non-negated), or as value or qualifier; an organism in desc(37017134, 45770553); or conditions in desc(44806682, 761972, 40486500).
  - A patient counts if any of the following holds:
    - (a) MDRO evidence is a previous-infection record itself, or is linked to one within one or two hops (E8);
    - (b) an MDRO-specific infection is dated before index;
    - (c) MDRO evidence dated before index is neither a colonisation record nor within two hops of one, and the patient has a previous infection dated before index.
  - Branch (c) covers ETLs that write no links.
  - Risk: in a database with no links, the MDRO flag of a colonisation (item 86) that has no carrier concept is attributed to the infection.
  - Confidence: low-medium.
- **s3_67 Urinary catheter (item 69):** desc(4070667 Urinary catheter device, 36715149 Introduction of urinary catheter, which includes 4250000 Urethral catheterization and 4076762), plus the "in situ" sources 4208026, 3564680, 37109714, 764927, 4234631, 3555913, 40380582, 40323110. Risk: an in-and-out catheterisation for a urine sample is counted, if the ETL recorded it. Confidence: medium.
- **s3_68 Prosthetic surgery in the last 12 months (item 64):**
  - Concept set: 37204304 Implantation procedure exact; desc(1242869 Prosthetic arthroplasty of joint); desc(4205702 Prosthesis device) EXCEPT desc(4102679 Cardiac valve prosthesis); sources 4041259 Implantation of prosthetic device and 4189532.
  - 37204304 is taken exact because heart-valve replacement (4145884) sits under it and would bring item 72 into this row.
  - Z97.8 also maps to 1340204 with 37204304 as value, so that pattern is not counted when the source is Z97.8.
  - Confidence: low-medium.
- **s3_69 Colonisation in the last 12 months (items 81–85):**
  - Carrier set: desc(4280828 Carrier of infectious organism), plus 36684426, 36684433, 37174492, 37174493.
  - The patient counts with a non-negated carrier record, or with an organism row (desc 4259632 Organism, as concept or value) linked within one or two hops to any carrier record. The row counts item 85 being filled in, even when item 82 is negated.
  - No date restriction, as rows.csv says.
  - Risk: colonisation written only as a culture with an organism, with no carrier concept and no link, is not separable from previous infections, and is missed.
  - Confidence: medium-low.
- **s3_70 Non-prosthetic surgery in the last 12 months (item 63):**
  - Concept set: 4301351 Surgical procedure exact, plus the "history of surgery" sources 4058419 and 40302635 (both map to 1340204 with 4301351 as value).
  - The descendants were rejected, because nearly every procedure, including device insertions and prosthetic surgery, sits under 4301351.
  - Confidence: medium-low.
- **s3_71 ICU admission in the last 12 months (item 62):** desc(4138933 Admission to intensive care unit). Risk: an ICU admission coded as a visit or visit_detail is not used, because no date exists. Confidence: medium.
- **s3_72 MDRO colonisation in the last 12 months (items 81 and 85; item 86 not used, per rows.csv):** the s3_69 evidence, restricted to a carrier-record or linked-organism date from index − 365 to index, both limits included. Confidence: medium-low.
- **s3_73 Prosthetic cardiac valve (item 72):** desc(4102679 Cardiac valve prosthesis, 42538119 Transplanted heart valve present, 4145884 Prosthetic replacement of heart valve, 4165384 Implantation of heart valve prosthesis), plus the valve "in situ" sources (42539099, 42709971, 42709974, 3558892, 3558910, 37174659) and Z95.2 and Z95.4 (35225415, 35225417, 45542495, 45556882). Confidence: medium.
- **s3_74 Permanent haemodialysis (item 66):**
  - Concept set: desc(4120120 Hemodialysis, 40480136 Dependence on hemodialysis, 4181476, 37397639 Hemodialysis care, 46273700 Maintenance hemodialysis), plus exact 4019967 Dependence on renal dialysis (Z99.2), 4179226, 4146536 Renal dialysis, 4032243 Dialysis procedure, and the sources 3561568, 40350725, 40513647, 35225436, 45581097.
  - The generic dialysis concepts are assigned here and not to peritoneal dialysis, because Z99.2 is the usual code for chronic haemodialysis.
  - Risk: peritoneal-dialysis patients coded with Z99.2 only are counted here.
  - Confidence: medium.
- **s3_75 Peritoneal dialysis (item 67):** desc(4324124 Peritoneal dialysis, 40482357, 4177685, 37397621, 4236069 Peritoneal dialysis catheter, 37156340 Insertion of peritoneal dialysis catheter), plus the "in situ" and APD/CAPD sources (3556124, 4204620, 3567425, 4261183, 3525711, 3525712, 3570529, 40313136). 1077608 Indwelling peritoneal catheter in situ is excluded, because it is often an ascites drain. Confidence: medium.
- **s3_76 Nasogastric tube (item 70):** desc(4063122 Nasogastric tube device, 4227418 Insertion of nasogastric tube), plus sources 3558950 and 42709970. Confidence: medium-high.
- **s3_77 Ventriculoperitoneal shunt (item 71):** desc(4122288 Ventricular shunt device, 4188466 VP shunt procedure, 4287375 Shunt of cerebral ventricle to extracranial site), plus 40492327 Drainage of CSF exact (the target of Z98.2) and the sources 3549386, 35225434, 45605183, 3586481, 44813961, 45763675, 44783516, 3558896, 42710014, 37016178. Lumbar puncture is not included. Confidence: medium.
