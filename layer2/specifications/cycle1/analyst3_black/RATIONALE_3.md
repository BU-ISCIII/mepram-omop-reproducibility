# RATIONALE, part 3: rows s3_34 to s3_90

"desc(x)" means x and its descendants, read from @cdm.concept_ancestor. "NEG" is the negation list of A7, and "attribute observation" follows E3.

## Template C (comorbidity rows s3_34 to s3_50)

**Representation:** a person counts if any of these exist:
- a condition_occurrence with condition_concept_id in cs;
- an observation with observation_concept_id in cs that passes the A7 negation filter;
- an attribute observation with a history attribute (1340204 to 1340226, 4214956, 4215685, 40770405, 3001062, 3002660, 4160039, 46234711, 4206460), value_as_concept_id in cs, and a qualifier that is not in NEG (E4).

Multi-level items (diabetes 1 or 2, neoplasia 2 or 3, liver 1 or 2) count on any value other than "No". A severity carried as value or qualifier is not negative, so it passes.

**Time window:** none, because comorbidities are history (E4, E10). A chronic disease recorded at the emergency visit is still a comorbidity.

**Alternatives rejected**
- Restricting to "previous" records: this would lose comorbidities that the ETL attached to the index visit.
- Recomputing comorbidities from Charlson: the items are recorded directly (E6).

**Basis:** E1, E3, E4, E5, E7, E10, E11.

**Common risk:** the ETL encodes an item with a concept outside the set.

## Comorbidity rows

**s3_34 Diabetes.** cs = desc(201820 Diabetes mellitus), which includes types 1 and 2, secondary diabetes and complications. Gestational diabetes is included as a descendant; it is not expected in this cohort. Confidence: high.

**s3_35 Immunosuppression.**
- Included with descendants: 4242843 Immunosuppression; 4239314 Primary immune deficiency disorder (item 30 cause 8); and the secondary immunodeficiencies due to long-term immunosuppressants (1246785), chemotherapy (4011158), corticosteroids (4012260), radiotherapy (4012261), neoplasm (4012702) and drugs (4122339).
- Included as the exact concept only: 4153516 Patient immunocompromised, 4157007 Patient immunosuppressed, 433740 Immunodeficiency disorder, 4140977 Secondary immune deficiency disorder, 46271893 Long-term current use of immunosuppressive drug.
- Excluded: desc(439727 HIV infection). AIDS sits under both 433740 and 4140977, and it is item 24, not item 29.
- Alternatives rejected:
  - desc(433740) as a whole, because it brings in AIDS;
  - the stand-alone item 30 causes (transplant status, neutropenia, chemotherapy or radiotherapy procedures), because the row is defined by item 29 (E11). They could also come from other contexts.
- Risk: the ETL encodes item 29 only through its cause.
- Confidence: medium.

**s3_36 Neoplasia (solid tumour).**
- cs = desc(443392 Malignant neoplastic disease) plus 438112 Neoplastic disease (exact), minus desc(4147164 Malignant tumor of lymphoid hemopoietic and related tissue).
- 432851 Metastatic malignant neoplasm and 439392 Primary malignant neoplasm are under 443392.
- Lymphoma, leukaemia and myeloma are removed, because they are items 22 and 23.
- Alternative rejected: benign and in-situ neoplasms (desc 435506, 433435), because the row says solid neoplasm, meaning malignant (E11).
- Risk: an item 21 cancer type coded as a D-code.
- Confidence: medium-high.

**s3_37 Chronic kidney disease.** cs = desc(46271022 Chronic kidney disease), which includes 198185 Chronic renal failure, the stages and end-stage renal disease 193782. Confidence: high.

**s3_38 Congestive heart failure.** cs = desc(316139 Heart failure), which includes 319835 Congestive heart failure. Confidence: high.

**s3_39 Chronic lung disease.**
- cs = desc(4186898 Chronic lung disease, 255573 COPD, 255841 Chronic bronchitis, 317009 Asthma, 256449 Bronchiectasis, 4119786 Interstitial lung disease, 4179670 Chronic respiratory insufficiency).
- COPD is not under 4186898. Its parent 4063381 Chronic disease of respiratory system was rejected because it also brings in chronic sinusitis, rhinitis, pharyngitis and laryngitis.
- Asthma is included, following Charlson's chronic pulmonary disease.
- Confidence: medium.

**s3_40 Cerebrovascular disease.** cs = desc(381591), which includes transient ischaemic attack. Confidence: high.

**s3_41 Peripheral vascular disease.** cs = desc(321052), which includes 3654996 Peripheral arterial disease. Aortic aneurysm is not added (E11). Confidence: medium-high.

**s3_42 Dementia.** cs = desc(4182210 Dementia). Confidence: high.

