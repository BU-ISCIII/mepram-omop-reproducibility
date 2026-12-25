# RATIONALE, part 2: rows s3_34 to s3_90

The shared blocks (IDX, EV/LK, NEG, G-O, G-M, T-SYM, LNK) are defined in RATIONALE_1.md, section 0. The following are added here.

- **T-COM (comorbidities).** The concept set cs is searched in:
  - CONDITION_OCCURRENCE (presence);
  - OBSERVATION as event concept, with G-O;
  - the history branch H: OBSERVATION with observation_concept_id 1340204-1340226 (OMOP Extension 'History of event' and its windowed variants), value_as_concept_id in cs and qualifier not in NEG.

  No time restriction: the Charlson items, with their type items 21 and 26, are the only source of these concepts (A3, E11). Basis: E1, E3, E4, E5, A4(a)(b). ICD-10-CM 'Personal history of' and 'Presence of' Z-codes map to 1340204 plus a value, so H covers them.

  Shared rejected alternatives:
  - MEASUREMENT (Condition-domain concepts; E7);
  - text or source-value matching (E7);
  - family history 4167217 and 'No history of' attributes (E3).

  Shared main risk: an ETL that stores the Yes/No item under a custom or 0 concept with only a source value.
- **T-RF (MDRO risk factors).** T-COM, plus:
  - PROCEDURE_OCCURRENCE.procedure_concept_id;
  - DEVICE_EXPOSURE.device_concept_id, for device items.

  The history branch uses the windows of A7. Event rows carry no date restriction unless the row definition requires one (E11).
- **T-SITE (site of infection, item 45).** CONDITION_OCCURRENCE and OBSERVATION (with G-O) with the concept in cs. A record counts only when both conditions hold:
  - it is dated on or after index_date;
  - it is linked to an index-episode visit (EV), or it has no visit and its table uses no visit links at all (LK).

  This is the exact complement of the s3_61 rule (date before index_date, or not linked to the episode), so each infection record is either the episode site or a previous infection. Basis: E10, E8, A3, E11 ("site of infection of the ED episode").

  Shared rejected alternatives:
  - the history branch (A4(b));
  - 4084383 Source of infection, which is non-standard;
  - the value pattern (a site attribute with the infection as value; E3, E7).

  Shared main risk: previous infections that the ETL links to the ED visit and dates on or after index_date would count as the site.

## Comorbidities

### s3_34 Diabetes (item 27 = 1 or 2)
- **Representation.** T-COM, descendants of 201820 Diabetes mellitus. Both severities count (A6).
- **Basis.** E1, A6.
- **Main risk.** Low.
- **Confidence.** High.

### s3_35 Immunosuppression (item 29)
- **Representation.** T-COM with the descendants of 4242843 Immunosuppression and 4122339 Drug-induced immunodeficiency, plus 433740 Immunodeficiency disorder and 4140977 Secondary immune deficiency disorder (both exact). The descendants of 439727 Human immunodeficiency virus infection and 4267414 AIDS are removed (item 24).
- **Alternatives.** 433740 and 4140977 are exact because their descendants include HIV/AIDS and primary immunodeficiencies. Item 30 causes (transplant, neutropenia, corticosteroids, chemotherapy) are rejected as a substitute for item 29 (E7, E11).
- **Basis.** E1, A9.
- **Main risk.** The ETL records only the item-30 cause.
- **Confidence.** Medium.

### s3_36 Neoplasia (item 20 = 2 or 3)
- **Representation.** T-COM with the descendants of 443392 Malignant neoplastic disease and 438112 Neoplastic disease, minus the descendants of:
  - 4147164 Malignant tumor of lymphoid hemopoietic and related tissue;
  - 4189640 Neoplasm of hematopoietic cell type;
  - 432571 Malignant lymphoma;
  - 317510 Leukemia;
  - 437233 Multiple myeloma.

  Plus MEASUREMENT (with G-M) of the descendants of 36769180 Metastasis and 36768587 Spread to lymph node (Cancer Modifier).
