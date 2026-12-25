# RATIONALE, part 2 of 3: signs, comorbidities, qSOFA and previous risk factors

The conventions K1 to K6 of RATIONALE_1.md apply to every entry in this part.

## Signs at the ED, rows s3_26 to s3_32: shared representation

- **Representation.** Each file first builds a set of flag rows: rows that state the sign directly. A flag row is any
  of the following:
  - a CONDITION_OCCURRENCE in the sign's set;
  - an OBSERVATION in the set, read under K2 and K3;
  - a MEASUREMENT whose concept is in the set;
  - a row (MEASUREMENT or OBSERVATION) whose value is the LOINC answer naming the sign (the "va" list), under a
    non-negation attribute;
  - a vital-sign MEASUREMENT whose `value_as_concept_id` is High (4328749, 45876384) or Low (4267416, 45881666), as the
    sign requires.

  A patient counts when they have a flag row. The numeric reading is a fallback: it applies only if the instance holds
  no flag row at all for that sign (a NOT EXISTS over the whole flag set). In that case a patient counts when a
  vital-sign MEASUREMENT `value_as_number` passes the threshold.
- **Why the fallback is instance-level.** Signs are Yes/No items in the eCRF (no measured values). The ETL either
  writes them as findings, which makes them flag rows, or it does not. Applying a numeric threshold patient by patient
  would also count patients whose recorded answer was No (E5, E11). The fallback is there only for an instance that
  writes no sign findings at all (E7: one justified alternative).
- **Time window.** None. Signs belong to the single ED episode (brief section 3).
- **Basis.** E1, E3, E5, E7, E11. CDM: MEASUREMENT (value_as_concept_id for High and Low interpretations), OBSERVATION.
- **Common risk.** A "No" sign stored as a sign concept with a value outside NEG.

## spec/rows/s3_26.sql (Tachycardia)

- **Concept set.** Descendants of 444070 Tachycardia. The va answer is 45877481 Tachycardia.
- **Vitals.** 3027018 Heart rate and the other heart-rate concepts in the file (3001376, 3003841, 4301868), with
  value High.
- **Fallback.** Heart rate above 90/min (the SIRS and Sepsis criterion).
- **Confidence.** Medium.

## spec/rows/s3_27.sql (Hypoxaemia)

- **Concept set.** Descendants of 437390 Hypoxemia.
- **Vitals.** 40762499 Oxygen saturation in Arterial blood by Pulse oximetry and the other SpO2 concepts in the file
  (40762508, 3016502, 3013502, 4196147, 40483579), with value Low.
- **Fallback.** SpO2 below 90 %. A value of 1 or less is read as a fraction.
- **Main risk.** The cut-off of the source (90 % or 92 %) is not in the dictionary.
- **Confidence.** Medium.

## spec/rows/s3_28.sql (Hypotension)

- **Concept set.** Descendants of 317002 Low blood pressure. The va answer is 45876625 Hypotension.
- **Vitals.** The blood-pressure concepts in the file (3004249 Systolic blood pressure, 4152194, 4326744, 3027598,
  4239021), with value Low.
- **Fallback.** Systolic pressure between 0 and 90 mmHg.
- **Alternatives.** Shock concepts are not under 317002 and are not added. Septic shock is item 47.
- **Confidence.** Medium.

## spec/rows/s3_29.sql (Fever, sign)

- **Concept set.** Descendants of 4141062 Fever greater than 100.4 Fahrenheit, 4260205 Hyperpyrexia and 37162916
  Hyperthermia, plus 4178904 Body temperature above reference range (exact). The va answers are 45879562 Hyperthermia
  and 45878866 Fever.
- **Vitals.** 3020891 Body temperature and the other temperature concepts in the file (3006322, 3022060, 3025085,
  3025163, 3025926, 4302666), with value High.
- **Fallback.** Temperature above 38 °C.
- **Alternatives.** 437663 Fever (the symptom concept, s3_09) is not included, to keep the symptom and the sign apart.
- **Main risk.** If the ETL used 437663 for the sign, this row is undercounted. 4178904 is taken exact because its
  descendants include the symptom concept.
