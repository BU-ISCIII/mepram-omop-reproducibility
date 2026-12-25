# RATIONALE_2.md: signs, comorbidities, qSOFA, risk factors (s3_26 to s3_77)

Notation is as in RATIONALE_1.md. "Not negated" follows G4. NEG is the negation list.

## Shared template T-SIGN (items 36, 38, 40, 42, 44, 59)
- **P1.** A CONDITION_OCCURRENCE row whose concept is in CS.
- **P2.** An OBSERVATION row whose observation_concept_id is in CS and that is not negated.
- **P3.** An OBSERVATION row whose value is in CS, with a sign-type attribute (4217210 Sign, 4160001 Clinical finding present or 46234706 Clinical finding) and no negating qualifier.
- **P4.** A MEASUREMENT row that is either:
  - a measurement_concept_id in CS that is not negated; or
  - a value_as_concept_id in CS (for example, a heart rate whose value is Tachycardia).
- **P5.** A vital-sign MEASUREMENT flagged in the sign's direction:
  - high: 4328749 or 45876384 High, or 4084765 Above reference range;
  - low: 4267416 or 45881666 Low, or 4083207 Below reference range.
- **Window:** none. There is one ED evaluation per patient.
- **Basis:** E1, E3, E5, E11, and the CDM measurement value conventions.
- **Shared risk.** P5 relies on High/Low flags that the ETL may derive from reference ranges. Such flags can disagree with the clinician's Yes/No answer. Numbers are thresholded only for temperature, because the dictionary gives explicit thresholds (36/38 °C) only for item 36.

## Shared template T-HIST (comorbidities, items 10-27)
- **P1.** A CONDITION_OCCURRENCE row in CS. Any status counts; a resolved peptic ulcer still counts for Charlson.
- **P2.** An OBSERVATION attribute in CS that is not negated.
- **P3.** An OBSERVATION value in CS under a history or assertion attribute (HIST, E4), with no negating qualifier. The HIST attributes are:
  - the whole 1340204-1340226 "History of event" family: generic, "within …" and "longer than … ago";
  - 4214956 History of clinical finding in subject, 4215685 History of procedure and 4207283 History of drug therapy. These are non-standard concepts that map to 1340204, kept in case the ETL stored them.
  - 3021806 and 3027619 History of Medication use, 40770405 History of Procedure, 3002660 History of Past illness Narrative;
  - 3035885 Problem list - Reported, 4160039 Co-morbid conditions, 4160001, 46234706.
- **Window:** none.
- **Basis:** E1, E3, E4, E5.
- **Cross-check.** I traced each comorbidity root and its descendants against all the symptom, sign and site concepts and the infection roots. The only overlap is the intended 4291005 Viral hepatitis under Disease of liver (see VOCABULARY_LOG.md).
- **Shared risk.** The ETL may store answers under unmapped concepts.

## Shared template T-RF (Yes/No risk factors, items 62-73)
- **Branches.**
  - DEVICE_EXPOSURE, PROCEDURE_OCCURRENCE or CONDITION_OCCURRENCE with a concept in CS.
  - An OBSERVATION attribute in CS that is not negated.
  - An OBSERVATION value in CS (plus any extra exact values listed per row) under a HIST attribute.
- **Window:** none. The eCRF has no items about the current admission, and dateless Yes/No answers carry recording dates, not event dates. This replaces the "on or before index_date" sentence of G5, as the revised ASSUMPTIONS.md states.
- **Basis:** E1, E3, E4, E5, E7.

## s3_26 Tachycardia (T-SIGN)
- **Concept set.** desc(444070 Tachycardia).
- **P5.** 3027018 Heart rate or 4301868 Pulse rate flagged high.
- **Rejected.** A numeric heart-rate threshold, which the dictionary does not give.
- **Confidence:** medium.