- **Alternatives.**
  - 438112 is included because item 21 (cancer type) lists the D00-D49 codes (in situ, benign, uncertain behaviour), which map under it, for example D36.9 to 435506 and D48.9 to 432582.
  - The Cancer Modifier branch is added because ICD-10-CM C77-C79 (listed in item 21) map to Measurement-domain Cancer Modifier concepts: C79.9 to 36769180, C77 to 36768587, C78 to 35225597 Metastasis to viscera. That makes the branch necessary (E7).
  - 4212328 Neoplasm affecting hematopoietic structure is not removed, because it contains solid tumours of the spleen (193418) and the thymus (438368).
- **Basis.** E1, E7, A6, A9; data dictionary items 20-23.
- **Main risk.** Haematological neoplasms coded under 443392 outside the removed hierarchies are counted.
- **Confidence.** Medium.

### s3_37 Chronic kidney disease (item 19)
- **Representation.** T-COM, descendants of 46271022 Chronic kidney disease.
- **Basis.** E1.
- **Main risk.** The ETL uses a generic 'Renal impairment' concept.
- **Confidence.** Medium-high.

### s3_38 Congestive heart failure (item 11)
- **Representation.** T-COM, descendants of 316139 Heart failure, which include 319835 Congestive heart failure.
- **Alternatives.** 316139 rather than 319835: the ETL may use either, and the Charlson item means heart failure.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_39 Chronic lung disease (item 15)
- **Representation.** T-COM with the descendants of 4186898 Chronic lung disease, plus 4063381 Chronic disease of respiratory system (exact; its other descendants are not lung diseases).
- **Basis.** E1, E7.
- **Main risk.** The ETL maps to COPD or asthma; both are under 4186898, as verified for COPD.
- **Confidence.** Medium.

### s3_40 Cerebrovascular disease (item 13)
- **Representation.** T-COM, descendants of 381591 Cerebrovascular disease.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_41 Peripheral vascular disease (item 12)
- **Representation.** T-COM, descendants of 321052 Peripheral vascular disease and 3654996 Peripheral arterial disease.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_42 Dementia (item 14)
- **Representation.** T-COM, descendants of 4182210 Dementia.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_43 Liver disease (item 25 = 1 or 2)
- **Representation.** T-COM, descendants of 194984 Disease of liver and 4148231 Hereditary hemochromatosis.
- **Alternatives.** Item 26 (liver disease type) lists K70-K77, B15-B19 (viral hepatitis, under 194984), P78.81 (which maps to 4064161 Cirrhosis) and E83.110 (which maps to 4148231, outside 194984). 4148231 is added so that item 26 is fully covered (E7).
- **Basis.** E1, A6.
- **Main risk.** Low.
- **Confidence.** High.

### s3_44 Myocardial infarction (item 10)
- **Representation.** T-COM, descendants of 4329847 Myocardial infarction, which include 314666 Old myocardial infarction.
- **Basis.** E1, E4.
- **Main risk.** Low.
- **Confidence.** High.

### s3_45 Lymphoma (item 22)
- **Representation.** T-COM, descendants of 432571 Malignant lymphoma.
- **Main risk.** A cancer type C81-C85 recorded for a solid-neoplasm patient would also count here.
- **Basis.** E1.
- **Confidence.** High.

### s3_46 Leukaemia (item 23)
- **Representation.** T-COM, descendants of 317510 Leukemia.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_47 Collagenopathy (item 17)
- **Representation.** T-COM with the descendants of 255334 Collagen disease, plus 253549 Disorder of connective tissue (exact; its descendants are too broad).
- **Alternatives.** Rheumatic disease or SLE ancestors were rejected (E7).
- **Basis.** E1, E7.
- **Main risk.** The ETL's choice for 'collagenopathy' (for example 'Systemic connective tissue disorder') is outside the set.
- **Confidence.** Medium-low.

### s3_48 Peptic ulcer (item 16)
- **Representation.** T-COM, descendants of 4027663 Peptic ulcer.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_49 AIDS (item 24)
- **Representation.** T-COM with the descendants of 4267414 AIDS, plus 439727 Human immunodeficiency virus infection (exact; an ETL may map 'AIDS' to it).
- **Alternatives.** HIV descendants are not included (E7).
- **Basis.** E1, E7.
- **Main risk.** Low.
- **Confidence.** Medium-high.