- **Confidence.** Low to medium.

## spec/rows/s3_30.sql (Tachypnoea)

- **Concept set.** Descendants of 317376 Tachypnea. The va answer is 45879564 Tachypnea.
- **Vitals.** 3024171 Respiratory rate and 4313591, with value High.
- **Fallback.** Respiratory rate above 20/min.
- **Main risk.** If the source used the qSOFA cut-off (22/min) in a numeric derivation, the fallback differs.
- **Confidence.** Medium.

## spec/rows/s3_31.sql (Altered mental status)

- **Concept set.** 436222 Altered mental status and 4162499 Transient altered mental status, both exact. The va answer
  is 45883054 Altered mental status. A MEASUREMENT value branch is also read.
- **Alternatives.** Descendants of 436222 were not taken because they include 4027314 Mental health impairment (a
  chronic state).
- **Fallback.** None. Glasgow below 15 is a SOFA component (item 50), not this item.
- **Main risk.** Confusion or delirium coded with its own concept is not counted.
- **Confidence.** Medium.

## spec/rows/s3_32.sql (Hypothermia)

- **Concept set.** Descendants of 435371 Hypothermia, plus 3661548 Body temperature below reference range. The va
  answer is 45884826 Hypothermia.
- **Vitals.** The temperature concepts of s3_29, with value Low.
- **Fallback.** Temperature between 0 and 36 °C.
- **Confidence.** Medium.

## Comorbidities, rows s3_34 to s3_50: shared representation

- **Representation.**
  - CONDITION_OCCURRENCE with the concept in the set, at any date.
  - OBSERVATION with the concept as attribute (K2).
  - OBSERVATION with the concept as value, under any attribute that is not a negation attribute. The descendants of
    40481925, 4030249 and 4032324 are excluded. This keeps History of event (1340204) and its time-window descendants,
    because past history goes to OBSERVATION with a history attribute (E4).
- **Time window.** None. Comorbidities are chronic states recorded at the episode.
- **Basis.** E1, E3, E4, E5, E10. CONDITION_OCCURRENCE is kept because an ETL often writes chronic diagnoses present at
  the visit as conditions of that visit.
- **Common risk.** A "No" answer encoded as the comorbidity concept with a value outside NEG.

## spec/rows/s3_34.sql (Diabetes)

- **Concept set.** Descendants of 201820 Diabetes mellitus.
- **Confidence.** High.

## spec/rows/s3_35.sql (Immunosuppression)

- **Concept set.** Descendants of 4242843 Immunosuppression, 4157007 Patient immunosuppressed, 433740 Immunodeficiency
  disorder, 4140977 Secondary immune deficiency disorder and 4314777 Immunosuppressive therapy. The descendants of
  439727 Human immunodeficiency virus infection and 4267414 AIDS are removed (AIDS has its own row).
- **Tables.** 4314777 is a Procedure, so a PROCEDURE_OCCURRENCE branch is added (K5).
- **Main risk.** Immunosuppression documented only as drug exposures is not read. The dictionary item is a diagnosis
  flag, so drugs are not used (E7).
- **Confidence.** Medium.

## spec/rows/s3_36.sql (Neoplasia)

- **Concept set.** Descendants of 443392 Malignant neoplastic disease, minus the descendants of 4147164 Malignant tumor
  of lymphoid hemopoietic and related tissue, 4189640 Neoplasm of hematopoietic cell type, 432571 Malignant lymphoma
  and 317510 Leukemia.
- **Alternatives.** Haematological malignancies are separate Charlson items (s3_45, s3_46).
- **Main risk.** The source may count lymphoma and leukaemia patients under neoplasia as well.
- **Confidence.** Medium.

## spec/rows/s3_37.sql (Chronic kidney disease)

- **Concept set.** Descendants of 46271022 Chronic kidney disease.
- **Confidence.** High.