## s3_27 Hypoxaemia (T-SIGN)
- **Concept set.** desc(437390 Hypoxemia).
- **P5.** These oxygen-saturation measurements flagged low: 3016502 SaO2 arterial, 40762499 by pulse oximetry, 3013502 Oxygen saturation in Blood, 4196147 Peripheral oxygen saturation, 40483579 Arterial oxygen saturation and 4011919 Hemoglobin saturation with oxygen.
- **Confidence:** medium.

## s3_28 Hypotension (T-SIGN)
- **Concept set.** desc(317002 Low blood pressure).
- **P5.** These blood-pressure measurements flagged low: 3004249 and 4152194 Systolic BP, 3027598 and 4239021 Mean BP, 4326744 Blood pressure, 3012888 Diastolic BP, and the panels 3031203, 36203185 and 40758413.
- **Confidence:** medium.

## s3_29 Fever, the sign (item 36 = 2) (T-SIGN)
- **Concept set.** Three parts:
  - desc(37162916 Hyperthermia);
  - desc(4141062 Fever greater than 100.4 Fahrenheit), which equals 38 °C;
  - 4178904 Body temperature above reference range, exact, because its descendants include the symptom 437663 Fever.
- **Temperature measurements.** 3020891 and 4302666 Body temperature, 3006322 Oral, 3025085 Axillary, 3022060 and 4143731 Rectal, 4174894 Core and 4215364 Tympanic. They count when the value is above 38 and at most 45 (the upper limit drops Fahrenheit values) or when flagged high.
- **Separation from the symptom.** Separated from s3_09 as G6 describes.
- **Risk.**
  - Measured temperature above 38 while item 36 = 0: overcounts.
  - Item 36 = 2 mapped to 437663 Fever: undercounts here and overcounts s3_09.
- **Confidence:** medium.

## s3_30 Tachypnoea (T-SIGN)
- **Concept set.** desc(317376 Tachypnea).
- **P5.** 3024171 or 4313591 Respiratory rate flagged high.
- **Confidence:** medium.

## s3_31 Altered mental status (T-SIGN)
- **Concept set.** desc(436222 Altered mental status). It is in the Observation domain, so P2 matters most.
- **Rejected.** The Glasgow score (item 50 is a SOFA component band; item 59 is a separate answer).
- **Confidence:** medium-high.

## s3_32 Hypothermia (item 36 = 1) (T-SIGN)
- **Concept set.** desc(435371 Hypothermia), plus 3661548 Body temperature below reference range exact.
- **Temperature measurements.** The same concepts as s3_29, counting values of at least 25 and below 36, or a low flag. The lower limit drops implausible values.
- **Confidence:** medium.

## s3_34 Diabetes (T-HIST)
- **Concept set.** desc(201820 Diabetes mellitus). It covers both item 27 values, without and with organ damage; complications are descendants.
- **Confidence:** high.

## s3_35 Immunosuppression (T-HIST)
- **Concept set.** desc of 4242843 Immunosuppression, 4153516 Patient immunocompromised and 433740 Immunodeficiency disorder, EXCEPT desc of 439727 HIV infection and 4267414 AIDS.
- **Why the exclusion.** AIDS is item 24. In the vocabulary it sits under Immunodeficiency disorder.
- **Rejected.** Inferring immunosuppression from drug exposures or from item 30 causes (E7: item 29 is the answer).
- **Confidence:** medium.

## s3_36 Neoplasia, solid (T-HIST)
- **Concept set.** desc(438112 Neoplastic disease), EXCEPT the haematological neoplasms, each with descendants: 4189640 Neoplasm of hematopoietic cell type, 4185782 Hematopoietic neoplasm, 432571 Malignant lymphoma, 37151896 Hodgkin lymphoma, 317510 Leukemia, 437233 Multiple myeloma, 4175485 Myeloproliferative disorder, and 4079147 and 4186240 Lymphoproliferative disorder.
- **Why the whole hierarchy.** Item 21 allows ICD-10 C00-D49, which includes in situ, benign and uncertain neoplasms.
- **Risk.** Benign neoplasms recorded for patients whose item 20 = 0.
- **Confidence:** medium.