**s3_43 Liver disease.**
- cs = desc(194984 Disease of liver) plus desc(4148231 Hereditary hemochromatosis, listed in item 26 as E83.110).
- Minus desc(201901 Abscess of liver), which can be the current infection site.
- Minus desc(4130518 Neoplasm of liver), because liver cancer belongs to neoplasia.
- Viral hepatitis is kept, because item 26 includes B15 to B19.
- Confidence: medium-high.

**s3_44 Myocardial infarction.** cs = desc(4329847 Myocardial infarction), which includes 314666 Old myocardial infarction. Confidence: high.

**s3_45 Lymphoma.** cs = desc(432571 Malignant lymphoma), which includes Hodgkin and non-Hodgkin lymphoma. Confidence: high.

**s3_46 Leukaemia.** cs = desc(317510 Leukemia). Confidence: high.

**s3_47 Collagenopathy.**
- cs = desc(255334 Collagen disease, 134442 Systemic sclerosis, 40352976 Scleroderma, 80182 Dermatomyositis, 80800 Polymyositis).
- Collagen disease covers SLE, Sjögren's syndrome, polymyalgia rheumatica and mixed connective tissue disease.
- Rejected:
  - 253549 Disorder of connective tissue, which is far too broad;
  - 4179877 Autoimmune connective tissue disorder, a heterogeneous grouper;
  - rheumatoid arthritis, which is not usually counted as a collagenopathy.
- Confidence: medium.

**s3_48 Peptic ulcer.** cs = desc(4027663 Peptic ulcer), which includes gastric and duodenal ulcer. Confidence: high.

**s3_49 AIDS.** cs = desc(439727 Human immunodeficiency virus infection), which includes 4267414 AIDS. HIV is included because, in this CRF, only item 24 can produce HIV records. Risk: if the ETL also records asymptomatic HIV elsewhere, AIDS would be overcounted. Confidence: medium-high.

**s3_50 Hemiplegia.** cs = desc(374022 Hemiplegia). Paraplegia and hemiparesis are not added (E11). Confidence: high.

## qSOFA rows s3_54 to s3_57

**Representation**
- measurement or observation with concept 1616732 Quick SOFA score (LOINC) or 506600 qSOFA (SNOMED).
- The value is value_as_number; for observations a numeric value_as_string is also accepted. It must be between 0 and 3.
- One value per patient: the record closest to the index, then the highest record id (A9).
- Each row selects round(value) equal to 0, 1, 2 or 3.

**Alternatives rejected:** computing qSOFA from respiratory rate, systolic blood pressure and mental status (E6). The CRF signs use different thresholds.

**Risk:** the ETL records item 58 under another concept. All four rows would then be empty.

**Confidence:** medium-high.

## Risk factors

Time windows follow A14:
- the 12-month attributes are 1340204, 1340216, 1340217, 1340218, 1340220, 1340221, 1340222, 1340223, 1340226 and the generic history attributes;
- the 1-month attributes are 1340216, 1340217, 1340221 and 1340223;
- dated records must fall 1 to 365 days, or 1 to 31 days, before the index.

The "Problem" attributes are not used here, because they can carry current findings.

**s3_59 Hospital admission < 12 months.** A person counts if any of these exist:
- a 12-month attribute observation whose value is in desc(4205408 Inpatient stay, 8715 Hospital admission, 9201 Inpatient Visit, 262 Emergency Room and Inpatient Visit), with a qualifier that is not negative. OMOP maps 765465 "Hospital inpatient stay within past 30 days" to 1340216 plus 4205408.
- a non-negated answer to 3019044 History of Hospitalization, 1002132 Hospitalized in the last 6 months or 3044666 Number hospital admissions in last 90 days;
- an observation of a hospital-stay concept dated in the window;
- an inpatient visit (9201 or 262) starting in the window.

Risk: the ETL distinguishes items 60 and 61 in another way. Confidence: medium.

**s3_62 Hospital admission < 1 month.** As s3_59, with the 1-month attributes and a 1 to 31 day window. Generic attributes do not count (A14). Confidence: medium.

**s3_60 Antibiotics < 3 months.**
- A drug_exposure whose drug_concept_id or drug_source_concept_id is in desc(21602795 ANTIINFECTIVES FOR SYSTEMIC USE, ATC J), with E2 applied to ATC source concepts.
- The start date must be no later than index + 365, as rows.csv says.
- It counts if either holds:
  - it is dated before the index; or
  - it has a null or non-episode visit and is not dated on the index, the same-day rule applying only when no drug in the instance is visit-linked (A11 plus the extension noted in RATIONALE_1).
- Also counts: a history attribute observation whose value is in ATC J.
- Risk: previous antibiotics linked to the emergency visit and dated on or after the index.
- Confidence: medium.