## spec/rows/s3_38.sql (Congestive heart failure)

- **Concept set.** Descendants of 316139 Heart failure, minus the descendants of 132797 Sepsis.
- **Alternatives.** "Myocardial dysfunction with sepsis" sits under Heart failure and is an acute event of the
  episode, so it is removed.
- **Confidence.** High.

## spec/rows/s3_39.sql (Chronic lung disease)

- **Concept set.** Descendants of 4186898 Chronic lung disease and 255573 Chronic obstructive pulmonary disease, minus
  the descendants of 432250 Infectious disease.
- **Alternatives.** COPD is not under 4186898 in this release, so it is added explicitly.
- **Confidence.** Medium to high.

## spec/rows/s3_40.sql (Cerebrovascular disease)

- **Concept set.** Descendants of 381591 Cerebrovascular disease.
- **Confidence.** High.

## spec/rows/s3_41.sql (Peripheral vascular disease)

- **Concept set.** Descendants of 321052 Peripheral vascular disease.
- **Confidence.** High.

## spec/rows/s3_42.sql (Dementia)

- **Concept set.** Descendants of 4182210 Dementia.
- **Confidence.** High.

## spec/rows/s3_43.sql (Liver disease)

- **Concept set.** Descendants of 194984 Disease of liver.
- **Main risk.** The dictionary item may mean only moderate or severe disease.
- **Confidence.** Medium to high.

## spec/rows/s3_44.sql (Myocardial infarction)

- **Concept set.** Descendants of 4329847 Myocardial infarction.
- **Confidence.** High.

## spec/rows/s3_45.sql (Lymphoma)

- **Concept set.** Descendants of 432571 Malignant lymphoma.
- **Confidence.** High.

## spec/rows/s3_46.sql (Leukaemia)

- **Concept set.** Descendants of 317510 Leukemia.
- **Confidence.** High.

## spec/rows/s3_47.sql (Collagenopathy)

- **Concept set.** Descendants of 255334 Collagen disease (SLE, Sjögren, polymyalgia rheumatica, mixed connective
  tissue disease).
- **Main risk.** Rheumatoid arthritis, which the Charlson connective-tissue item includes, is not under 255334.
- **Confidence.** Medium.

## spec/rows/s3_48.sql (Peptic ulcer)

- **Concept set.** Descendants of 4027663 Peptic ulcer.
- **Confidence.** High.

## spec/rows/s3_49.sql (AIDS)

- **Concept set.** Descendants of 4267414 AIDS and 439727 Human immunodeficiency virus infection.
- **Alternatives.** HIV infection is included because an ETL may map the Charlson "AIDS" item to HIV disease.
- **Main risk.** HIV-positive patients without AIDS are counted.
- **Confidence.** Medium.

## spec/rows/s3_50.sql (Hemiplegia)

- **Concept set.** Descendants of 374022 Hemiplegia.
- **Confidence.** High.

## qSOFA, rows s3_54 to s3_57

- **Representation.** MEASUREMENT or OBSERVATION with concept 506600 qSOFA - quick Sequential Organ Failure Assessment
  or 1616732 Quick SOFA score SOFA.quick (exact), using `value_as_number`. Each patient gets one value: the record
  nearest the ED visit start, with ties going to the higher value. s3_54, s3_55, s3_56 and s3_57 return the patients
  whose value is 0, 1, 2 and 3.
- **Alternatives.** Deriving qSOFA from respiratory rate, systolic pressure and mental status was rejected. Item 58 is
  the recorded number (E11).
- **Basis.** E1, E11.
- **Main risk.** A non-integer or missing value. Patients without a value fall in no row, which is correct.
- **Confidence.** Medium.

## Previous risk factors, rows s3_59 to s3_77: shared representation

