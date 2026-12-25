# Rationale, part 2: rows s3_06 to s3_57

"desc" means the concept plus all its descendants through CONCEPT_ANCESTOR. "Exact" means the concept only. Global rules are in ASSUMPTIONS.md (G1 to G15).

## Shared templates
- **Template S (symptoms, item 33, repeatable).**
  - Representation: CONDITION_OCCURRENCE.condition_concept_id in the set; OBSERVATION.observation_concept_id in the set with the G6 negation guard (value or qualifier not an absence concept, value_as_number not 0, no negative string); or OBSERVATION with attribute 46234710 Symptom (LOINC 75325-1) or 46234706 Clinical finding (LOINC 75321-0) and the symptom as value_as_concept_id, qualifier not negated (E3).
  - Time window: none, because item 33 exists only in the ED form (G3).
  - Basis: E1, E3, E5, E11; CDM CONDITION_OCCURRENCE and OBSERVATION.
  - Rejected alternatives: MEASUREMENT (symptoms are not measured); source concepts (E2), except for tenesmus; text matching.
  - Common risk: a symptom answer "No" stored as a condition row cannot be negated in v5.4.
- **Template G (signs at ED evaluation, items 36-44 and 59).** Template S, plus MEASUREMENT.measurement_concept_id in the set (not negated, value_as_number not 0) and MEASUREMENT.value_as_concept_id in the set. The numeric vital signs (items 35, 37, 39, 41, 43) are separate eCRF items and are not used, because each row is defined by its categorical item (E11).
- **Template C (comorbidities, items 10-27 and 29; no dates).**
  - Representation: the direct record in CONDITION_OCCURRENCE, or in OBSERVATION with the negation guard, at any date; or OBSERVATION with a history attribute and the disease as value (E4). History attributes: desc 1340204 History of event, 4214956 History of clinical finding in subject (non-standard, accepted unmapped), 762456 Clinical finding present on admission, 46234706 Clinical finding.
  - Never accepted (E5): family-history attributes, negated-history attributes (40481925 No history of clinical finding in subject and its children), and situations such as "Diabetes mellitus excluded" or "No history of diabetes mellitus", which are not descendants of the disease concepts.
  - Time window: none. Comorbidities are undated items, and a CRF ETL dates them on admission.
  - Basis: E1, E3, E4, E5, E6, E11.
  - Common risk: a condition recorded only during the ED episode (for example a new diagnosis) also counts as a comorbidity. There is no ED item that would produce these concepts.

## s3_06 Age 66 or over
- **Representation.** As age.sql: a recorded age (3022304, 3007191, 3023631, 4314456; 0-120, the one closest to the index date), or completed years from the birth date to the index date.
- **Value constraint.** floor(age) of 66 or more (row definition: completed years).
- **Alternatives.** Item 8 "Over 65" as a stored Yes/No was rejected: the definition is based on age, and no standard concept exists for it.
- **Basis.** E6, E11; CDM PERSON.
- **Main risk.** Only the year of birth is known, so the year difference can overstate age by one around the birthday.
- **Confidence.** High.

## s3_07 Sex male
- **Representation.** PERSON.gender_concept_id = 8507 MALE (item 5 = 0).
- **Basis.** CDM PERSON conventions.
- **Main risk.** None of note.
- **Confidence.** High.

## s3_09 Fever (symptom), item 33 = 1
- **Template S.**
- **Concept set.** desc 437663 Fever (386661006) and desc 4011766 Feeling feverish, except desc 4328373 Pyrexia of unknown origin. PUO is a child of Fever, and it is a previous-infection value (item 75 = 14).
- **Alternatives.** I did not use 4178904 Body temperature above reference range, which is the parent of Fever. It is kept for the sign row s3_29, to keep the symptom and the sign apart.
- **Main risk.** If the ETL coded the sign "hyperthermia" (item 36 = 2) as Fever 437663, this row picks it up.
- **Confidence.** Medium-high.

## s3_10 Shortness of breath, item 33 = 3
- **Template S.** desc 312437 Dyspnea (267036007).
- **Main risk.** Low.
- **Confidence.** High.

## s3_11 Cough, item 33 = 2
- **Template S.** desc 254761 Cough (49727002).
- **Confidence.** High.

## s3_12 Abdominal pain, item 33 = 11
- **Template S.** desc 200219 Abdominal pain, except desc of the renal-fossa set: 4167250 Renal pain (a child of Abdominal pain), 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness.
- **Main risk.** Renal colic and ureteric colic stay under abdominal pain; the eCRF item cannot produce them.
- **Confidence.** High.

