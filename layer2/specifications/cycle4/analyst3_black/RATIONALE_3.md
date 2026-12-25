# RATIONALE, part 3 of 3: rows s3_59 to s3_90

Terms (D, exact, guard, index date, link graph) are defined at the top of RATIONALE_1.md.

## Device and procedure rows (shared pattern)

Applies to s3_59, s3_62, s3_63, s3_64, s3_65, s3_67, s3_68, s3_70, s3_71 and s3_73 to s3_77.

- **Representation:** the item may be stored as a domain event, as a flagged observation, or as a history record (E4). So a person counts if any of these holds:
  - a PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE or CONDITION_OCCURRENCE has its concept in the set;
  - an OBSERVATION has observation_concept_id in the set, with the guard;
  - an OBSERVATION has observation_concept_id in D(1340204 History of event) and value_as_concept_id in the set, with the guard.
- **Why the history branch includes insertion procedures:** in this vocabulary, SNOMED "<device> in situ" findings and ICD-10 "Presence of …" codes map to 1340204 with a "Maps to value" that is often an insertion procedure, not the device. The sets therefore include those procedures.
- **Source concepts (E2):** from batch 4 onwards, the non-standard source concepts are also accepted in observation_source_concept_id and condition_source_concept_id.
- **Time window:** none, unless the entry gives one. A Yes/No CRF answer usually carries the ED date, so dates cannot separate states from events.
- **Alternatives rejected:** text matching (E1); free-text device names (E1).
- **Basis:** E1, E2, E3, E4, E5, E7, E11.

### s3_59 Hospital admission < last 12 months
- **Concept set:** D of 8715 Hospital admission, 4205408 Inpatient stay and 3019044 History of Hospitalization (LOINC).
- **Descendants:** yes.
- **History attributes:** D(1340204), minus D(1340216 History of event within 1 month). Records with the 1-month attribute belong to s3_62.
- **Value constraints:** guard.
- **Time window:** none on direct records.
- **Alternatives:**
  - Counting previous inpatient VISIT_OCCURRENCE rows: rejected. Visits in this instance hold the ED episode, and rebuilding history from visits is ETL-dependent (E8).
  - ICU: 4138933 is not a descendant of the set, so no exclusion was needed.
- **Main risk:** the item is stored only as a Yes answer on an unmapped question.
- **Confidence:** medium.

### s3_60 Antibiotics < last 3 months
- **Representation:** a DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id in D(21602795 ATC J ANTIINFECTIVES FOR SYSTEMIC USE). Or a history OBSERVATION (D(1340204)) with an ATC J value.
- **Concept set:** D(21602795). CONCEPT_ANCESTOR links ATC classes to RxNorm drugs.
- **Descendants:** yes.
- **Value constraints:** guard on the history branch.
- **Time window:** start date at most index + 365 days, as the row definition says; there is no lower limit. Records on the index date itself are taken to be the empirical ED antibiotic (item 92) and are not counted, with one exception: they count when they are not linked to a visit and the instance links some drug records to visits.
- **Alternatives:**
  - Re-checking the 3-month window: rejected, because the definition says not to.
  - Separating the two forms by drug_type_concept_id: rejected, because it is ETL-dependent.
- **Basis:** E1, E2, E8, E11.
- **Main risk:** a previous course that starts on the ED day is lost, or an empirical antibiotic dated after the ED day is counted.
- **Confidence:** medium-low.

### s3_61 Infection < last 12 months
- **Representation:** a history OBSERVATION (D(1340204)) with an infection value, any date. Or a CONDITION_OCCURRENCE dated before the index date. Or an observation concept dated before the index date, with the guard.
- **Concept set (INF):** D of:
  - 432250 Infectious disease
  - 4170143 Respiratory tract infection
  - 255848 Pneumonia
  - 81902 Urinary tract infectious disease
  - 4028062 Infectious disease of abdomen
  - 3655135 Infection of biliary tract
  - 195856 Cholangitis
  - 192956 Cholecystitis
  - 201093 Infection of skin and/or subcutaneous tissue
  - 4320030 Soft tissue infection
  - 435613 Cellulitis
  - 4258835 Infection associated with catheter
  - 42537216 Catheter related bloodstream infection
  - 72410 Infection of bone
  - 141663 Osteomyelitis
  - 4262590 Infective arthritis
  - 4028265 Infectious disease of cardiovascular system
  - 4119460 Infective endocarditis
  - 4193988 Genital infection
  - 4129391 Female genital tract infection
  - 4200518 Infection of uterus
  - 4028070 Infectious disease of central nervous system
  - 4207307 Infective meningitis
  - 4044878 Infection of ear
  - 4283893 Sinusitis
  - 4226263 Pharyngitis
  - 4328373 Pyrexia of unknown origin

  Minus D of 439727 HIV infection, 4291005 Viral hepatitis, 4280828 Carrier of infectious organism and 1243997 Asymptomatic carrier.