### s3_50 Hemiplegia (item 18)
- **Representation.** T-COM, descendants of 374022 Hemiplegia.
- **Basis.** E1.
- **Main risk.** The ETL maps to Hemiparesis, which is not under 374022.
- **Confidence.** Medium-high.

## Severity

### s3_54 to s3_57 qSOFA 0, 1, 2, 3 (item 58)
- **Representation.** value_as_number of MEASUREMENT or OBSERVATION with 1616732 Quick SOFA score SOFA.quick (LOINC 96791-9, preference 1) or 506600 qSOFA - quick Sequential Organ Failure Assessment (SNOMED, preference 2). One value per person, chosen by preference, then the record nearest to index_date, then the larger value. Each row requires value = 0, 1, 2 or 3.
- **Alternatives.** Deriving from altered mental status, respiratory rate and systolic pressure was rejected (E6, E11). 506601 maps to 506600 (E2).
- **Basis.** A4(c), A6, E11.
- **Main risk.** qSOFA = 0 stored as no record, or not loaded at all.
- **Confidence.** Medium-high.

## Previous risk factors for MDRO

### s3_59 Hospital admission < 12 months (item 60)
- **Representation.** T-RF without DEVICE.
  - cs: the descendants of 8715 Hospital admission and 4205408 Inpatient stay, plus 3019044 History of Hospitalization (LOINC, exact; it is a question, so G-O excludes 'No' answers).
  - History windows: 1340204, 1340218 (within 1 year), 1340220 (2 months), 1340222 (3 months), 1340226 (6 months).
  - No date restriction on event rows.
- **Alternatives.** Previous inpatient VISIT_OCCURRENCE rows were rejected: the item has no date, and an ETL would have to invent one (E6, E7). 4138933 ICU admission is not under 8715.
- **Basis.** E1, E4, A7.
- **Main risk.** Items 60 and 61 cannot be separated when both are stored as the same undated concept. Here that only matters for s3_62.
- **Confidence.** Medium.

### s3_60 Antibiotics < 3 months (item 89 filled)
- **Representation.** DRUG_EXPOSURE where drug_concept_id or drug_source_concept_id is a descendant of 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (ATC J, a classification concept; descendants include RxNorm through CONCEPT_ANCESTOR). The record must start no later than index_date + 365, and must be dated before index_date or (if the drug table uses visit links) not linked to an index-episode visit. History rows (1340204-1340226) with a value under ATC J and dated no later than index_date + 365 also count.
- **Alternatives.**
  - The 3-month window is not applied (E11, row definition).
  - The empirical antibiotic of the ED (item 92, also ATC J) is separated from previous antibiotics by date or visit link (E10).
  - drug_type_concept_id was rejected as a separator (E7).
  - drug_source_concept_id is accepted because ATC codes are not standard (E2).
- **Basis.** E2, E10, E11, A3, A4(e).
- **Main risk.** Previous antibiotics dated on or after index_date, in a table without visit links, are lost.
- **Confidence.** Medium.

### s3_61 Infection < 12 months (item 75 filled)
- **Representation.** CONDITION_OCCURRENCE and OBSERVATION (with G-O) with the concept in cs. A record counts when it is dated before index_date, or when its table uses visit links and the record is not linked to an index-episode visit. History rows (1340204-1340226) with the value in cs also count, with no date restriction.

  cs is the union of:
  - the descendants of 4175297 Lower respiratory tract infection, 255848 Pneumonia, 4181583 Upper respiratory infection, 4044878 Infection of ear, 81902 Urinary tract infectious disease (which contains the upper and lower UTI concepts), 4028062 Infectious disease of abdomen, 3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis, 201093, 4320030, 43021283 Infection associated with vascular device, 4181811 Infection of vascular catheter, 42537216, 42537043, 4149606, 72410 Infection of bone, 141663 Osteomyelitis, 4262590 Infective arthritis, 4308690 Prosthetic joint infection, 4028265 Infectious disease of cardiovascular system, 4119460 Infective endocarditis, 4129391 Female genital tract infection, 4193988 Genital infection, 4102318 Puerperal sepsis, 4021397 Chorioamnionitis, 4028070 Infectious disease of central nervous system and 4328373 Pyrexia of unknown origin;
  - exact 4170143 Respiratory tract infection, 4258835 Infection associated with catheter, 432250 Infectious disease, 44790687 Infection - uncertain origin and 4327875 Infection of uncertain etiology;

  minus the descendants of 194984 Disease of liver (viral hepatitis comes from item 26) and of 439727 and 4267414 (HIV/AIDS).