## s3_13 Vomiting, item 33 = 10
- **Template S.** desc 441408 Vomiting. "Nausea and vomiting" counts for both s3_13 and s3_18, which is correct.
- **Confidence.** High.

## s3_14 Dysuria, item 33 = 5
- **Template S.** desc 197684 Dysuria.
- **Confidence.** High.

## s3_15 Diarrhoea, item 33 = 12
- **Template S.** desc 196523 Diarrhea.
- **Main risk.** Infectious diarrhoea as a site of infection is not under 196523; low risk.
- **Confidence.** High.

## s3_16 Renal fossa pain, item 33 = 8
- **Template S.** desc 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness (renal angle = costovertebral angle, the "fosa renal").
- **Alternatives.** I rejected renal colic, a different clinical entity.
- **Main risk.** The ETL may have chosen another concept (for example back pain). I found no closer SNOMED term.
- **Confidence.** Medium.

## s3_17 Joint pain, item 33 = 16
- **Template S.** desc 77074 Pain of joint.
- **Confidence.** High.

## s3_18 Nausea, item 33 = 9
- **Template S.** desc 31967 Nausea.
- **Confidence.** High.

## s3_19 Skin lesions, item 33 = 13
- **Template S.** desc 4316083 Skin lesion (95324001), except desc of 432250 Infectious disease, 435613 Cellulitis, 201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection, 4029043 Infection of skin, 4029803 Bacterial infection of skin, 133547 Pyoderma and 133566 Necrotizing fasciitis.
- **Why the exclusions.** The vocabulary places Cellulitis of skin, Erysipelas, infected injuries and Scarlet fever under Skin lesion, so without them an SSTI site of infection (s3_84) would count as a skin-lesion symptom. Eruption (140214) stays included.
- **Main risk.** A rash coded as an infectious exanthem is lost.
- **Confidence.** Medium.

## s3_20 Cephalalgia, item 33 = 15
- **Template S.** desc 378253 Headache.
- **Confidence.** High.

## s3_21 Rib pain, item 33 = 4
- **Template S.** desc 4182327 Rib pain.
- **Main risk.** The ETL may have used chest wall pain or pleuritic pain. I did not include them, because chest pain is not rib pain (E11).
- **Confidence.** Medium.

## s3_22 Pollakiuria, item 33 = 6
- **Template S.** desc 4012368 Increased frequency of urination (Observation domain), plus 200843 Finding of frequency of urination exact (the generic parent, a plausible target for "pollakiuria").
- **Main risk.** Low.
- **Confidence.** Medium-high.

## s3_23 Mucous membrane lesions, item 33 = 14
- **Template S.** desc 4077967 Lesion of mucosa, plus 4318379 Disorder of mucous membrane exact.
- **Check.** No comorbidity or site concept is under 4077967 (peptic ulcer, cystitis, pharyngitis and tonsillitis are not). Stomatitis is included, which is appropriate.
- **Alternatives.** I rejected descendants of 4318379, too broad.
- **Confidence.** Medium.

## s3_24 Tenesmus, item 33 = 7
- **Template S.** desc 4120294 Anorectal tenesmus and desc 37205044 Tenesmus of urinary bladder. These are the two "Concept poss_eq to" targets of 4149860 Tenesmus, which is deprecated and has no Maps to. 4279274 Rectal tenesmus maps to 4120294.
- **E2 branch.** condition_source_concept_id or observation_source_concept_id = 4149860, plus 4149860 itself in the concept fields in case it was stored unmapped.
- **Basis.** E1, E2.
- **Main risk.** Low.
- **Confidence.** Medium-high.

## s3_26 Tachycardia, item 38 = 1
- **Template G.** desc 444070 Tachycardia (3424008).
- **Alternatives.** I rejected heart-rate measurements (item 37) with a "High" value, because the row uses item 38 (E11).
- **Main risk.** A history of paroxysmal tachycardia recorded as a condition. The eCRF has no such item, so the risk is low.
- **Confidence.** High.

## s3_27 Hypoxaemia, item 44 = 1
- **Template G.** desc 437390 Hypoxemia, desc 40493512 Oxygen saturation below reference range (Measurement domain, hence the MEASUREMENT branches), desc 4031959 Desaturation of blood, desc 4306572 Hypoxia.
- **Alternatives.** I rejected SpO2 values (item 43, E11).
- **Confidence.** Medium-high.

