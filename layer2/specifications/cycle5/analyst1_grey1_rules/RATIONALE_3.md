# RATIONALE, part 3 of 3: MDRO risk factors, site of infection, S4/S5, amendments

Notation as in RATIONALE_1.md.

## Template R (Yes/No risk-factor rows s3_63 to s3_65, s3_67, s3_68, s3_70, s3_73 to s3_77)
- **Representation (G4):** five branches.
  - PROCEDURE_OCCURRENCE.
  - DEVICE_EXPOSURE.
  - CONDITION_OCCURRENCE.
  - OBSERVATION with the concept as attribute and a value that is not negative.
  - OBSERVATION with a history attribute (1340204, 4214956, 4215685 History of procedure) and the concept as value.
- The vocabulary maps "X in situ" and ICD-10 Z9x status codes to 1340204 plus the insertion procedure. Examples: Urinary catheter in situ maps to 1340204 + 36715149, CVC in situ to 1340204 + 4052413, NG tube in situ to 1340204 + 4227418, Device in situ to 1340204 + 37204303, and Z98.2 to 1340204 + 40492327.
- PROCEDURE and DEVICE rows are positive assertions. 4168192 Procedure not done is never read (E5).
- **Window:** none. The item window belongs to the item's meaning (G7), and no other item produces these concepts.
- **Basis:** E1, E3, E4, E5, E7, G1.

## s3_59 Hospital admission < last 12 months (item 60)
- **Concepts:** observation, or history value, in desc(8715 Hospital admission, 4205408 Inpatient stay, 4150408 Previous multiple hospital admissions), plus 3019044 History of Hospitalization (LOINC) and 1002132 Hospitalized in the last 6 months (LOINC).
- **Subtracted:** desc(4176269 Emergency room admission, 4224134 General outpatient clinic admission, 4197818 Specialty clinic admission, 4123930 Admission to day hospital) and desc(4138933 Admission to intensive care unit). The ICU admission is item 62, and keeping it would let item 62 count here (G1).
- **Visit branch (G4, G7):** a visit in desc(9201, 262, 32037) starting in [index - 366, index).
- **Risk:** the ETL creates inpatient visits for previous infections. Confidence: medium.

## s3_60 Antibiotics < last 3 months (items 88-89)
- **Representation:** DRUG_EXPOSURE with `drug_concept_id` or `drug_source_concept_id` in desc(21602795 ATC J, ANTIINFECTIVES FOR SYSTEMIC USE). ATC 5th-level codes are ancestors of RxNorm drugs in CONCEPT_ANCESTOR, and item 89 is coded directly to ATC J. Also history observations with an ATC J value.
- **Date rule (E11):** start date <= index + 365; no other date limit.
- **Separation from the empirical ED antibiotic (item 92, also ATC J):** a record is empirical when its visit starts on or after the index and it is dated on or after the index (E10). When the person's drugs are never visit-linked, records dated exactly on the index date are treated as empirical.
- **Risk:** in an ETL that links nothing, a previous antibiotic dated exactly at the ED date is lost. Confidence: medium.

## s3_61 Infection < last 12 months (items 74-75)
- **Infection set:**
  - desc(432250 Infectious disease) and desc(4328373 Pyrexia of unknown origin) (item 75 = 13, 14);
  - desc(37016308, 4249827);
  - all site ancestors of the site map, plus the exact concepts 4258835, 4170143, 432545, 132736, 4331670;
  - minus desc(439727 HIV, 4267414 AIDS, 4291005 Viral hepatitis), which are comorbidities, and desc(132797 Sepsis, 196236 Septic shock), which are ED items.
- **Previous classification (G6, E10):** a record counts as previous when any of these holds:
  - it is a history-attribute observation;
  - `condition_status_concept_id` = 32906 Resolved condition;
  - its visit starts before the index, or it is dated before the index;
  - it has no visit while the person's ED infection record is visit-linked;
  - it has no visit and is dated before the index.
- **No date restriction (E11).**
- **Risk:** in an ETL that links nothing, a previous infection dated on or after the ED date is read as the ED site. Confidence: medium.

## s3_62 Hospital admission < last month (item 61)
- **Concepts:** as s3_59.
- **Rule:** counted when any of these holds:
  - a positive record dated in [index - 31, index);
  - an inpatient or ICU visit starting in [index - 31, index);
  - at least two distinct positive admission records dated on or after the index. These are items 60 and 61 both Yes, stored undated at the ED date. Item 61 Yes implies item 60 Yes.
- **Amends ASSUMPTIONS G7** (see Amendments below).
- **Risk:** item 61 stored without its own record. Confidence: low.

## s3_63 Venous catheter (item 68)
- **Template R.**
  - Devices: desc(4124377 Venous catheter; contains CVC 4179206 and PICC 4161814) and 4121349 Vascular catheter.
  - Procedures: desc(4052413 Central venous cannula insertion, 4214115 Catheterization of vein).
- **Risk:** catheter infection (item 45 = 8) mapped to a device. Confidence: medium-high.