## s3_37 Chronic kidney disease (T-HIST)
- **Concept set.** desc(46271022 Chronic kidney disease), which includes ESRD.
- **Rejected.** Dialysis dependence, which is items 66/67.
- **Confidence:** medium-high.

## s3_38 Congestive heart failure (T-HIST)
- **Concept set.** desc(316139 Heart failure), which includes 319835 Congestive heart failure. Charlson counts any heart failure.
- **Confidence:** high.

## s3_39 Chronic lung disease (T-HIST)
- **Concept set.** desc of 4186898 Chronic lung disease and 255573 COPD. COPD is not under 4186898, so it is added separately.
- **Confidence:** medium-high.

## s3_40 Cerebrovascular disease (T-HIST)
- **Concept set.** desc(381591 Cerebrovascular disease).
- **Confidence:** high.

## s3_41 Peripheral vascular disease (T-HIST)
- **Concept set.** desc(321052 Peripheral vascular disease).
- **Confidence:** high.

## s3_42 Dementia (T-HIST)
- **Concept set.** desc(4182210 Dementia).
- **Confidence:** high.

## s3_43 Liver disease (T-HIST)
- **Concept set.** desc of 194984 Disease of liver (which includes 4291005 Viral hepatitis, for ICD-10 B15-B19), 4148231 Hereditary hemochromatosis (the target of E83.110) and 4064161 Cirrhosis of liver.
- **Coverage.** Both item 25 values, mild and moderate/severe, are covered.
- **Confidence:** medium-high.

## s3_44 Myocardial infarction (T-HIST)
- **Concept set.** desc(4329847 Myocardial infarction), which includes Old myocardial infarction.
- **Confidence:** high.

## s3_45 Lymphoma (T-HIST)
- **Concept set.** desc of 432571 Malignant lymphoma and 37151896 Hodgkin lymphoma.
- **Confidence:** high.

## s3_46 Leukaemia (T-HIST)
- **Concept set.** desc(317510 Leukemia).
- **Confidence:** high.

## s3_47 Collagenopathy (T-HIST)
- **Concept set.**
  - desc(255334 Collagen disease), which includes SLE, Sjogren, polymyalgia and MCTD;
  - desc of 134442 Systemic sclerosis, 80182 Dermatomyositis, 80800 Polymyositis and 80809 Rheumatoid arthritis;
  - 253549 Disorder of connective tissue, exact. Its descendants include unrelated tissue disorders.
- **Confidence:** medium.

## s3_48 Peptic ulcer (T-HIST)
- **Concept set.** desc(4027663 Peptic ulcer).
- **Confidence:** high.

## s3_49 AIDS (T-HIST)
- **Concept set.** desc of 439727 HIV infection and 4267414 AIDS.
- **Why HIV is included.** ICD-10 B20-B24 HIV disease is the usual coding for Charlson AIDS.
- **Risk.** HIV without AIDS would be counted.
- **Confidence:** medium.

## s3_50 Hemiplegia (T-HIST)
- **Concept set.** desc(374022 Hemiplegia).
- **Confidence:** high.

## s3_54 to s3_57 qSOFA = 0, 1, 2, 3
- **Representation.** 506600 qSOFA (SNOMED) or 1616732 Quick SOFA score (LOINC), from MEASUREMENT or OBSERVATION. The value is value_as_number, or the numeric verbatim if that is empty. Each patient gets one value, the record closest to the index date, as in sofa.sql. A patient counts in row k when round(value) = k.
- **Rejected.** Recomputing the score from SBP, RR and mental status (E7).
- **Missing values.** Patients without a value appear in no row.
- **Confidence:** medium-high.