- **Representation.** Items 60 to 73 are Yes/No answers, some with a time window. The expected carrier is OBSERVATION
  with a history attribute and the event as value (E4). In this vocabulary the SNOMED "History of X" and "X in situ"
  concepts map to 1340204 History of event plus a "Maps to value" for the procedure. Examples:
  - 4208026 Urinary catheter in situ maps to value 36715149;
  - 3558950 Nasogastric tube in situ maps to value 4227418;
  - Z97.8 maps to value 37204304.

  The history family has time-window descendants: 1340219 within 10 years, 1340225 within 5 years, 1340224 within 3
  years, 1340218 within 1 year, 1340226 within 6 months, 1340222 within 3 months, 1340220 within 2 months, 1340216
  within 1 month, 1340223 within 3 weeks, 1340221 within 2 weeks, 1340217 within 1 week.
- **Status items (66 to 73).** These also read three other places: DEVICE_EXPOSURE (the device), PROCEDURE_OCCURRENCE
  (its insertion), and OBSERVATION with the concept as attribute or as value under a non-negation attribute.
- **Time window.** No row-level date window (E11). The windows are part of the items' definitions and the rows
  re-check no dates. The eCRF has no ED procedures, so procedure and device rows can only come from these items.
- **Basis.** E1, E2, E3, E4, E5, E7, E11; CDM DEVICE_EXPOSURE, PROCEDURE_OCCURRENCE, OBSERVATION.
- **Common risk.** The ETL's choice of value concept is unknown. The sets are built around the concepts that the
  vocabulary's own "in situ" and "history of" mappings point to.

## spec/rows/s3_59.sql (Hospital admission < last 12 months)

- **Representation.** Either of two readings:
  - attribute in 1340204, 1340219, 1340225, 1340224, 1340218, 1340226, 1340222 or 1340220, with value 8715 Hospital
    admission (exact), the descendants of 4205408 Inpatient stay, or 45884746 Hospitalization;
  - attribute 8715, 4205408 or 3019044 History of Hospitalization with a non-negated value.
- **Alternatives.** The windows of 1 month or less (1340216, 1340223, 1340221, 1340217) are left to item 61 (s3_62),
  because both items are separate answers. 8715 is taken exact because its descendants include 4176269 Emergency room
  admission (the index episode). Prior VISIT_OCCURRENCE rows were rejected: a dateless Yes/No answer cannot create a
  dated visit (E6, E7).
- **Main risk.** If the ETL used plain 1340204 for both items 60 and 61, item-61 patients also appear here.
- **Confidence.** Medium.

## spec/rows/s3_60.sql (Antibiotics < last 3 months)

- **Representation.**
  - DRUG_EXPOSURE whose `drug_concept_id` or `drug_source_concept_id` descends from 21602795 ANTIINFECTIVES FOR
    SYSTEMIC USE (ATC J). The ATC-to-RxNorm ancestry is in concept_ancestor, and item 89 is coded directly to ATC J.
    The start date must be no later than the index date + 365.
  - OBSERVATION with a history attribute (descendants of 1340204, or 3021806 History of Medication use) and as value
    an ATC J drug or a descendant of 4085730 Antibiotic therapy, with the same date limit.
- **Exclusion of the ED empirical antibiotic (item 92).** Item 92 has no date of its own, so its exposure can only be
  dated on the index date. Rows dated on the index date are dropped, unless they carry a visit other than the ED
  visit.
- **Basis.** E1, E2, E10, E11 (the 365-day rule and the absence of any other date restriction come from the row
  definition).
- **Main risk.** A previous antibiotic given on the index date is lost. An empirical antibiotic dated after the index
  date would be counted.
- **Confidence.** Medium.

## spec/rows/s3_61.sql (Infection < last 12 months)

- **Representation.**
  - CONDITION_OCCURRENCE in the previous-infection set PI with `condition_start_date` before the index date, or with
    condition_status 32906 Resolved condition (E10).
  - OBSERVATION with a history attribute (descendants of 1340204) and value in PI, at any date.
  - OBSERVATION with a PI attribute dated before the index date, not negated.