- **Alternatives.** No date window (row definition, E11). The previous-infection culture alone (items 76-78) does not count, because item 75 is required.
- **Basis.** E1, E4, E10, E11, A3, A9.
- **Main risk.** Previous infections dated on or after index_date without visit links are lost. Episode infections linked to a pre-index visit would be counted.
- **Confidence.** Medium.

### s3_62 Hospital admission < last month (item 61)
- **Representation.** The cs of s3_59.
  - Event rows (CONDITION, OBSERVATION with G-O, PROCEDURE) count only when dated from index_date - 31 to index_date - 1.
  - History rows count with 1340216 (within 1 month), 1340217 (1 week), 1340221 (2 weeks) or 1340223 (3 weeks).
- **Alternatives.** The date window is used only to separate item 61 from item 60, which shares the concept (A7).
- **Basis.** A7, E4, E11.
- **Main risk.** An ETL that stores item 61 as an undated (index-dated) 'Hospital admission' row: the row then finds nothing.
- **Confidence.** Low.

### s3_63 Venous catheter (item 68)
- **Representation.** T-RF, descendants of 4124377 Venous catheter, 4179206 Central venous catheter, 4121349 Vascular catheter, 4008499 Implantable venous catheter and 4214115 Catheterization of vein. History: 1340204-1340226.
- **Basis.** E1, CDM DEVICE_EXPOSURE.
- **Main risk.** The ETL uses a generic 'Catheter' concept (which belongs to s3_64).
- **Confidence.** Medium.

### s3_64 Other indwelling devices (item 73)
- **Representation.** T-RF, exact 4169265 Device, 4223622 Implant, 4205702 Prosthesis, 4060422 Catheter and 4033677 Prosthetic implant.
- **Alternatives.** Exact concepts, because their descendants are the specific devices of items 68-72 (A9).
- **Basis.** A9, E7.
- **Main risk.** The ETL maps item 73 to a specific device concept, or uses these generic concepts for items 68-72.
- **Confidence.** Low.

### s3_65 Ambulatory invasive procedures < last month (item 65)
- **Representation.** T-RF without DEVICE, exact 4155973 Outpatient procedure and 4004517 Ambulatory surgery. History: 1340204 and 1340216-1340226.
- **Basis.** E1, A7, A9.
- **Main risk.** The ETL's concept choice (for example 'Invasive procedure') is outside the set.
- **Confidence.** Low.

### s3_66 MDRO infection < 12 months (item 79 = Yes, item 74 before index_date)
- **Representation.** A person counts in any of these cases, all dated strictly before index_date:
  - a CONDITION or OBSERVATION (with G-O) row under 37016308 Infection caused by multi drug resistant bacteria;
  - a history row (1340204-1340226) whose value is under 37016308 (759832 'History of infection caused by multidrug-resistant organism' maps to 1340204 plus 37016308);
  - an MDRO marker row (the MCS of isolates.sql) that is not linked, in one or two LNK hops, to a carrier (colonisation) row: descendants of 4280828 Carrier of infectious organism or 4084877 Carrier state, disease not expressed. Carrier rows are never markers.
- **Alternatives.** The episode's blood and other cultures are removed by the strict date (row definition, E11). Colonisation MDRO (item 86) is removed through the links (E8), not by date.
- **Basis.** E8, E11, A10.
- **Main risk.** Colonisation MDRO markers with no link to a carrier row are counted. Item 79 stored only as a flag with no MDRO concept is missed.
- **Confidence.** Low.

### s3_67 Urinary catheter (item 69)
- **Representation.** T-RF with the descendants of 4070667 Urinary catheter, 4035421 Indwelling urinary catheter and 4250000 Urethral catheterization, plus 4222407 Urinary catheterization status (exact, observable entity, read with G-O).
- **Basis.** E1, E3.
- **Main risk.** Low.
- **Confidence.** Medium-high.