## s3_59 Hospital admission < 12 months
- **Values (ADM).** desc of 8715 Hospital admission and 4205408 Inpatient stay.
- **Branches.**
  - **History pattern.** An ADM value under a HIST attribute other than those that exceed one year. The excluded attributes are "longer than 1/3/5/10 years ago" (1340207, 1340213, 1340214, 1340208) and "within 3/5/10 years" (1340224, 1340225, 1340219). Mapping evidence: "H/O: Admission in last year" maps to 1340218 History of event within 1 year with value 8715, and 765465 "Hospital inpatient stay within past 30 days" maps to 1340216 with value 4205408.
  - **3019044 History of Hospitalization (LOINC)**, not negated.
  - **An ADM concept as an attribute**, not negated, that also has a positive value or a date before the index date. 8715 has emergency-room admission descendants, and this condition stops a record of the index ED admission from counting.
  - **A PROCEDURE_OCCURRENCE with an ADM concept**, dated before the index date.
- **Rejected.** Prior inpatient VISIT_OCCURRENCE rows. A Yes/No answer has no dates, and building visits from it would be reconstruction (E8). Such visits could also come from other forms. ICU admission (4138933) is not under 8715 and stays separate (s3_71).
- **Basis:** E3, E4, E5, E7.
- **Risk.** An ETL that writes 8715 for the index admission with a positive value would make every patient count.
- **Confidence:** medium.

## s3_60 Antibiotics < 3 months
- **Concept set.** desc(21602795 ATC J, Antiinfectives for systemic use). It includes the ATC classes and their RxNorm descendants. A record matches on drug_concept_id or drug_source_concept_id (E2), the latter covering ATC source codes (item 89).
- **Branches.**
  - DRUG_EXPOSURE starting on or before index + 365 days, excluding rows that start on the index date. The ED empirical antibiotic (item 92) is dated then.
  - An OBSERVATION with a HIST attribute (including 3021806 History of Medication use and the "within 3 months" attribute 1340222), a drug value, and a date on or before index + 365.
- **Window.** Only the reference rule of "more than 365 days after" is applied. The 3-month window is not re-checked (E11).
- **Rejected.** Using visit links to separate the empirical antibiotic. Both forms may be linked to the ED visit.
- **Risk.** Previous antibiotics dated exactly on the ED date are lost. An empirical antibiotic dated after the ED date would be counted.
- **Confidence:** medium.

## s3_61 Infection < 12 months
- **Concept set (INF).**
  - desc(432250 Infectious disease);
  - plus desc of every site-of-infection concept set (RATIONALE_3), including those outside 432250: 435613 Cellulitis, 195856 Cholangitis, 192956 Cholecystitis, and the catheter infections;
  - plus 4170143 Respiratory tract infection, 4328373 Pyrexia of unknown origin (item 75 value 14) and 37016308 Infection caused by MDR bacteria;
  - EXCEPT desc of 194984 Liver disease and viral hepatitis (comorbidity), 439727 HIV and 4267414 AIDS (comorbidity), 132736 Bacteremia and 4202922 Fungemia (index blood culture), and 132797 Sepsis and 196236 Septic shock (index episode).
- **Branches.**
  - A CONDITION_OCCURRENCE in INF that is dated before the index date or has condition_status 32906 "Resolved condition" (E10).
  - An OBSERVATION attribute in INF, not negated, dated before the index date.
  - An OBSERVATION value in INF under a strict history attribute (the 1340204-1340226 family, 4214956, 3002660), at any date.
- **Window.** None beyond separating the index episode (E11: "No date restriction").
- **Risk.** A previous infection recorded on or after the ED date as a plain condition with no history status cannot be told apart from the index infection and is missed.
- **Confidence:** medium.

## s3_62 Hospital admission < 1 month
- **Values.** ADM as in s3_59.
- **Branches.**
  - An ADM value under 1340216 "within 1 month", 1340217 "within 1 week", 1340221 "within 2 weeks" or 1340223 "within 3 weeks".
  - observation_source_concept_id = 765465 "Hospital inpatient stay within past 30 days", not negated.
  - An ADM attribute, or a procedure, dated between index - 31 and index - 1.
  - A heuristic fallback: two or more distinct positive generic admission records for the patient. It covers ETLs that write items 60 and 61 with the same representation; patients with both Yes have two records.