**s3_61 Infection < 12 months.**
- Infection set: desc(432250 Infectious disease, 195856 Cholangitis, 435613 Cellulitis, 4328373 Pyrexia of unknown origin, 132736 Bacteremia), minus desc(439727 HIV, 4291005 and 4012113 viral hepatitis, 132797 Sepsis, 196236 Septic shock, 4280828 Carrier of infectious organism, 4106092 Carrier of disorder).
- This covers all 14 syndromes of item 75. The removed subtrees are comorbidities, the current episode, or colonisation.
- A condition or observation counts when it is previous (A3): a non-episode visit, a null visit dated before the index, or status 32906 Resolved.
- A history attribute observation with an infection value also counts, with no date limit, as rows.csv says.
- Risk: form records dated after the index with no visit are treated as current and missed (accepted, E10).
- Confidence: medium.

**s3_63 Venous catheter.**
- device_exposure in desc(4124377 Venous catheter, 4179206 Central venous catheter, 4161814 Peripherally inserted central catheter).
- procedure_occurrence in desc(4214115 Catheterization of vein, 4052413 Central venous cannula insertion, 4322380 Insertion of PICC).
- An observation with any history attribute whose value is in those sets. OMOP maps 40486191 and 40491445 to 1340204 plus 4052413 or 4214115.
- A non-negated observation of those concepts.
- Confidence: medium.

**s3_64 Other indwelling devices.**
- A history value of exactly 37204303 Insertion procedure or 37204304 Implantation procedure, which is where OMOP maps 4265443 Device in situ, Z96.8 and Z97.
- 437758 Dependence on enabling machine or device.
- A device_exposure that is not concept 0 and not in any specific device set.
- Risk: the specification is weak by nature.
- Confidence: low.

**s3_65 Ambulatory invasive procedures < 1 month.** A 1-month attribute observation whose value is a Procedure-domain concept, excluding dialysis. There is no dedicated concept. Dated procedure_occurrence was rejected because dates of other procedure items could collide. Confidence: low.

**s3_66 MDRO infection < 12 months.**
- A previous-infection record (as in s3_61) dated strictly before the index and not on an episode visit counts in either case:
  - its own concept is in desc(37016308, 4249827, 37394537, 44806682) minus desc(4326837);
  - it is linked, directly or through one intermediate record, to a non-negated MDR record. MDR records are desc(37017134, 45770553, 37018321, 37018324), 36307673, 1621092, 21491103 or the MDR-infection set. Links come from event fields or fact_relationship (A13, E8).
- A history attribute observation whose value is an MDR infection and that is dated before the index also counts.
- Rejected: unlinked MDR records, since E8 forbids linking by date and they could come from colonisation item 86.
- Confidence: medium-low.

**s3_67 Urinary catheter.** As s3_63, with:
- devices desc(4070667 Urinary catheter, 4035421 Indwelling urinary catheter, 4145656 Indwelling urethral catheter);
- procedures desc(36715149 Introduction of urinary catheter), the target of the 4208026 and 3564680 "in situ" mappings;
- also 4222407 Urinary catheterization status with a positive answer.

Confidence: medium.

**s3_68 Prosthetic surgery < 12 months.**
- A 12-month attribute observation, or a procedure_occurrence dated in the window.
- Concept set: desc(37204304 Implantation procedure), excluding 37204304 itself, minus valve replacement, VP shunt and catheter or tube insertion subtrees.
- The exclusions stop device-status records (1340204 plus an insertion value) from counting as surgery.
- Confidence: low-medium.

**s3_69 Colonisation < 12 months.**
- Colonisation records are conditions, observations or history values in desc(4280828 Carrier of infectious organism, 36684426, 36684433, 37157406, 37174492, 37174493, 40488480), minus the HIV and hepatitis carrier subtrees.
- An organism-valued culture record (value in desc(4259632 Organism)) linked to a colonisation record, directly or through one intermediate record (A13), belongs to that colonisation.
- A person counts with a positive or organism-valued colonisation record, or with a linked organism record. There is no date limit.
- Rejected: counting unlinked previous cultures, which could come from the previous-infection form (E8).
- Confidence: medium-low.

**s3_70 Non-prosthetic surgery < 12 months.**
- As s3_68, with desc(4301351 Surgical procedure) minus desc(37204304, 37204303, 4188466, 4145119, 4146536, 4120120, 4324124, 40492327).
- 4058419 History of surgery maps to 1340204 plus 4301351, so it is counted.
- Confidence: medium.