- **PI set.** It covers the 14 syndrome codes of item 75 through their site concepts. It is the descendants of:
  81902 Urinary tract infectious disease, 4028389 Infectious disease of lung, 255848 Pneumonia, 4175297 Lower
  respiratory tract infection, 4170143 Respiratory tract infection, 4028062 Infectious disease of abdomen, 196152
  Peritonitis, 3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis, 4098128 Ascending
  cholangitis, 4028265 Infectious disease of cardiovascular system, 4119460 Infective endocarditis, 201093 Infection
  of skin and/or subcutaneous tissue, 4320030 Soft tissue infection, 435613 and 4299470 Cellulitis, 4028070 Infectious
  disease of central nervous system, 435785 Meningitis, 4181811 Infection of vascular catheter, 42537216 Catheter
  related bloodstream infection, 1077006 Localized infection associated with central venous catheter, 4258835
  Infection associated with catheter, 43021283 Infection associated with vascular device, 4044878 Infection of ear,
  4181583 Upper respiratory infection, 4283893 Sinusitis, 4226263 Pharyngitis, 4234533 Tonsillitis, 72410 Infection of
  bone, 4180167 Infectious disorder of joint, 4193176 Musculoskeletal infective disorder, 4193182 Female genital
  infection, 4193988 Genital infection, 4075295 Postnatal infection, 4021397 Chorioamnionitis, 4302765 Endometritis,
  4062133 Infection of obstetric surgical wound, 199067 Female pelvic inflammatory disease, 4200518 Infection of uterus,
  4331670 Infection of bloodstream and 4328373 Pyrexia of unknown origin. It also includes 432250 Infectious disease
  (exact, for "Other/uncertain"), and it removes the descendants of 4291005 Viral hepatitis.
- **Alternatives.** All descendants of 432250 were rejected: they would include chronic infections recorded as
  comorbidities (HIV, viral hepatitis under "Infectious disease of abdomen").
- **Main risk.** A previous infection dated on or after the index date (a data-entry error, which the row definition
  still counts) is lost when it is stored as a condition.
- **Confidence.** Medium.

## spec/rows/s3_62.sql (Hospital admission < last month)

- **Representation.** Attribute 1340216, 1340223, 1340221 or 1340217 (1 month or less), with value 8715, a descendant
  of 4205408, or 45884746.
- **Main risk.** An ETL without time-window attributes would make this row empty or identical to s3_59.
- **Confidence.** Low to medium.

## spec/rows/s3_63.sql (Venous catheter)

- **Concept set.** Descendants of:
  - devices: 4124377 Venous catheter, 4179206 Central venous catheter, 3661484 Peripheral venous cannula;
  - procedures: 4214115 Catheterization of vein, 4052413 Central venous cannula insertion, 4049832 Insertion of
    peripheral venous cannula into peripheral vein.

  The "venous catheter in situ" concepts map to 1340204 with values under 4214115 (42709988, 40482732).
- **Alternatives.** 4121349 Vascular catheter (which includes arterial catheters) and 4311035 Intravenous cannulation
  were rejected as too broad (E1).
- **Main risk.** A blood-sampling venous procedure written to PROCEDURE_OCCURRENCE for the ED episode would be counted.
- **Confidence.** Medium.

## spec/rows/s3_64.sql (Other indwelling devices)

- **Representation.**
  - DEVICE_EXPOSURE rows whose device is not in the specific device sets of items 68 to 72 and 64. Those sets are the
    descendants of 4121349, 4124377, 4179206, 3661484, 4070667, 4145603, 4035421, 4145656, 4063122, 45772272, 4107114,
    4102679 and 4033677.
  - OBSERVATION with attribute 1340204 (exact) and value 37204303 Insertion procedure, 37204304 Implantation
    procedure, 4169265 Device or 4223622 Implant. 4265443 "Device in situ" maps to 1340204 + 37204303, and ICD10 Z97
    and Z97.8 map to 1340204 + 37204304.