- **Descendants:** yes. **Value constraints:** guard.
- **Time window:** the definition applies no window. The "before the index date" condition only separates this form from the ED site of infection (s3_79 to s3_90), which uses the same concepts.
- **Alternatives:** a culture-based previous infection with no syndrome: rejected, because item 75 must be filled in (E6).
- **Main risk:** previous infections dated on the ED day are lost.
- **Confidence:** medium.

### s3_62 Hospital admission < last month
- **Concept set:** as s3_59.
- **History attributes:** D(1340216 History of event within 1 month).
- **Value constraints:** guard.
- **Time window:** direct records only if dated from index − 31 to index − 1.
- **Alternatives:** generic 1340204 history: rejected here, because it cannot be told apart from s3_59.
- **Main risk:** the ETL may have used generic 1340204 for both items, so this row undercounts.
- **Confidence:** low.

### s3_63 Venous catheter (revised in batch 4)
- **Concept set:**
  - D(4124377 Venous catheter); D(4214115 Catheterization of vein); exact 4121349 Vascular catheter (its descendants include arterial lines).
  - Source concepts: 4231223 and 3556123 Tunnelled central venous catheter in situ; 4234785 and 3556122 Non-tunnelled CVC in situ; 3558697 Intravenous catheter in situ.
- **Descendants:** yes, except 4121349.
- **Value constraints:** guard.
- **Main risk:** a peripheral IV cannula placed in the ED and recorded as a procedure is counted.
- **Confidence:** medium.

### s3_64 Other indwelling devices (revised in batch 4)
- **Concept set:**
  - Exact device concepts: 4060422 Catheter, 4223622 Implant, 4205702 Prosthesis, 4139147 Drain, 4280677 Stent.
  - History value: also exact 37204303 Insertion procedure ("Device in situ" maps to 1340204 + 37204303).
  - Source concepts: 4265443 Device in situ; 45766277 Cardiac implant in situ; 35225431 and 45581095 Z97.8 Presence of other specified devices; 45756555 Z97 Presence of other devices; 35225425 Z96.9; 45542502 and 1576301 Z96.8.
- **Descendants:** no. Generic parents would pull in every specific device of the other rows.
- **Value constraints:** guard.
- **Alternatives:** 437758 Dependence on enabling machine or device was removed in batch 4 because it is not an indwelling device.
- **Main risk:** the ETL may have coded a specific device, such as a pacemaker, as its own concept, which is not counted.
- **Confidence:** low.

### s3_65 Ambulatory invasive procedures < last month
- **Concept set:** exact 4155973 Outpatient procedure, 4004517 Ambulatory surgery, 4179713 Endoscopic procedure and 4313889 Endoscopy.
- **Descendants:** no. The descendants are specific procedures that also appear in other rows.
- **Value constraints:** guard.
- **Time window:** none. No other item uses these concepts.
- **Main risk:** coding as a specific procedure.
- **Confidence:** low.

### s3_66 MDRO infection < last 12 months
- **Representation:** a person counts if either of these holds:
  - An MDRO-positive record (OBSERVATION, MEASUREMENT or CONDITION) is linked within two steps of the link graph to a previous-infection record dated before the index date (E8). The first step may not go through a visit.
  - A condition or observation in the MDRO-infection set is dated before the index date. Observations need the guard; a history observation with such a value also counts.