### s3_68 Prosthetic surgery < 12 months (item 64)
- **Representation.** T-RF without DEVICE, with the descendants of 1242869 Prosthetic arthroplasty of joint, plus 37204304 Implantation procedure (exact). History: 1340204 and 1340216-1340226.
- **Alternatives.** 40481840 Arthroplasty was rejected, because it includes non-prosthetic arthroplasty (E7).
- **Basis.** E1, A7.
- **Main risk.** The ETL's concept choice (for example a generic 'Prosthesis procedure') is outside the set.
- **Confidence.** Low.

### s3_69 Colonisation < 12 months (item 85 filled)
- **Representation.** An OBSERVATION with a carrier concept (descendants of 4280828 and 4084877) counts when any of these holds:
  - its value is any SNOMED Organism concept;
  - the concept is an organism-specific carrier (anything other than 4280828 or 4084877, for example 4160859 MRSA carrier, 4160574 VRE carrier, 35621751 ESBL carrier);
  - it is linked (LNK) to a row carrying an organism.

  History rows whose value is an organism-specific carrier also count. No date restriction (row definition).
- **Alternatives.** Colonisation cultures with no carrier row cannot be told apart from previous-infection cultures, so they are rejected (E7, E8).
- **Basis.** E3, E8, E11.
- **Main risk.** An ETL that represents colonisation only as a culture plus organism.
- **Confidence.** Low.

### s3_70 Non-prosthetic surgery < 12 months (item 63)
- **Representation.** T-RF without DEVICE, exact 4301351 Surgical procedure and 4121697 Surgery. History: 1340204 and 1340216-1340226.
- **Alternatives.** Exact concepts, because the descendants of 4301351 include the procedures of other items (NG tube, VP shunt, catheterisation) (A9).
- **Basis.** A9.
- **Main risk.** The ETL maps item 63 to a specific procedure.
- **Confidence.** Medium-low.

### s3_71 ICU admission < 12 months (item 62)
- **Representation.** T-RF without DEVICE, with the descendants of 4138933 Admission to intensive care unit. History: 1340204 and 1340216-1340226. Also any non-history OBSERVATION whose value is 45877945 (LOINC answer) or a 4138933 descendant, for example 3019044 History of Hospitalization = ICU admission.
- **Basis.** E1, E3, A7.
- **Main risk.** Low to medium.
- **Confidence.** Medium.

### s3_72 Colonisation in the 0-365 days before index_date (item 81)
- **Representation.** Carrier OBSERVATION rows (descendants of 4280828, 4084877), with any value, dated from index_date - 365 to index_date inclusive. History rows whose value is a carrier concept, with the same window.
- **Alternatives.** Item 86 (MDRO) is not used (row definition). The window follows the row definition literally (E11).
- **Basis.** E11.
- **Main risk.** The ETL dates the carrier row at index_date rather than item 81: the window still includes index_date, so the patient counts. If the date is missing, the row is lost (E6).
- **Confidence.** Medium-low.

### s3_73 Prosthetic cardiac valve (item 72)
- **Representation.** T-RF with the descendants of 4102679 Cardiac valve prosthesis, 4145884 Prosthetic replacement of heart valve and 4145119 Heart valve replacement, plus 42538119 Transplanted heart valve present (exact).
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** Medium-high.

### s3_74 Permanent haemodialysis (item 66)
- **Representation.** T-RF with the descendants of 4120120 Hemodialysis and 40480136 Dependence on hemodialysis, plus exact 4019967 Dependence on renal dialysis, 4146536 Renal dialysis and 4032243 Dialysis procedure. The generic dialysis concepts are exact so that peritoneal dialysis is excluded.
- **Basis.** E1, A9.
- **Main risk.** Low.
- **Confidence.** Medium-high.

### s3_75 Peritoneal dialysis (item 67)
- **Representation.** T-RF, descendants of 4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis, 4021976 Chronic peritoneal dialysis and 4080169 Continuous ambulatory peritoneal dialysis.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_76 Nasogastric tube (item 70)
- **Representation.** T-RF, descendants of 4063122 Nasogastric tube, 45772272 Nasogastric feeding tube and 4227418 Insertion of nasogastric tube.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_77 Ventriculoperitoneal shunt (item 71)
- **Representation.** T-RF, descendants of 4107114 Ventriculoperitoneal shunt (device) and 4188466 Ventriculoperitoneal shunt (procedure).
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