- **Rejected.** Visits (E8).
- **Risk.** The heuristic can misfire when an ETL duplicates records. The time-specific branches can miss a fully generic representation.
- **Confidence:** low-medium.

## s3_63 Venous catheter (T-RF)
- **Devices.** desc of 4124377 Venous catheter, 4219637 Peripheral intravenous catheter, 4179206 Central venous catheter and 4008499 Implantable venous catheter.
- **Procedures.** desc of 4214115 Catheterization of vein, 4311035 Intravenous cannulation, 4322380 PICC insertion, 42536500 Insertion of catheter into peripheral vein and 4052413 Central venous cannula insertion.
- **Rejected.** 4040722 Implantation to cardiovascular system, the Z95.8 target, which is too broad.
- **Confidence:** medium.

## s3_64 Other indwelling devices
- **Branches.**
  - Any DEVICE_EXPOSURE not in the device sets of items 68-72.
  - The exact generic concepts 4060422 Catheter, 4223622 Implant, 4033677 Prosthetic implant, 4272314 Biomedical device and 4139147 Drain, plus 437758 Dependence on enabling machine or device (Z99.8 target) and 439388 Device status. These count as condition or as non-negated observation attribute.
  - A value of those concepts, or of 37204304 Implantation procedure (the Z97.8 and Z96.89 targets), under a generic history attribute (1340204, 4214956, 4215685, 3002660, 3035885, 4160039, 4160001, 46234706).
- **Why exact.** These concepts are used without descendants because their descendants include the specific devices of items 68-72.
- **Risk.** A specific device the ETL coded with a concept outside my sets would count as "other".
- **Confidence:** low-medium.

## s3_65 Ambulatory invasive procedures < 1 month (T-RF)
- **Concept set.** desc of 4004517 Ambulatory surgery and 4155973 Outpatient procedure.
- **Rejected.** Specific procedure types, which would be unbounded.
- **Risk.** The ETL may choose a generic "Procedure" concept.
- **Confidence:** low-medium.

## s3_66 MDRO infection < 12 months
- **Previous-infection records (pinf).** The s3_61 branches, all dated strictly before the index date (the reference definition). The history-value branch is included with its date restricted the same way.
- **Positive when any of:**
  - The infection concept itself is an MDR infection: desc(37016308) or the other MDR concepts.
  - A row asserting MDR (an MDR value; a non-negated MDR attribute such as 40761210 or 37154632; or an MDR condition) is linked to the pinf record directly or through one intermediate record. The intermediate step covers the culture measurement of items 77-78 (E8).
  - A fallback: an MDR-asserting row dated before the index date with no links, for a patient who has a pinf record and no colonisation record. Without links, the MDRO item of a colonisation (item 86) cannot be told apart from that of an infection (item 79).
- **Risk.** A colonisation MDR flag linked by the ETL to an infection record, or unlinked flags on patients who have both forms.
- **Confidence:** low-medium.

## s3_67 Urinary catheter (T-RF)
- **Concept set.** desc of 4070667 Urinary catheter, 4145603 Urethral catheter, 4250000 Urethral catheterization, 4076762 Insertion of indwelling urethral catheter and 4222407 Urinary catheterization status.
- **Extra history value.** 4042840 Introduction to urinary tract, the Z96.0 target.
- **Confidence:** medium.

## s3_68 Prosthetic surgery < 12 months (T-RF)
- **Concept set.** desc of 1242869 Prosthetic arthroplasty of joint, 40481840 Arthroplasty and 4152780 Presence of orthopedic joint implant, plus 37204304 Implantation procedure as a procedure or attribute, exact.
- **37204304 as a history value.** It counts only under a "within …" attribute (1340216-1340218, 1340220-1340223, 1340226). Under a generic history attribute it means "presence of device" and belongs to s3_64.
- **Risk.** Prosthetic surgery coded as generic 4301351 Surgical procedure would fall into s3_70.
- **Confidence:** medium-low.