- **Concept set:**
  - MDRO attributes: D of 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism, 21491103 MDR gram negative organism identifier, 1988251 MDR gram-negative classification, 36304673 Known bacterial drug resistant infection, 37016308 Infection caused by multi drug resistant bacteria and 4249827 Infection caused by antimicrobial resistant bacteria.
  - MDRO values: 36307673, 1621092, 37017134, 45770553.
  - MDRO-infection set: D of 37016308, 4249827, 761972, 40486500, 4328822, 4141201 and 36304673.
  - Previous-infection context: INF of s3_61.
- **Descendants:** yes.
- **Value constraints:** NEG excluded.
- **Time window:** strictly before the index date, as the definition requires.
- **Alternatives:** linking the MDRO flag to infections by matching dates: rejected (E8).
- **Main risk:** an MDRO flag that is not linked to anything is lost.
- **Confidence:** low.

### s3_67 Urinary catheter (revised in batch 4)
- **Concept set:**
  - D(4070667 Urinary catheter); D(36715149 Introduction of urinary catheter), which includes the suprapubic catheter; exact 4222407 Urinary catheterization status.
  - Source concepts: 4208026 and 3564680 Urinary catheter in situ; 3555913 and 4234631 Suprapubic urinary catheter in situ.
- **Descendants:** yes.
- **Value constraints:** guard.
- **Main risk:** in-and-out catheterisation in the ED is recorded as a procedure and counted.
- **Confidence:** medium.

### s3_68 Prosthetic surgery < last 12 months (revised in batch 4)
- **Concept set:** D(1242869 Prosthetic arthroplasty of joint); exact 37204304 Implantation procedure ("Implantation of prosthetic device" maps to it), 40481840 Arthroplasty and 4033677 Prosthetic implant.
- **Exclusion:** records whose source concept is one of the s3_64 device-presence codes. These also map to 1340204 + 37204304.
- **Descendants:** yes for 1242869; exact for the others.
- **Value constraints:** guard.
- **Time window:** none. The 12 months is the item's own frame.
- **Main risk:** prosthetic surgery coded with a specific organ concept outside this set.
- **Confidence:** low.

### s3_69 Colonisation < last 12 months
- **Representation:** a person counts if any of these holds:
  - a carrier OBSERVATION with value_as_concept_id an organism;
  - an organism-specific carrier concept, as observation (with the guard) or condition;
  - an organism record (a MEASUREMENT value or an OBSERVATION concept) linked within two steps to a carrier record (E8).
- **Concept set:**
  - Carrier: D of 4280828 Carrier of infectious organism, 1243997 Asymptomatic carrier of infectious organism, 36684426 Colonization of lower respiratory tract and 37157406 Colonization of device; exact 4084877 Carrier state, disease not expressed.
  - Organism-specific carriers: strict descendants of 4280828 and 1243997.
  - Organisms: as in isolates.sql.
- **Descendants:** yes.
- **Value constraints:** guard.
- **Time window:** none (definition).
- **Alternatives:** treating any culture before the index date as colonisation: rejected (it cannot be told apart from previous infection).
- **Main risk:** colonising organisms stored without a carrier context, or without a link to one.
- **Confidence:** low-medium.

### s3_70 Non-prosthetic surgery < last 12 months
- **Concept set:** exact 4301351 Surgical procedure. "History of surgery" maps to 1340204 + 4301351.
- **Descendants:** no. They include prosthetic, ambulatory, catheter and shunt procedures of other rows.
- **Value constraints:** guard.
- **Main risk:** a specific surgical procedure is not counted.
- **Confidence:** medium-low.

### s3_71 ICU admission < last 12 months
- **Concept set:** D(4138933 Admission to intensive care unit).
- **Descendants:** yes.
- **Value constraints:** guard.
- **Main risk:** ICU stays stored as a visit type (32037 Intensive Care) are not read.
- **Confidence:** medium.

### s3_72 MDRO colonisation < last 12 months
- **Representation:** any colonisation record: a carrier observation or condition, or an organism record linked to one (as in s3_69).
- **Concept set:** as s3_69.
- **Descendants:** yes.
- **Value constraints:** none beyond membership.
- **Time window:** record date from index − 365 to index, both limits included. Per the definition, the MDRO item is not used.
- **Main risk:** colonisation dated at the ED date by the ETL is counted even when the real date was earlier.
- **Confidence:** low-medium.