- **Alternatives.** Taking any device was rejected: the specific items would then double count.
- **Main risk.** This item has no natural concept. The ETL's choice cannot be predicted.
- **Confidence.** Low.

## spec/rows/s3_65.sql (Ambulatory invasive procedures < last month)

- **Representation.**
  - OBSERVATION with a history attribute and value 4322976 Procedure (exact), or a descendant of 4179713 Endoscopic
    procedure, 4004517 Ambulatory surgery or 4155973 Outpatient procedure.
  - PROCEDURE_OCCURRENCE with the same set, or with `procedure_source_concept_id` = 40573496 Invasive procedure
    (non-standard, maps to 4322976; E2).
- **Main risk.** A generic "Procedure" row recorded for any other reason would be counted.
- **Confidence.** Low.

## spec/rows/s3_66.sql (MDRO infection < last 12 months)

- **Representation.** Three readings, all dated strictly before the index date:
  - **(a)** CONDITION_OCCURRENCE in the descendants of 4249827 Infection caused by antimicrobial resistant bacteria,
    37394537, 37016308 Infection caused by multi drug resistant bacteria, 40486500, 761972 or 440940 Methicillin
    resistant Staphylococcus aureus infection.
  - **(b)** The same set as a history value.
  - **(c)** An MDRO flag row (the MDRO set of isolates.sql, as attribute not negated or as value) that reaches a
    previous-infection row (PI set as condition, attribute or history value) within 4 hops of the link graph.
- **Link graph (E8).** Built from the event fields, FACT_RELATIONSHIP (domains 21, 27, 36, 19) and EPISODE_EVENT.
- **Alternatives.** Unlinked MDRO flags were rejected. They cannot be told apart from item 86 (MDRO in previous
  colonisation), and rebuilding the link from dates is excluded (E8).
- **Main risk.** If the ETL writes no links and no MDRO-infection concept, the row is empty.
- **Confidence.** Low.

## spec/rows/s3_67.sql (Urinary catheter)

- **Concept set.** Descendants of:
  - devices: 4070667 Urinary catheter, 4145603 Urethral catheter, 4035421 Indwelling urinary catheter, 4145656
    Indwelling urethral catheter;
  - procedures: 36715149 Introduction of urinary catheter, 4250000 Urethral catheterization, 4023112 Cystostomy and
    insertion of suprapubic catheter (the values of the urinary-catheter "in situ" mappings).

  Also the LOINC answers 21499238 Urethral catheter and 36308327 Indwelling catheter.
- **Confidence.** Medium.

## spec/rows/s3_68.sql (Prosthetic surgery < last 12 months)

- **Representation.** PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE, or a history value in the set: the descendants of
  37204304 Implantation procedure, 40481840 Arthroplasty and 4033677 Prosthetic implant, minus the descendants of
  4145884 Prosthetic replacement of heart valve, 4160418 and 4102679 Cardiac valve prosthesis (item 72).
- **Exclusion.** The pair attribute 1340204 + value 37204304 is excluded: it is the vocabulary's mapping of "Presence
  of other devices" (Z97.8), which belongs to s3_64.
- **Main risk.** Implanted devices (for example a pacemaker in situ) recorded as history of their implantation are
  counted as prosthetic surgery.
- **Confidence.** Low to medium.

## spec/rows/s3_69.sql (Colonisation < last 12 months)

- **Representation.** Three readings, with no date restriction:
  - **(a)** A carrier OBSERVATION (descendants of 4280828 Carrier of infectious organism, not negated) that has an
    organism as value, or whose concept names the organism. Every descendant except 4280828, 1243997 and 1243842
    names it (for example 4160859 Carrier of methicillin resistant Staphylococcus aureus).
  - **(b)** An organism-valued row that reaches a carrier row through the link graph.
  - **(c)** An organism-valued row outside the ED episode (dated before the index date and not in the ED visit) that
    reaches no previous-infection row. This is a previous culture that does not belong to an infection record.
