# Rationale, part 3: rows s3_59 to s3_90

"desc" means the concept plus all its descendants through CONCEPT_ANCESTOR. "Exact" means the concept only. Global rules are in ASSUMPTIONS.md. Negation guard = G6. H (the history attribute set) = desc 1340204 History of event, plus 4214956 History of clinical finding in subject and 4215685 History of procedure (both non-standard, accepted unmapped). For devices, 762456 Clinical finding present on admission is added to H.

## Shared templates
- **Template D (devices present, items 66-73).** DEVICE_EXPOSURE.device_concept_id in the set, at any date; OBSERVATION.observation_concept_id in the set with the negation guard; OBSERVATION with an H attribute and the device as value (E4; ICD10CM Z9x "presence of" codes map to 1340204 plus a value). For dialysis and valves, PROCEDURE_OCCURRENCE and CONDITION_OCCURRENCE are added, because their concepts live in the Procedure and Observation/Condition domains.
  - Time window: none. The items are undated status items (G7).
  - Basis: E1, E3, E4, E5, E11; CDM DEVICE_EXPOSURE.
  - Common risk: a device inserted during the ED stay counts; the eCRF has no such item.
- **Template X (site of infection in the ED episode, item 45).** CONDITION_OCCURRENCE in the set; OBSERVATION concept in the set with the negation guard; OBSERVATION with attribute 4084383 Source of infection (non-standard SNOMED attribute, read in the concept field or the source-concept field, E2), 46234706 Clinical finding or 762456 Clinical finding present on admission, and the site as value.
  - Time window: ED episode (G3): record date on or after the index date, and no visit or a visit that started on or after the index date, and not 32906 Resolved condition. This keeps previous infections (item 75, dated before admission) out.
  - Basis: E1, E3, E10, E11.
  - Common risks: a previous infection without a date that the ETL dated on admission counts as the ED site; an ED site dated at symptom onset (before admission) is lost.
  - Site sets do not overlap, except where a concept is genuinely in two sites (for example otogenic meningitis).

## s3_59 Hospital admission in the last 12 months (item 60)
- **Representation.** OBSERVATION with a 12-month history attribute and an admission concept as value; or the admission concept as observation_concept_id, not negated; or LOINC 3019044 History of Hospitalization (11337-3) with a non-negated value; or an inpatient or ICU stay in VISIT_OCCURRENCE (9201 Inpatient Visit, 262 ER and Inpatient Visit, 32037 Intensive Care, 32760 Isolation in inpatient setting) that started 1-365 days before the index date.
- **Concept sets.**
  - Admission: desc 8715 Hospital admission, 4205408 Inpatient stay and 4214577 Inpatient care, except desc 4138933 Admission to intensive care unit (item 62).
  - 12-month attributes: 1340204 exact, 4214956, 4215685, and desc 1340218 History of event within 1 year (6m, 3m, 2m, 1m, 3w, 2w, 1w).
  - The "longer than ..." branch (1340206) and the 3-, 5- and 10-year windows are excluded.
- **Alternatives.** I rejected re-checking undated records against dates (G7). The 1-month admissions are included, which is logically correct: an admission in the last month is also in the last 12 months.
- **Main risk.** Earlier inpatient visits that the ETL created for other purposes. An index admission recorded as an observation (no eCRF item produces one).
- **Confidence.** Medium.

## s3_60 Antibiotics in the last 3 months (items 88-89)
- **Representation.** DRUG_EXPOSURE whose drug_concept_id or drug_source_concept_id is in the antibiotic set, dated up to index + 365 days. A record dated on or after the index date counts only if it has a route_concept_id (item 90 exists only in the previous-antibiotic form) or its visit started before the index date. Also OBSERVATION with an H attribute and the antibiotic as value, dated up to index + 365.
- **Concept set.** desc 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (ATC J; descendants include the ATC 2nd-5th levels and the RxNorm ingredients and drugs mapped to them), except desc 21601245 J06 IMMUNE SERA AND IMMUNOGLOBULINS and desc 21601278 J07 VACCINES.
- **Time window.** The row definition: only records more than 365 days after admission are excluded; the 3-month window is not re-checked.
- **Alternatives.** I rejected excluding every record dated on or after admission, because the definition counts them up to +365 days. I rejected counting every antibiotic dated on admission, because the empirical ED antibiotic (item 92) would make the row close to 100%.
- **Basis.** E1, E4, E10, E11; CDM DRUG_EXPOSURE.
- **Main risks.** If the ETL filled in a route for the empirical antibiotic, the row is inflated. A previous antibiotic dated on admission with no route is lost.
- **Confidence.** Medium-low.