## s3_28 Hypotension, item 42 = 1
- **Template G.** desc 317002 Low blood pressure. I checked that Shock and Septic shock are not descendants, so item 47 does not leak in. Hemodialysis-associated hypotension is included, which is acceptable.
- **Confidence.** High.

## s3_29 Fever (sign), item 36 = 2 (above 38 C)
- **Template G.**
- **Concept set.** 4178904 Body temperature above reference range, exact (not desc, because Fever is its child). desc 37162916 Hyperthermia (1197782006; 5 descendants, none of them fever).
- **Extra branch.** A Body temperature measurement (3020891 LOINC 8310-5, 4302666 SNOMED) with value 4328749 High, 45876384 High (LOINC), 437663 Fever, 4178904 or 37162916. Item 36 is a three-level temperature category, which maps naturally to a temperature measurement with a qualitative value.
- **Alternatives.** I rejected Fever 437663 as a condition, because that is the symptom row s3_09, and the brief stresses that the two are distinct. I rejected numeric temperature above 38 (item 35 is a separate item; E11).
- **Main risk.** If the ETL coded item 36 = 2 as condition Fever 437663, this row undercounts and s3_09 overcounts.
- **Confidence.** Medium-low.

## s3_30 Tachypnoea, item 40 = 1
- **Template G.** desc 317376 Tachypnea.
- **Confidence.** High.

## s3_31 Altered mental status, item 59 = 1
- **Template G.** desc 436222 Altered mental status (Observation domain; 3 descendants).
- **Alternatives.** I rejected Glasgow Coma Scale categories (item 50 is part of SOFA) and Confusion or Delirium as separate roots, because they are not the item's concept.
- **Main risk.** The ETL chose "Confusion" or "Disorientated". Low-moderate.
- **Confidence.** Medium-high.

## s3_32 Hypothermia, item 36 = 1 (below 36 C)
- **Template G.** desc 435371 Hypothermia, plus 3661548 Body temperature below reference range exact.
- **Extra branch.** A Body temperature measurement (3020891, 4302666) with value 4267416 Low, 45881666 Low (LOINC), 435371 or 3661548.
- **Main risk.** Low.
- **Confidence.** Medium-high.

## s3_34 Diabetes, item 27 = 1 or 2
- **Template C.** desc 201820 Diabetes mellitus and desc 442793 Complication due to diabetes mellitus. Both values (without and with organ damage) count.
- **Main risk.** Gestational diabetes or "diabetes in remission" count; both are rare.
- **Confidence.** High.

## s3_35 Immunosuppression, item 29 = 1
- **Template C.** desc 4242843 Immunosuppression, 4153516 Patient immunocompromised and 433740 Immunodeficiency disorder, except desc 439727 HIV infection and 4267414 AIDS. AIDS is a secondary immunodeficiency in SNOMED, and it is item 24.
- **Alternatives.** I rejected item 30 causes (transplant, chemotherapy, corticosteroids) as proxies, because the row is item 29 Yes (E11) and E6 says not to fill it from neighbouring items.
- **Main risk.** If the ETL recorded only the cause of immunosuppression (item 30) and not item 29 itself, this row undercounts.
- **Confidence.** Medium.

## s3_36 Solid neoplasm, item 20 = 2 or 3
- **Template C.** desc 443392 Malignant neoplastic disease (includes primary and secondary or metastatic), except desc 4147164 Malignant tumor of lymphoid, hemopoietic and related tissue and desc 4189640 Neoplasm of hematopoietic cell type (these are lymphoma and leukaemia, items 22-23). Plus 438112 Neoplastic disease exact, for the item label "Neoplasia".
- **Alternatives.** I rejected desc of 438112, which would add benign neoplasms. Item 21 (ICD10 C00-D49) is a detail of the same patients and maps into the same malignant hierarchy.
- **Main risk.** In-situ or benign D-codes from item 21 are not counted unless the ETL used 438112 for item 20.
- **Confidence.** Medium-high.

## s3_37 Chronic kidney disease, item 19
- **Template C.** desc 46271022 Chronic kidney disease (includes chronic renal failure and end-stage renal disease).
- **Confidence.** High.

## s3_38 Congestive heart failure, item 11
- **Template C.** desc 316139 Heart failure (includes congestive heart failure).
- **Confidence.** High.