## s3_64 Other indwelling devices (item 73)
- **Template R** with the exact generic concepts 37204303 Insertion procedure, 4169265 Device, 4060422 Catheter and 4223622 Implant. Their descendants are the devices of items 68-72 (checked: Device and Catheter contain all of them).
- History values also include 37204304 Implantation procedure, the target of Z97.8 Presence of other specified devices. A procedure row with 37204304 goes to s3_68.
- **Risk:** a specific device concept (for example a ureteric stent) is missed. Confidence: low.

## s3_65 Ambulatory invasive procedures < last month (item 65)
- **Template R.** Exact 4322976 Procedure, which is the 'Maps to' target of 405808008 Invasive procedure (source concept 40573496, also matched, E2). Plus desc(4155973 Outpatient procedure, 4004517 Ambulatory surgery). Confidence: low.

## s3_66 MDRO infection < last 12 months (items 74, 79)
- **Representation:** a previous-infection record (infection set as s3_61) dated strictly before the index (E11). It counts when either:
  - it is itself an MDR infection, desc(37016308 Infection caused by multi drug resistant bacteria, 4249827 Infection caused by antimicrobial resistant bacteria), which also covers "History of ..." (1340204 + 37016308); or
  - it is linked within three hops (FACT_RELATIONSHIP, *_event_id, EPISODE_EVENT; never through visits, person or unmapped domains) to a positive MDRO flag, an MDR organism or a resistance phenotype. The flags are the same as in isolates.sql (E8, G10, G11). Three hops cover infection, then specimen, then organism, then flag.
- **Rejected:** standalone MDRO flags not linked to an infection. They cannot be told apart from items 86, 98 and 105 (E8: links are not rebuilt from dates).
- **Risk:** in an ETL that links nothing, only MDR-infection concepts are found. Confidence: low-medium.

## s3_67 Urinary catheter (item 69)
- **Template R.**
  - Devices: desc(4070667 Urinary catheter, 4035421 Indwelling urinary catheter, 4145603 Urethral catheter).
  - Procedures: desc(36715149 Introduction of urinary catheter, 4257824 Insertion of catheter into urinary bladder). Deprecated 40563754 maps to 4257824.
- **Rejected:** 4042840 Introduction to urinary tract (target of Z96.0, urogenital implants), which is too broad. Confidence: medium-high.

## s3_68 Prosthetic surgery < last 12 months (item 64)
- **Template R.** Procedure or observation 37204304 Implantation procedure (target of 4041259 Implantation of prosthetic device, also matched as source, E2). Plus desc(40481840 Arthroplasty, 1242869 Prosthetic arthroplasty of joint, 4033677 Prosthetic implant), minus desc(4102679 Cardiac valve prosthesis, 4107114 and 4122288 shunts). Prosthetic implant contains the valve prosthesis (checked), which is item 72.
- History values exclude 37204304 (assigned to s3_64).
- **Risk:** the valve replacement procedure (item 72) is a prosthetic surgery for the clinician, but it is kept in s3_73 only. Confidence: low.

## s3_69 Colonisation < last 12 months (items 81-85)
- **Carrier set:** desc(4280828 Carrier of infectious organism) minus the virus carriers desc(44783356 HIV, 4015842 viral hepatitis, 42535080 HTLV-1).
- **"Organism filled"** holds when any of these is true:
  - the carrier observation has an organism `value_as_concept_id` (E3, whatever item 82 says);
  - the carrier concept is organism-specific (every carrier concept except the generic 4280828, 1243997 and 1243842; examples are MRSA, VRE, ESBL and CPE carriers), not negated, or given as a history value;
  - an organism row (measurement value or observation concept in desc(4259632)) is linked within two hops (E8).
- **No date restriction (E11).**
- **Rejected:** "Colonization of ..." concepts, which are site-specific and would be unlikely targets.
- **Risk:** an unlinked organism row with no carrier record cannot be attributed to colonisation. Confidence: low.

## s3_70 Non-prosthetic surgery < last 12 months (item 63)
- **Template R** with exact 4301351 Surgical procedure. Its descendants contain prosthetic surgery. "History of surgery" maps to 1340204 + 4301351. Confidence: medium.

## s3_71 ICU admission < last 12 months (item 62)
- **Representation:** observation or history value in desc(4138933 Admission to intensive care unit), or a visit in desc(32037 Intensive Care) starting in [index - 366, index). Confidence: medium.

## s3_72 MDRO colonisation < last 12 months (item 81)
- **Representation:** any carrier observation (carrier set as s3_69), or a history observation with a carrier value, dated in [index - 365, index], both limits included (E11).
- The value is not checked, because the row is about any colonisation-form record. Item 86 is not used.
- **Risk:** carrier records dated at the ED date instead of item 81 would all count. Confidence: low.

## s3_73 Prosthetic cardiac valve (item 72)
- **Template R.** desc(4102679 Cardiac valve prosthesis, 4145884 Prosthetic replacement of heart valve), plus 4145119 Heart valve replacement and 42538119 Transplanted heart valve present (the target of Z95.2 Presence of prosthetic heart valve). Confidence: medium-high.