## s3_61 Previous infection in the last 12 months (item 75 filled)
- **Representation.** A previous-infection concept in CONDITION_OCCURRENCE in history context (date before the index date, or a visit that started before it, or status 32906 Resolved); in OBSERVATION as concept, not negated, in history context; or as the value of a history attribute (desc 1340204, 4214956). 762456 "present on admission" is not accepted here.
- **Concept set (pv).** desc of all ED site roots P1-P11 below (pulmonary, intra-abdominal, biliary, urinary, cardiovascular, SSTI, CNS, catheter including 4258835, ENT, osteoarticular, obstetric-gynaecological), plus 4193988 Genital infection (item 75 = 11, including male), 4327875 Infection of uncertain etiology and 44790687 Infection - uncertain origin (= 13), and 4328373 Pyrexia of unknown origin (= 14).
  - Excluded: desc 439727 HIV and desc 194984 Disease of liver, which are comorbidities (viral hepatitis).
  - Re-added: desc 201901 Abscess of liver.
  - Added exact: 432250 Infectious disease and 432545 Bacterial infectious disease.
- **Time window.** None beyond history context (the definition applies no date restriction).
- **Alternatives.** Counting previous-infection cultures (item 77) without the syndrome was rejected; the row requires item 75.
- **Main risk.** A previous infection without a date, dated on admission by the ETL, is read as the ED episode and missed.
- **Confidence.** Medium.

## s3_62 Hospital admission in the last month (item 61)
- **Representation.**
  - OBSERVATION with an attribute in desc 1340216 History of event within 1 month (3w, 2w, 1w) and an admission value;
  - a direct admission observation (the s3_59 set, or 3019044), not negated, dated 1-31 days before the index date;
  - last resort (E1): a direct admission observation whose source value names a month (month, mes, 1m, 30d) and not 12 months or a year;
  - an inpatient or ICU visit that started 1-31 days before the index date.
- **Alternatives.** I rejected counting all admissions (they would merge items 60 and 61). I rejected counting patients with two admission rows (fragile).
- **Main risk.** If the ETL stored items 60 and 61 with the same concept, the same date and no distinguishing source value, this row undercounts.
- **Confidence.** Low-medium.

## s3_63 Venous catheter (item 68)
- **Template D.** desc 4124377 Venous catheter, 4179206 Central venous catheter, 4219637 Peripheral intravenous catheter and 4008499 Implantable venous catheter, plus 4121349 Vascular catheter exact (its descendants include arterial catheters).
- **Main risk.** A haemodialysis catheter coded specifically, under 4121349's descendants, is lost.
- **Confidence.** Medium-high.

## s3_64 Other indwelling devices (item 73)
- **Template D.** All exact: 4169265 Device, 4060422 Catheter, 4139147 Drain, 4306146 Tube, 4223622 Implant, 4205702 Prosthesis, 4106154 Shunt and 437758 Dependence on enabling machine or device.
- **Why exact.** These are generic targets for a generic item. Descendants would pick up the specific devices of items 66-72; for example Dependence on renal dialysis is under 437758.
- **Main risk.** The ETL coded the item with one specific device (for example a gastrostomy tube) that I cannot foresee.
- **Confidence.** Low-medium.

## s3_65 Ambulatory invasive procedures in the last month (item 65)
- **Representation.** PROCEDURE_OCCURRENCE; OBSERVATION concept, not negated; OBSERVATION with an H attribute and the procedure as value.
- **Concept set.** desc 4155973 Outpatient procedure, 4004517 Ambulatory surgery and 4179713 Endoscopic procedure, plus 4322976 Procedure exact. 40573496 Invasive procedure is non-standard and its replacement is 4322976, so an ETL mapping "invasive procedure" lands on 4322976.
- **Time window.** None (undated item, G7).
- **Alternatives.** I rejected desc of 4322976, which is every procedure.
- **Main risk.** The ETL chose another concept, for example "Minor procedure". Generic concepts are uncertain targets.
- **Confidence.** Low-medium.

## s3_66 MDRO previous infection, item 79 = Yes and item 74 before admission
- **Representation.**
  - (a) An MDRO-infection concept, desc 37016308 Infection caused by multi drug resistant bacteria, 44806682 Infection resistant to multiple antibiotics, 37394537 Infection resistant to multiple antimicrobial drugs, 761972 and 40486500 (MDR Acinetobacter infections), as a condition or observation dated strictly before the index date, or as the value of a history attribute.
  - (b) A previous-infection record (pv set, as in s3_61) dated strictly before the index date, or recorded with a history attribute, that is itself MDRO-flagged or linked to an MDRO flag, either one or two hops through FACT_RELATIONSHIP or the event fields (infection to culture to flag), or through EPISODE_EVENT co-membership, in which case the flag must also be dated before the index date.
  - MDRO flag = a non-negated row whose concept or value is in the MDRO set (see isolates.sql in RATIONALE_1), or an MDRO-infection condition.