## Site of infection (T-SITE)

### s3_79 Urinary (item 45 = 4)
- **Representation.** Descendants of 81902 Urinary tract infectious disease (pyelonephritis, cystitis, upper and lower UTI).
- **Basis.** E1.
- **Confidence.** High.

### s3_80 Pulmonary (item 45 = 1)
- **Representation.** Descendants of 4175297 Lower respiratory tract infection and 255848 Pneumonia, plus 4170143 Respiratory tract infection (exact; its descendants include upper respiratory infections, which belong to ENT).
- **Basis.** E1, A9.
- **Confidence.** High.

### s3_81 Unknown (item 45 = 12)
- **Representation.** Exact 432250 Infectious disease, 44790687 Infection - uncertain origin and 4327875 Infection of uncertain etiology.
- **Alternatives.** Exact concepts, because the descendants of 432250 are every infection (A9).
- **Main risk.** The ETL leaves the item unmapped (concept 0); then the row finds nothing (E6).
- **Basis.** A9, E6.
- **Confidence.** Medium-low.

### s3_82 Intra-abdominal (item 45 = 2)
- **Representation.** Descendants of 4028062 Infectious disease of abdomen, minus the descendants of 194984 Disease of liver, 3655135, 195856, 192956 (biliary) and 81902 (urinary).
- **Basis.** E1, A9.
- **Main risk.** Liver abscess is removed with liver disease.
- **Confidence.** Medium.

### s3_83 Biliary (item 45 = 3)
- **Representation.** Descendants of 3655135 Infection of biliary tract, 195856 Cholangitis and 192956 Cholecystitis.
- **Basis.** E1.
- **Main risk.** Non-infectious cholecystitis concepts are counted.
- **Confidence.** High.

### s3_84 Skin and soft tissue (item 45 = 6)
- **Representation.** Descendants of 201093 Infection of skin and/or subcutaneous tissue and 4320030 Soft tissue infection (4029043 Infection of skin is under 201093).
- **Basis.** E1.
- **Confidence.** High.

### s3_85 Venous catheter (item 45 = 8)
- **Representation.** Descendants of 43021283 Infection associated with vascular device, 4181811 Infection of vascular catheter, 42537216 Catheter related bloodstream infection, 42537043 CLABSI and 4149606 Infection of intravenous catheter, plus 4258835 Infection associated with catheter (exact; its descendants include urinary-catheter infections).
- **Basis.** E1, A9.
- **Confidence.** Medium.

### s3_86 Ear, nose and throat (item 45 = 9)
- **Representation.** Descendants of 4181583 Upper respiratory infection and 4044878 Infection of ear.
- **Basis.** E1.
- **Confidence.** Medium-high.

### s3_87 Cardiovascular (item 45 = 5)
- **Representation.** Descendants of 4028265 Infectious disease of cardiovascular system and 4119460 Infective endocarditis, minus the descendants of the s3_85 ancestors.
- **Basis.** E1, A9.
- **Confidence.** Medium-high.

### s3_88 Osteoarticular (item 45 = 10)
- **Representation.** Descendants of 72410 Infection of bone, 141663 Osteomyelitis, 4262590 Infective arthritis and 4308690 Prosthetic joint infection.
- **Basis.** E1.
- **Confidence.** High.

### s3_89 Central nervous system (item 45 = 7)
- **Representation.** Descendants of 4028070 Infectious disease of central nervous system.
- **Basis.** E1.
- **Confidence.** High.

### s3_90 Obstetrics-gynaecological (item 45 = 11)
- **Representation.** Descendants of 4129391 Female genital tract infection, 4193988 Genital infection, 4102318 Puerperal sepsis and 4021397 Chorioamnionitis, minus the descendants of 4207302 Male genital infection.
- **Alternatives.** Male genital infections are excluded, because the answer is obstetric-gynaecological (E11).
- **Basis.** E1, E11.
- **Confidence.** Medium.