### s3_73 Prosthetic cardiac valve
- **Concept set:**
  - D of 4102679 Cardiac valve prosthesis, 4145119 Heart valve replacement, 764010 Porcine cardiac valve replacement (not under 4145119) and 42538119 Transplanted heart valve present (Z95.2 maps to it).
  - Source concepts: 35225415 and 45542495 Presence of prosthetic heart valve; 3558892 Tissue prosthetic heart valve in situ; 3558910 Prosthetic replacement metal mitral valve in situ; 762030 and 764969 History of … valve replacement.
- **Descendants:** yes.
- **Value constraints:** guard.
- **Main risk:** valve repair, which is not replacement, is not counted.
- **Confidence:** medium-high.

### s3_74 Permanent haemodialysis
- **Concept set:**
  - D(4120120 Hemodialysis) and D(40480136 Dependence on hemodialysis).
  - Exact 4019967 Dependence on renal dialysis (Z99.2 maps to it), 4146536 Renal dialysis and 4032243 Dialysis procedure. These are exact because their descendants include peritoneal dialysis.
  - Source concepts: 761997 History of hemodialysis; 35225436 and 45581097 Z99.2.
- **Value constraints:** guard.
- **Main risk:** peritoneal dialysis patients coded with the generic 4019967 are counted here.
- **Confidence:** medium.

### s3_75 Peritoneal dialysis
- **Concept set:**
  - D of 4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis, 4080169 Continuous ambulatory peritoneal dialysis and 37156340 Insertion of peritoneal dialysis catheter.
  - Source concepts: 600783 History of peritoneal dialysis; 4204620 and 3556124 Peritoneal dialysis catheter in situ; 3567425 Temporary PD catheter in situ.
- **Descendants:** yes.
- **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** medium-high.

### s3_76 Nasogastric tube
- **Concept set:**
  - D(4063122 Nasogastric tube); D(4227418 Insertion of nasogastric tube); exact 3657523 Recently performed insertion of nasogastric tube.
  - Source concept: 3558950 Nasogastric tube in situ (maps to 1340204 + 4227418).
- **Descendants:** yes.
- **Value constraints:** guard.
- **Main risk:** an NG tube inserted in the ED and recorded as a procedure is counted.
- **Confidence:** medium.

### s3_77 Ventriculoperitoneal shunt
- **Concept set:**
  - D(4107114 Ventriculoperitoneal shunt, device); D(4188466 Ventriculoperitoneal shunt, procedure).
  - History value only, exact: 40492327 Drainage of cerebrospinal fluid (target of Z98.2 and of CSF drainage device in situ) and 4003037 Creation of cerebrospinal fluid shunt (target of Hydrocephalic shunt catheter in situ).
  - Source concepts: 3586481 Ventriculoperitoneal shunt catheter in situ (no standard map); 3558896; 42537737; 35225434 and 45605183 Z98.2.
- **Descendants:** yes for the device and procedure; exact for the history values.
- **Value constraints:** guard.
- **Main risk:** external ventricular drains are counted through the generic CSF values.
- **Confidence:** medium.

## Site-of-infection rows s3_79 to s3_90 (shared pattern)
- **Representation:** a person counts if either holds:
  - a CONDITION_OCCURRENCE.condition_concept_id in the site set;
  - an OBSERVATION whose observation_concept_id is in the set, or whose value_as_concept_id is in the set (E3, for a "site of infection" question). In both cases the guard applies, and the observation_concept_id must not be a history attribute (E4).
- **Time window:** record date on or after the index date. This separates item 45 from the previous-infection form (s3_61), which uses the same concepts with earlier dates. There is no upper limit, because the instance holds no outcome items.
- **Global exclusions:** D of 439727 HIV infection, 4267414 AIDS, 4291005 Viral hepatitis, 4280828 Carrier of infectious organism and 1243997 Asymptomatic carrier. These are comorbidity or colonisation items.
- **Overlaps:** cut with explicit exclusions so that a concept falls in one site.
- **One site per patient:** not enforced. A patient with records in two sites counts in both.
- **Alternatives rejected:**
  - Inferring the site from the culture specimen (E6).
  - Unknown as "no site record" (E6: an unrecorded attribute stays unknown).
- **Basis:** E1, E3, E4, E5, E6, E11.