- **Time window.** Strictly before the index date (row definition).
- **Alternatives.** I rejected linking a flag to an infection by person and date (E8). I rejected 4249827 Infection caused by antimicrobial resistant bacteria, since one resistance is not MDRO.
- **Main risk.** An MDRO flag stored unlinked to its infection; MDRO colonisation flags (item 86) linked through a shared episode.
- **Confidence.** Low-medium.

## s3_67 Urinary catheter (item 69)
- **Template D.** desc 4070667 Urinary catheter, 4035421 Indwelling urinary catheter, 4145603 Urethral catheter and 4145656 Indwelling urethral catheter.
- **Alternatives.** I rejected 4222407 Urinary catheterization status, because its values are not known to be binary.
- **Confidence.** Medium-high.

## s3_68 Prosthetic surgery in the last 12 months (item 64)
- **Representation.** PROCEDURE_OCCURRENCE; OBSERVATION concept, not negated; OBSERVATION with a 12-month attribute (desc 1340218, 1340204, 4214956, 4215685, 4058419 History of surgery) and the procedure as value.
- **Concept set.** desc 1242869 Prosthetic arthroplasty of joint and desc 40481840 Arthroplasty, plus 37204304 Implantation procedure exact (the value that ICD Z96.89 and Z97.8 "presence of implants" map to), except desc 4165384 Implantation of heart valve prosthesis (item 72).
- **Main risk.** Other prosthetic surgeries (vascular graft, breast implant) are counted only if the ETL used 37204304.
- **Confidence.** Low-medium.

## s3_69 Colonisation in the last 12 months (item 85 filled)
- **Representation.** Any of:
  - (A) a non-negated carrier or colonisation row whose value is an organism (desc 4259632);
  - (B) a carrier finding that names the organism, as observation or condition (desc 4280828 Carrier of infectious organism except the generic 4280828, 1243997 and 1076330, for example 4160859 Carrier of MRSA, 4160574 VRE, 35621751 ESBL, 3655685 C. difficile; plus desc 37174492 and 37174493 colonisation by a named organism);
  - (C) a carrier or colonisation row linked to an organism row through FACT_RELATIONSHIP or the event fields (one or two hops), or through EPISODE_EVENT;
  - (D) a history attribute with a carrier-of-organism value.
- **Carrier and colonisation set.** desc 4280828 (SNOMED 66598005; ICD Z22 maps here), plus desc 36684426 Colonization of lower respiratory tract, 36684433, 37157406 Colonization of device, 37174492, 37174493 and 40488480 Critical colonization of wound.
- **Time window.** None (definition).
- **Alternatives.** I rejected counting a carrier "Yes" (item 82) without an organism, since the row requires item 85. I rejected counting unlinked cultures, which cannot be told apart from previous-infection cultures (E8).
- **Main risk.** Colonisation stored only as cultures with no carrier row or link.
- **Confidence.** Low-medium.

## s3_70 Non-prosthetic surgery in the last 12 months (item 63)
- **Representation.** PROCEDURE_OCCURRENCE 4301351 Surgical procedure exact; OBSERVATION with a 12-month attribute and value 4301351. 4058419 History of surgery is non-standard and maps to 1340204 plus Maps to value 4301351.
- **E2 branch.** OBSERVATION whose concept is 4301351 or 4058419, or whose source concept is 4058419, not negated, with an empty, Yes or 4301351 value. This blocks prosthetic surgery stored the same way.
- **Alternatives.** I rejected desc of 4301351, which includes the prosthetic and invasive procedures of items 64-65.
- **Main risk.** The ETL used a more specific surgical concept.
- **Confidence.** Medium.

## s3_71 ICU admission in the last 12 months (item 62)
- **Representation.** OBSERVATION with a 12-month attribute and an ICU value; ICU as observation concept, not negated, or as procedure; VISIT_OCCURRENCE or VISIT_DETAIL 32037 Intensive Care starting 1-365 days before the index date.
- **Concept set.** desc 4138933 Admission to intensive care unit (Observation domain).
- **Main risk.** Low-moderate.
- **Confidence.** Medium-high.

## s3_72 Colonisation 0-365 days before admission
- **Representation.** As s3_69, with the date of the carrier or colonisation row (item 81) between index - 365 and index, both ends included. MDRO item 86 is not used (row definition).
- **Main risk.** As s3_69, plus a colonisation date stored only on the organism row and not on the carrier row.
- **Confidence.** Low-medium.

## s3_73 Prosthetic cardiac valve (item 72)
- **Template D (with procedure and condition).** desc 4102679 Cardiac valve prosthesis (device), desc 4165384 Implantation of heart valve prosthesis or synthetic device (procedure), 42538119 Transplanted heart valve present (the value of ICD Z95.2).
- **Confidence.** Medium-high.