## s3_69 Colonisation < 12 months
- **Concept set.** desc(4280828 Carrier of infectious organism). It includes Staphylococcus, MRSA and VRE carrier, among others. Item 82 is the "Infectious agent carrier" field.
- **Branches.**
  - A condition with a carrier concept.
  - A carrier attribute in MEASUREMENT or OBSERVATION that is not negated (an organism value counts as positive).
  - A carrier value under a HIST attribute.
  - A carrier attribute of any value that is linked (FACT_RELATIONSHIP or event fields) to a row whose value is an organism. This applies the "organism filled" rule (item 85) even when the carrier answer was No.
- **Window.** None (E11).
- **Rejected.** Treating unlinked surveillance cultures as colonisations: with the generic 6463-4 test they cannot be told apart from previous-infection cultures.
- **Confidence:** medium.

## s3_70 Non-prosthetic surgery < 12 months (T-RF)
- **Concept set.** 4301351 Surgical procedure, exact: its descendants are every operation, including prosthetic ones.
- **Branches.** Procedure, attribute or history value. "History of surgery" (4058419 and similar) maps to 1340204 with value 4301351.
- **Confidence:** medium.

## s3_71 ICU admission < 12 months (T-RF)
- **Concept set.** desc(4138933 Admission to intensive care unit). It includes cardiac, respiratory and adult ICU admissions.
- **Rejected.** Prior visits of type 32037 Intensive Care (E8).
- **Confidence:** medium.

## s3_72 "MDRO colonisation" < 12 months
- **Representation.** The colonisation records of s3_69 whose own record date is between index - 365 and index, both ends included. This is the reference definition. Item 86 (MDRO) is deliberately not used.
- **Risk.** If the ETL dates history-pattern rows at the recording date instead of item 81, the window cannot exclude old colonisations.
- **Confidence:** medium-low.

## s3_73 Prosthetic cardiac valve (T-RF)
- **Concept set.**
  - desc(4102679 Cardiac valve prosthesis);
  - desc(42538119 Transplanted heart valve present), the Z95.2 and Z95.4 target;
  - the valve-replacement procedures, each with descendants: 4165384, 4013355, 44783274, 4145119, 4145884 and 4290755.
- **Confidence:** medium-high.

## s3_74 Permanent haemodialysis (T-RF)
- **Concept set.**
  - desc of 4120120 Hemodialysis, 40480136 Dependence on hemodialysis, 4181476 Dependence on hemodialysis due to ESRD and 46273700 Maintenance hemodialysis;
  - exact concepts 4019967 Dependence on renal dialysis (Z99.2), 4146536 Renal dialysis, 4179226 Dependence on dialysis due to ESRD and 4032243 Dialysis procedure (Z49.1). These are exact because their descendants include peritoneal dialysis.
- **Risk.** A peritoneal-dialysis patient coded with Z99.2 counts here.
- **Confidence:** medium.

## s3_75 Peritoneal dialysis (T-RF)
- **Concept set.** desc of 4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis, 4080169 CAPD, 4323627 Automated peritoneal dialysis and 4177685 Dependence on peritoneal dialysis due to ESRD.
- **Confidence:** medium-high.

## s3_76 Nasogastric tube (T-RF)
- **Concept set.** desc of 4063122 Nasogastric tube, 4227418 Insertion of nasogastric tube, 4047288 Nasogastric feeding and 3657523 Recently performed insertion of nasogastric tube.
- **Confidence:** medium.

## s3_77 Ventriculoperitoneal shunt (T-RF)
- **Concept set.** desc of 4107114 Ventriculoperitoneal shunt (device), 4188466 Ventriculoperitoneal shunt (procedure) and 4003037 Creation of cerebrospinal fluid shunt.
- **Extra history value.** 40492327 Drainage of cerebrospinal fluid, the Z98.2 target. It is used only as a history value: as a procedure it could be a diagnostic CSF drainage in a CNS infection.
- **Confidence:** medium.