### s3_79 Urinary
- **Concept set:** D(81902 Urinary tract infectious disease) and D(4311853 Upper urinary tract infection).
- **Main risk:** prostatitis coded under genital infection is not counted.
- **Confidence:** high.

### s3_80 Pulmonary
- **Concept set:** D(4175297 Lower respiratory tract infection), D(255848 Pneumonia), and exact 4170143 Respiratory tract infection. 4170143 is exact because its descendants include upper respiratory infection, which is ENT.
- **Main risk:** pleural empyema is not counted.
- **Confidence:** high.

### s3_81 Unknown
- **Concept set:** exact 432250 Infectious disease, plus D(4328373 Pyrexia of unknown origin).
- **Main risk:** the ETL may have coded "unknown" as an unmapped value (concept 0), which this row cannot see.
- **Confidence:** low.

### s3_82 Intra-abdominal
- **Concept set:** D(4028062 Infectious disease of abdomen) and D(196152 Peritonitis), minus D of:
  - urinary: 81902, 4311853 (pyelonephritis is under 4028062);
  - biliary: 3655135, 195856, 192956;
  - genital: 4129391, 4193988, 4200518, 4021397, 45768620.
- **Main risk:** non-infective peritonitis is counted.
- **Confidence:** medium.

### s3_83 Biliary
- **Concept set:** D of 3655135 Infection of biliary tract, 195856 Cholangitis and 192956 Cholecystitis.
- **Main risk:** non-infective cholecystitis is counted.
- **Confidence:** high.

### s3_84 Skin and soft tissue
- **Concept set:** D of 201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection and 435613 Cellulitis, minus D(4258835 Infection associated with catheter). Catheter exit-site infections belong to s3_85.
- **Main risk:** diabetic foot osteomyelitis is counted in both this row and s3_88.
- **Confidence:** high.

### s3_85 Venous catheter
- **Concept set:**
  - D of 4258835 Infection associated with catheter, 42537216 Catheter related bloodstream infection, 42537043 CLABSI and 1077006 Localized infection associated with CVC.
  - Minus D of:
    - 81902 Urinary tract infectious disease and 196152 Peritonitis;
    - the peritoneal-dialysis catheter infections: 43021985, 4330222, 4128368, 4126450, 46271136, 763528, 765865;
    - the urinary and nephrostomy catheter infections: 4159655, 43021343, 43021260, 45763849, 37169696.
- **Main risk:** a generic "infection associated with catheter" from a non-venous device is counted.
- **Confidence:** medium.

### s3_86 Ear, nose and throat
- **Concept set:** D of 4181583 Upper respiratory infection, 4044878 Infection of ear, 372328 Otitis media, 4283893 Sinusitis and 4226263 Pharyngitis.
- **Main risk:** non-infective sinusitis or pharyngitis is counted.
- **Confidence:** high.

### s3_87 Cardiovascular
- **Concept set:** D of 4028265 Infectious disease of cardiovascular system, 4119460 Infective endocarditis and 441589 Endocarditis, minus D of 4258835 (catheter infections), 132736 Bacteremia, 132797 Sepsis and 196236 Septic shock.
- **Main risk:** non-infective endocarditis is counted.
- **Confidence:** medium-high.

### s3_88 Osteoarticular
- **Concept set:** D of 72410 Infection of bone, 141663 Osteomyelitis, 4262590 Infective arthritis and 4167984 Bacterial arthritis.
- **Main risk:** prosthetic joint infection outside these subtrees.
- **Confidence:** high.

### s3_89 Central nervous system
- **Concept set:** D of 4028070 Infectious disease of central nervous system, 435785 Meningitis and 4207307 Infective meningitis.
- **Main risk:** aseptic or chemical meningitis is counted.
- **Confidence:** high.

### s3_90 Obstetrics-gynaecological
- **Concept set:**
  - D of 4129391 Female genital tract infection, 4200518 Infection of uterus, 4021397 Chorioamnionitis and 45768620 Genital tract infection in puerperium.
  - D of 42536558, 42536561, 42536562 and 45757774 (genital tract infections after abortive, ectopic, molar or terminated pregnancy).
  - Exact 4193988 Genital infection. It is exact because its descendants include male genital infections.
- **Main risk:** a female genital infection coded only under a male-inclusive parent concept is lost.
- **Confidence:** medium.