## s3_74 Permanent haemodialysis (item 66)
- **Template D (with procedure and condition).** desc 40480136 Dependence on hemodialysis, 4181476 Dependence on hemodialysis due to ESRD and 4120120 Hemodialysis (procedure), plus 4019967 Dependence on renal dialysis (ICD Z99.2) and 4179226 Dependence on dialysis due to ESRD exact, except all peritoneal dialysis concepts (desc of the s3_75 set).
- **Main risk.** A peritoneal dialysis patient coded only with the generic 4019967 or 4179226.
- **Confidence.** Medium-high.

## s3_75 Peritoneal dialysis (item 67)
- **Template D (with procedure and condition).** desc 4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis, 4177685, 46269984 Dependence on CAPD and 37209515.
- **Confidence.** High.

## s3_76 Nasogastric tube (item 70)
- **Template D.** desc 4063122 Nasogastric tube.
- **Confidence.** High.

## s3_77 Ventriculoperitoneal shunt (item 71)
- **Template D (with procedure).** desc 4107114 Ventriculoperitoneal shunt (device) and desc 4188466 Ventriculoperitoneal shunt (procedure). 40492327 Drainage of cerebrospinal fluid (the value of ICD Z98.2) is accepted only under a history attribute, never as a direct procedure, so that an ED lumbar drainage cannot count.
- **Confidence.** High.

## Site rows (Template X)
| Row | Site (item 45) | Concept set | Confidence |
|---|---|---|---|
| s3_79 | 4 Urinary | desc 81902 Urinary tract infectious disease (includes upper UTI 4311853 and pyelonephritis), desc 194997 Prostatitis | High |
| s3_80 | 1 Pulmonary | desc 4175297 Lower respiratory tract infection, 255848 Pneumonia, 4238808 Empyema of pleura | High |
| s3_81 | 12 Unknown | 432250 Infectious disease and 432545 Bacterial infectious disease exact; desc 4327875 Infection of uncertain etiology and 44790687 Infection - uncertain origin; or attribute 4084383 with value 4129922 or 45877986 Unknown. Missing site is not counted as Unknown (E6, G14) | Medium-low |
| s3_82 | 2 Intra-abdominal | desc 4028062 Infectious disease of abdomen, 196152 Peritonitis and 4326255 Abdominal abscess, except desc of biliary, urinary, prostatitis, female genital, puerperal, 194984 liver disease and HIV; then re-add desc 201901 Abscess of liver | Medium |
| s3_83 | 3 Biliary | desc 3655135 Infection of biliary tract, 195856 Cholangitis (includes cholecystitis in this release) | High |
| s3_84 | 6 Skin and soft tissue | desc 201093, 4320030, 4029043, 435613 Cellulitis, 4029803, 133547, 133566, 44810826, 44810827, 44810828, 44811383 (Eron I-IV) | Medium-high |
| s3_85 | 8 Venous catheter | desc 4181811 Infection of vascular catheter, 43021283 Infection associated with vascular device, 42537216 Catheter related bloodstream infection, 42537043 CLABSI; 4258835 Infection associated with catheter exact; except desc 81902 | Medium |
| s3_86 | 9 ENT | desc 4181583 Upper respiratory infection, 4044878 Infection of ear, 4208784, 372328 Otitis media, 4283893 Sinusitis, 4226263 Pharyngitis, 4234533 Tonsillitis, 374655 Mastoiditis, 4214374 Epiglottitis | High |
| s3_87 | 5 Cardiovascular | desc 4028265 Infectious disease of cardiovascular system and 4119460 Infective endocarditis, except desc of the venous catheter roots, 4258835 and 81902 | Medium-high |
| s3_88 | 10 Osteoarticular | desc 72410 Infection of bone (includes osteomyelitis), 4262590 Infective arthritis (includes infective discitis), 4308690 Prosthetic joint infection | High |
| s3_89 | 7 CNS | desc 4028070 Infectious disease of central nervous system, 435785 Meningitis, 378143 Encephalitis, 40480849 Abscess of brain | High |
| s3_90 | 11 Obstetric-gynaecological | desc 4129391 Female genital tract infection, 199067 Female pelvic inflammatory disease, 4021397 Chorioamnionitis, 4302765 Endometritis, 4102318 Puerperal sepsis, 4063697 Obstetric infection of breast | High |

Each entry was checked against the hierarchy (VOCABULARY_LOG section 9). The CRF item is categorical, so the ETL most likely recorded one generic concept per category. Each set includes that generic concept (for example Infectious disease of abdomen, Infection of vascular catheter, Infectious disease of central nervous system), together with the specific diagnoses beneath it.

Other risks for the site rows:
- Item 45 stored only as an observation with a local or zero concept and a source value is lost.
- "Venous catheter" coded as Bacteremia, which belongs to no site.