## s3_74 Permanent haemodialysis (item 66)
- **Template R.** desc(4120120 Hemodialysis; includes 46273700 Maintenance hemodialysis), desc(40480136 Dependence on hemodialysis), and 4019967 Dependence on renal dialysis (the target of Z99.2). Peritoneal concepts are not inside. Confidence: medium-high.

## s3_75 Peritoneal dialysis (item 67)
- **Template R.** desc(4324124 Peritoneal dialysis; includes 4080169 CAPD) and desc(40482357 Dependence on peritoneal dialysis). Confidence: high.

## s3_76 Nasogastric tube (item 70)
- **Template R.** desc(4063122 Nasogastric tube, device) and desc(4227418 Insertion of nasogastric tube). Confidence: high.

## s3_77 Ventriculoperitoneal shunt (item 71)
- **Template R.** desc(4107114 Ventriculoperitoneal shunt, device), desc(4122288 Ventricular shunt), desc(4188466 Ventriculoperitoneal shunt, procedure), plus 40492327 Drainage of cerebrospinal fluid (Z98.2 maps to 1340204 + 40492327). Confidence: medium-high.

## Template T (site of infection rows s3_79 to s3_90, item 45)
- **Representation:** CONDITION_OCCURRENCE, or OBSERVATION with a value that is not negative, with an infection concept. The CDM represents "site of infection" through the infection disorder itself. No standard attribute exists: 4084383 Source of infection is non-standard. So an attribute plus anatomical-site value was rejected.
- **Site map:** ancestors with desc(), assigned in priority order so that a concept in two sets gets one site:
  1. 8 Venous catheter: 4181811, 42537216, 4149606, 1076394, 763165; exact 4258835.
  2. 3 Biliary: 3655135, 195856, 192956, 44805136.
  3. 4 Urinary: 81902, 198199, 195588, 36715430.
  4. 11 Obstetric-gynaecological: 4193988, 4129391, 4193182, 199067, 4102318, 4021397, 4302765.
  5. 7 CNS: 4028070, 435785, 378143.
  6. 10 Osteoarticular: 72410, 141663, 4262590, 4308690, 4120327.
  7. 9 ENT: 4044878, 372328, 4283893, 4226263, 4181583, 4234533, 374655, 4214374, 24969.
  8. 1 Pulmonary: 4175297, 255848, 4028389, 4238808; exact 4170143.
  9. 5 Cardiovascular: 4028265, 4119460, 4194154, 4121631, 4235812.
  10. 6 Skin and soft tissue: 201093, 4320030, 435613, 133566.
  11. 2 Intra-abdominal: 4028062, 196152, 440448, 4141224.
  12. 12 Unknown: desc(4328373); exact 432250, 432545, 132736, 4331670.
- Specific sites come before the broad abdominal and unknown sets, because, for example, Infectious disease of abdomen contains biliary and appendiceal infections.
- **ED episode (G6):** dropped when any of these holds:
  - status is 32906 Resolved condition;
  - the record has a visit and either the visit starts before the index or the record is dated before the index;
  - the record has no visit and either is dated before the index or belongs to a person whose ED infection record is visit-linked.
- **One per patient** (rows.csv: each patient has one site): primary or admission diagnosis status first, then earliest date, then condition before observation, then lowest id.
- **Risks:**
  - An ETL that codes the site with a concept outside every set: the patient falls into Unknown through the s3_81 complement.
  - A previous infection that cannot be told apart from the ED site.
- **Confidence:** medium for s3_79, s3_80, s3_82 to s3_90.

## s3_79 to s3_90
- s3_79 Urinary (site 4), s3_80 Pulmonary (1), s3_82 Intra-abdominal (2), s3_83 Biliary (3), s3_84 Skin and soft tissue (6), s3_85 Venous catheter (8), s3_86 ENT (9), s3_87 Cardiovascular (5), s3_88 Osteoarticular (10), s3_89 CNS (7), s3_90 Obstetric-gynaecological (11). All use Template T with the site code shown.
- **s3_81 Unknown (12):** Template T site 12, plus persons with no ED-episode site record at all (G11). The second branch applies only if at least one person has a site record, so an instance without item 45 does not put everyone in Unknown.
  - Risk: patients whose site concept is outside the map are counted here. Confidence: low.

## S4 and S5 rows
- s4_02 to s4_10 and s5_16 to s5_18 are computed by the engine from isolates.sql (aetiology, mdro, person_id).
- s5_03 to s5_15 are computed from phenotypes.sql.
- See RATIONALE_1 (isolates.sql, phenotypes.sql). The seven aetiology values partition the isolates, as rows.csv s4_08 requires.

## Amendments to ASSUMPTIONS.md
1. **G7, s3_62:** the delivered rule ("records dated from index - 31 up to the index date") is refined as described under s3_62. The reason: if the ETL dates items 60 and 61 at the ED date, the G7 rule would make s3_62 identical to s3_59.
2. **G6, previous-infection classification:** the record status 32906 Resolved condition is also read as "previous" (E10, condition_status).