## s3_39 Chronic lung disease, item 15
- **Template C.** desc 4186898 Chronic lung disease, 255573 COPD, 317009 Asthma, 256449 Bronchiectasis, 255841 Chronic bronchitis and 4179670 Chronic respiratory insufficiency, plus 4063381 Chronic disease of respiratory system exact.
- **Why 4063381 is exact.** Its descendants include chronic sinusitis, rhinitis, pharyngitis and laryngitis (ENT), which are not lung disease. COPD is not under 4186898 in this release, so it is added explicitly. Asthma is included because the Charlson "chronic pulmonary disease" includes it.
- **Main risk.** The ETL used a concept outside these roots, such as an interstitial lung disease without "chronic" (low).
- **Confidence.** Medium-high.

## s3_40 Cerebrovascular disease, item 13
- **Template C.** desc 381591 Cerebrovascular disease and desc 434056 Late effects of cerebrovascular disease.
- **Confidence.** High.

## s3_41 Peripheral vascular disease, item 12
- **Template C.** desc 321052 Peripheral vascular disease.
- **Confidence.** High.

## s3_42 Dementia, item 14
- **Template C.** desc 4182210 Dementia.
- **Confidence.** High.

## s3_43 Liver disease, item 25 = 1 or 2
- **Template C.** desc 194984 Disease of liver, desc 4212540 Chronic liver disease and desc 4148231 Hereditary hemochromatosis (item 26 lists E83.110), except desc 443392 Malignant neoplastic disease (liver cancer is item 20).
- **Note.** Viral hepatitis (B15-B19) and liver abscess (K75.0) fall under Disease of liver and are in the item 26 value set, so they are included.
- **Main risk.** Congenital cirrhosis (P78.81) not covered unless it is under 194984. A liver abscess that was the site of infection counts too, which follows the item's value set.
- **Confidence.** Medium-high.

## s3_44 Myocardial infarction, item 10
- **Template C.** desc 4329847 Myocardial infarction (includes old MI).
- **Confidence.** High.

## s3_45 Lymphoma, item 22
- **Template C.** desc 432571 Malignant lymphoma (includes Hodgkin's disease, which I checked).
- **Confidence.** High.

## s3_46 Leukaemia, item 23
- **Template C.** desc 317510 Leukemia.
- **Confidence.** High.

## s3_47 Collagenopathy, item 17
- **Template C.** desc 255334 Collagen disease (SLE, polymyalgia rheumatica, Sjogren, MCTD), 134442 Systemic sclerosis, 80809 Rheumatoid arthritis, 80800 Polymyositis and 80182 Dermatomyositis, plus 253549 Disorder of connective tissue exact. This matches the Charlson "connective tissue disease".
- **Alternatives.** I rejected desc of 253549, which is too broad. Vasculitis was not included.
- **Main risk.** The ETL chose a concept such as "Autoimmune disease".
- **Confidence.** Medium.

## s3_48 Peptic ulcer, item 16
- **Template C.** desc 4027663 Peptic ulcer.
- **Confidence.** High.

## s3_49 AIDS, item 24
- **Template C.** desc 4267414 AIDS, plus 439727 Human immunodeficiency virus infection exact (a plausible mapping target for an "AIDS/HIV" item).
- **Alternatives.** I rejected desc of 439727, which would count asymptomatic HIV, contrary to "AIDS" (E11).
- **Main risk.** HIV without AIDS coded as 439727 counts.
- **Confidence.** Medium.

## s3_50 Hemiplegia, item 18
- **Template C.** desc 374022 Hemiplegia.
- **Alternatives.** I rejected hemiparesis and paraplegia, because the item says hemiplegia (E11).
- **Confidence.** Medium-high.

## s3_54 to s3_57 qSOFA = 0, 1, 2, 3 (item 58)
- **Representation.** MEASUREMENT or OBSERVATION value_as_number; one value per patient.
- **Concept set, in priority order.** 1616732 Quick SOFA score (LOINC 96791-9), then 506600 qSOFA (SNOMED 1052121000000102, standard); exact. 506601 and 506602 are non-standard and map to 506600.
- **Value constraints.** Integer 0 to 3. Then the record closest to the index date, then the lowest id (same rule as Charlson and SOFA, G12). Each row tests value = k.
- **Alternatives.** I rejected computing qSOFA from items 39, 41 and 59, because item 58 is recorded (E11). The four rows are mutually exclusive by construction.
- **Main risk.** A qSOFA stored only as a source value or with a local concept.
- **Confidence.** Medium-high.