**s3_71 ICU admission < 12 months.** A person counts if any of these exist:
- a 12-month attribute observation whose value is in desc(4138933 Admission to intensive care unit) or desc(32037 Intensive Care);
- a 4138933 observation dated in the window;
- a visit_occurrence or visit_detail of type 32037 starting in the window.

Confidence: medium.

**s3_72 MDRO colonisation < 12 months.** Any colonisation record from s3_69, whatever the carrier answer, or a linked organism record, dated 0 to 365 days before the index with both limits included. Item 86 is not used, as rows.csv says. Confidence: medium-low.

**s3_73 Prosthetic cardiac valve.**
- desc(42538119 Transplanted heart valve present), which is where OMOP maps Z95.2, as condition or non-negated observation.
- History values or procedures in desc(4145884 Prosthetic replacement of heart valve, 4145119 Heart valve replacement), the target of the 42539099 mapping.
- Devices in desc(4102679 Cardiac valve prosthesis, 4106992, 4121533, 1448781).
- Confidence: medium.

**s3_74 Permanent haemodialysis.**
- Concept set: desc(4120120 Hemodialysis, 4019967 Dependence on renal dialysis, which includes 40480136 Dependence on hemodialysis), plus 4146536 Renal dialysis and 4032243 (exact), minus desc(4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis).
- Read from condition, procedure_occurrence, non-negated observation and history values. Z99.2 maps to 4019967.
- Risk: generic dialysis dependence is assigned to haemodialysis.
- Confidence: medium.

**s3_75 Peritoneal dialysis.** desc(4324124, 40482357), read the same way. Confidence: medium.

**s3_76 Nasogastric tube.** As s3_63, with devices desc(4063122 Nasogastric tube) and procedures desc(4227418 Insertion of nasogastric tube), the target of the 3558950 and 42709970 mappings. Confidence: medium.

**s3_77 Ventriculoperitoneal shunt.** As s3_63, with:
- devices desc(4107114);
- procedures desc(4188466 Ventriculoperitoneal shunt), the target of the 45763675 mapping;
- history value 40492327 Drainage of cerebrospinal fluid, from the Z98.2 mapping. This counts as a value only, never as a procedure record, so that lumbar punctures are not counted.

Confidence: medium.

## Site rows s3_79 to s3_90 (template T)

**Representation**
- One shared classification, with ranks from 1 (most specific) to 12:

| Rank | Site | Anchors (descendants unless marked exact) |
|---|---|---|
| 1 | Venous catheter | 4181811, 4149606, 42537216, 42537043, 1077006 |
| 2 | Biliary | 3655135, 195856, 192956 |
| 3 | Urinary | 81902, 198199, 4311853 |
| 4 | Central nervous system | 4028070, 435785 |
| 5 | Osteoarticular | 72410, 141663, 4262590 |
| 6 | Obstetric-gynaecological | 4129391, 199067, 4060296 |
| 7 | ENT | 4181583, 4044878, 4283893, 4226263 |
| 8 | Skin and soft tissue | 201093, 4320030, 435613 |
| 9 | Pulmonary | 4175297, 255848, 4028389, and 4170143 Respiratory tract infection (exact) |
| 10 | Cardiovascular | 4028265, 4119460, 4134889 |
| 11 | Intra-abdominal | 4028062, 196152 |
| 12 | Unknown | 4327875, 44790687, 4328373 |

- A concept under several anchors takes the lowest rank. For example, pyelonephritis and biliary infection are also under 4028062 Infectious disease of abdomen, and CRBSI is under 4028265.
- Globally excluded: desc(HIV 439727, viral hepatitis 4291005 and 4012113, carriers 4280828, sepsis 132797, septic shock 196236, bacteraemia 132736). These are comorbidities, colonisation or the sepsis itself, not sites.
- Records read: conditions (except Resolved), non-negated observations and A6 attribute observations.
- Records must be current (A3).
- Item 45 allows one site per patient. The site kept is the one from visit-linked records first, then the record closest to the index, then the lowest rank.

**Alternatives rejected:** independent per-site sets without the one-site rule, which could count a patient twice.

**Basis:** E1, E3, E5, E7, E10, E11; rows.csv says each patient has one site.

**Main risks**
- A mis-dated previous-infection record with no visit is read as current and wins the tie.
- "Unknown" may have no concept in the ETL; it then stays unknown (E6).

**Confidence**

| Rows | Sites | Confidence |
|---|---|---|
| s3_79, s3_80, s3_83 | Urinary, Pulmonary, Biliary | medium-high |
| s3_82, s3_84, s3_85, s3_89 | Intra-abdominal, Skin and soft tissue, Venous catheter, CNS | medium |
| s3_86, s3_87, s3_88, s3_90 | ENT, Cardiovascular, Osteoarticular, Obstetric-gynaecological | medium |
| s3_81 | Unknown | low |