- **Organisms.** As in isolates.sql.
- **Basis.** E3, E5, E6, E8, E11. Item 85 is coded to SNOMED organisms (ECL << 410607006).
- **Main risk.** With no links in the instance, (c) also takes the previous-infection cultures.
- **Confidence.** Low.

## spec/rows/s3_70.sql (Non-prosthetic surgery < last 12 months)

- **Concept set.** Descendants of 4301351 Surgical procedure, minus the descendants of:
  - 4027403 Introduction procedure (implants, catheters and tubes);
  - 40481840 Arthroplasty;
  - 4146536 Renal dialysis;
  - 4179713 Endoscopic procedure, 4004517 Ambulatory surgery and 4155973 Outpatient procedure (item 65);
  - 4188466 Ventriculoperitoneal shunt and 4003037 Creation of cerebrospinal fluid shunt (item 71).
- **Tables.** PROCEDURE_OCCURRENCE, or a history value. 4058419 History of surgery maps to 1340204 + 4301351.
- **Confidence.** Medium.

## spec/rows/s3_71.sql (ICU admission < last 12 months)

- **Representation.** A history attribute with value in the descendants of 4138933 Admission to intensive care unit,
  or the LOINC answer 45877945. Or attribute 4138933, not negated.
- **Confidence.** Medium.

## spec/rows/s3_72.sql (MDRO colonisation < last 12 months)

- **Representation.** Any previous-colonisation record dated from the index date - 365 to the index date (both
  included). A record is a carrier row (not negated) or an organism row that is read as colonisation, as in s3_69 (b)
  and (c). The MDRO flag is not used, as the row definition says (E11).
- **Main risk.** Colonisation records without a real date (imputed to the index date) are counted. The same link
  dependency applies as in s3_69.
- **Confidence.** Low.

## spec/rows/s3_73.sql (Prosthetic cardiac valve)

- **Concept set.** Descendants of 4102679 Cardiac valve prosthesis, 4145884 Prosthetic replacement of heart valve,
  4160418, and 42538119 Transplanted heart valve present (ICD10 Z95.2 maps to it).
- **Confidence.** Medium.

## spec/rows/s3_74.sql (Permanent haemodialysis)

- **Concept set.** Descendants of 4120120 Hemodialysis and 40480136 Dependence on hemodialysis, plus 4019967
  Dependence on renal dialysis (exact; Z99.2 maps to it), 4146536 Renal dialysis (exact) and the LOINC answer 45876925
  Hemodialysis.
- **Alternatives.** Peritoneal dialysis is not under 4146536 in this release. Its dependence concept 40482357 is a
  child of 4019967, so 4019967 is taken exact.
- **Main risk.** Generic "renal dialysis" records of peritoneal-dialysis patients are counted here.
- **Confidence.** Medium.

## spec/rows/s3_75.sql (Peritoneal dialysis)

- **Concept set.** Descendants of 4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis and
  37156340 Insertion of peritoneal dialysis catheter (the value of "Peritoneal dialysis catheter in situ"), plus the
  LOINC answer 45880237 Peritoneal Dialysis.
- **Confidence.** Medium.

## spec/rows/s3_76.sql (Nasogastric tube)

- **Concept set.** Descendants of 4063122 Nasogastric tube, 45772272 Nasogastric feeding tube and 4227418 Insertion of
  nasogastric tube (the value of "Nasogastric tube in situ").
- **Confidence.** Medium.

## spec/rows/s3_77.sql (Ventriculoperitoneal shunt)

- **Concept set.** Descendants of 4107114 Ventriculoperitoneal shunt (device), 4188466 Ventriculoperitoneal shunt
  (procedure) and 4003037 Creation of cerebrospinal fluid shunt (the value of "Hydrocephalic shunt catheter in
  situ").
- **Source concept (E2).** `observation_source_concept_id` = 3586481 Ventriculoperitoneal shunt catheter in situ, which
  is non-standard with no Maps to.
- **Main risk.** Other CSF shunts (for example lumboperitoneal) are counted.
- **Confidence.** Medium.
