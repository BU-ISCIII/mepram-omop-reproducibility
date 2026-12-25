# RATIONALE, part 1: non-row files and rows s3_06 to s3_32

Abbreviations: "desc" = the concept and its descendants (concept_ancestor); "G" = global decision in ASSUMPTIONS.md;
"E" = expert practice. Symptom template (s3_09 to s3_24) = G4 findings + symptom-question attributes, non-negated (G5),
no time window. Sign template (s3_26 to s3_32) = G4 findings, non-negated, no time window.

## cohort.sql
- Representation: all PERSON rows (G1). index_date per G1. sepsis = 1 when a CONDITION_OCCURRENCE has
  condition_concept_id in desc 132797 Sepsis minus desc 196236 Septic shock, or a non-negated OBSERVATION has that
  attribute. bc_positive = 1 when the patient has at least one isolate (G7, G2 culture rule, G8 A/B/C).
- Alternatives: septic shock as sepsis rejected (item 47 is separate and not used for the groups; BRIEF section 3);
  sepsis derived from SOFA rejected (the group is the recorded diagnosis, E11); generic cultures without a blood
  specimen rejected (E9).
- Basis: BRIEF section 3; E1, E5, E8, E9, E10; CDM CONDITION_OCCURRENCE, MEASUREMENT, SPECIMEN.
- Main risk: the ETL may store item 46 under a concept outside desc 132797, or blood cultures with a generic test and no
  specimen link (BC+ missed).
- Confidence: medium.

## age.sql
- Representation: G14 (recorded age concept closest to the index date, else completed years from the date of birth).
- Alternatives: year difference only rejected (not completed years).
- Basis: data dictionary item 4 (age on admission); CDM PERSON; E6 for missing birth month and day.
- Main risk: imputed birth month and day shift age by one year for some patients.
- Confidence: high.

## charlson.sql
- Representation: value_as_number of 42538860 Charlson Comorbidity Index (preferred) or 715970 Age-adjusted Charlson
  comorbidity Index, in MEASUREMENT or OBSERVATION; one value per patient (G13).
- Alternatives: computing the index from the comorbidity rows rejected (item 28 is a recorded number; E11).
- Basis: E1, E11; CDM MEASUREMENT; vocabulary (no LOINC Charlson concept found).
- Main risk: the ETL stores item 28 under another concept or as value_as_concept_id.
- Confidence: medium.

## sofa.sql
- Representation: value_as_number of 36684937 Sequential Organ Failure Assessment or 1616852 SOFA Total Score, else
  1616328 Sequential Organ Failure Assessment SOFA (LOINC panel), MEASUREMENT or OBSERVATION; closest to the index
  date (G13); patients without a value are not returned (rows.csv s3_53).
- Alternatives: sum of the components (items 49 to 54) rejected (item 48 is the recorded score; E7, E11).
- Basis: E1, E11; CDM MEASUREMENT.
- Main risk: another SOFA concept, or components stored without the total.
- Confidence: medium.

## isolates.sql
- Representation: isolates per G7, G2 (culture rule) and G8; organism_concept_id from the culture value or the linked
  organism record; aetiology per G9; mdro per G10 (own MDRO value or linked MDRO record).
- Alternatives: organisms found anywhere for the patient rejected (link rule, E8); cultures of other specimens or
  previous infections rejected (E9, G2).
- Basis: BRIEF section 3 (one isolate per blood culture record with item 95 Yes); E5, E8, E9; CDM MEASUREMENT,
  SPECIMEN, FACT_RELATIONSHIP.
- Main risk: organism or MDRO flag stored in a way not linked to the culture (lost), or a structure in which the
  positive flag and the organism are both separate records linked only through the specimen.
- Confidence: medium for counts and aetiology, low for mdro.

## phenotypes.sql
- Representation: for each isolate (same ids as isolates.sql), susceptibility measurements linked to the culture or to
  the organism record (G6) whose concept is under the LOINC hierarchy concepts of G10 and whose result is not
  Susceptible, Intermediate or a negation; phenotype = code 1 to 12 of item 99.
- Alternatives: phenotype as a coded value of an MDRO observation (no standard concept names the 12 phenotypes, so it
  cannot be read; E1); text matching rejected (E1).
- Basis: data dictionary item 99; E1, E3, E8; CDM MEASUREMENT.
- Main risk: the ETL may represent "phenotype marked" with a custom or non-standard concept, which would leave the
  table empty.
- Confidence: low.

## s3_06 Over 65
- Representation: age.sql logic (G14) with age >= 66 completed years.
- Alternatives: an "aged over 65" observation rejected (age is derived from item 4; E7).
- Basis: rows.csv (66 or more completed years); E11.
- Main risk: as age.sql.
- Confidence: high.

## s3_07 Men
- Representation: PERSON.gender_concept_id = 8507 MALE.
- Alternatives: none needed (CDM PERSON convention).
- Basis: data dictionary item 5; CDM PERSON.
- Main risk: none material.
- Confidence: high.

## s3_09 Fever (symptom)
- Representation: symptom template; desc 437663 Fever minus desc 4260205 Hyperpyrexia, 37162916 Hyperthermia (sign
  row s3_29) and 4328373 Pyrexia of unknown origin (previous-infection syndrome, item 75 = 14).
- Alternatives: temperature measurements (item 35) rejected (the row is the reported symptom; E11).
- Basis: E1, E3, E5, E11; data dictionary items 33, 36, 75.
- Main risk: the ETL may code the symptom and the hyperthermia sign with the same concept.
- Confidence: medium.

## s3_10 Shortness of breath
- Representation: symptom template; desc 312437 Dyspnea.
- Alternatives: none (standard concept named after the item).
- Basis: E1, E3, E5.
- Main risk: a respiratory-distress concept outside desc 312437.
- Confidence: medium.

## s3_11 Cough
- Representation: symptom template; desc 254761 Cough.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_12 Abdominal pain
- Representation: symptom template; desc 200219 Abdominal pain minus desc 4167250 Renal pain, 4012551 Renal angle
  pain, 4152353 Loin pain, 4090433 Flank pain (row s3_16).
- Alternatives: keeping the overlap rejected (two different items of item 33).
- Basis: E1, G3.
- Main risk: renal fossa pain coded as plain abdominal pain (then counted here, not in s3_16).
- Confidence: medium.

## s3_13 Vomiting
- Representation: symptom template; desc 441408 Vomiting.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_14 Dysuria
- Representation: symptom template; desc 197684 Dysuria.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_15 Diarrhoea
- Representation: symptom template; desc 196523 Diarrhea.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_16 Pain in the renal fossa
- Representation: symptom template; desc 4167250 Renal pain, 4012551 Renal angle pain, 4152353 Loin pain, 4090433
  Flank pain.
- Alternatives: one concept only rejected (no SNOMED concept named "renal fossa"; the four are the clinical
  equivalents).
- Basis: E1; VOCABULARY_LOG.
- Main risk: the ETL picks a concept outside the four hierarchies.
- Confidence: medium.

## s3_17 Joint pain
- Representation: symptom template; desc 77074 Pain of joint.
- Alternatives: arthritis concepts rejected (a disorder, not the symptom).
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_18 Nausea
- Representation: symptom template; desc 31967 Nausea.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_19 Skin lesions
- Representation: symptom template; desc 4316083 Skin lesion minus desc 432250 Infectious disease and 438112
  Neoplastic disease (sites of infection and comorbidities).
- Alternatives: "eruption" or "rash" hierarchies not added (E7; descendants of 4316083 already include the lesion
  types).
- Basis: E1, E7, G3.
- Main risk: the ETL may code the item as a rash concept outside desc 4316083.
- Confidence: low.

## s3_20 Cephalalgia
- Representation: symptom template; desc 378253 Headache.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_21 Rib pain
- Representation: symptom template; desc 4182327 Rib pain.
- Alternatives: chest wall pain or pleuritic pain rejected (broader than the item; E7).
- Basis: E1, E7.
- Main risk: the ETL may map "rib pain" to chest pain.
- Confidence: medium.

## s3_22 Pollakiuria
- Representation: symptom template; desc 4012368 Increased frequency of urination.
- Alternatives: none.
- Basis: E1, E3, E5.
- Main risk: low.
- Confidence: medium.

## s3_23 Mucous membranes lesions
- Representation: symptom template; desc 4318379 Disorder of mucous membrane, 442121 Mucosal ulcer, 37016130 Lesion of
  oral mucosa, minus desc 432250 and 438112.
- Alternatives: no SNOMED concept named "mucous membrane lesion" exists; the three ancestors cover lesions and ulcers.
- Basis: E1, E7.
- Main risk: low specificity of the item; the ETL may choose another concept.
- Confidence: low.

## s3_24 Tenesmus
- Representation: symptom template; desc 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder; plus
  condition_source_concept_id or observation_source_concept_id = 4149860 Tenesmus with standard concept_id 0 (G12).
- Alternatives: text matching rejected (E1).
- Basis: E2 (4149860 is non-standard, no valid single 'Maps to').
- Main risk: the ETL may map 4149860 to 0 without keeping the source concept.
- Confidence: medium.

## s3_26 Tachycardia
- Representation: sign template; desc 444070 Tachycardia.
- Alternatives: heart rate > 90 from item 37 rejected (the row is item 38; E11).
- Basis: E1, E5, E11.
- Main risk: the item stored only as a Yes/No answer to a non-finding attribute.
- Confidence: medium.

## s3_27 Hypoxaemia
- Representation: sign template; desc 437390 Hypoxemia.
- Alternatives: SpO2 threshold from item 43 rejected (E11).
- Basis: E1, E5, E11.
- Main risk: as s3_26.
- Confidence: medium.

## s3_28 Hypotension
- Representation: sign template; desc 317002 Low blood pressure.
- Alternatives: blood pressure threshold from item 41 rejected (E11).
- Basis: E1, E5, E11.
- Main risk: as s3_26.
- Confidence: medium.

## s3_29 Fever (sign, hyperthermia > 38 C)
- Representation: sign template; desc 37162916 Hyperthermia and 4260205 Hyperpyrexia, 4178904 Body temperature above
  reference range (exact; its descendant 437663 Fever is the symptom row); plus body temperature records (desc 3020891
  Body temperature, desc 4302666 Body temperature, 45771331 Temperature) in MEASUREMENT or OBSERVATION whose value is
  in that set or is High (4328749, 45876384), Above reference range (4084765) or Abnormally high (4155142).
- Alternatives: numeric threshold > 38 on item 35 rejected (the row is item 36 = 2; E11).
- Basis: E1, E3, E11; data dictionary item 36 (three-valued item: the value may be stored on a temperature attribute).
- Main risk: the ETL may code item 36 = 2 as 437663 Fever (then counted in s3_09 only).
- Confidence: medium.

## s3_30 Tachypnoea
- Representation: sign template; desc 317376 Tachypnea.
- Alternatives: respiratory rate threshold rejected (E11).
- Basis: E1, E5, E11.
- Main risk: as s3_26.
- Confidence: medium.

## s3_31 Altered mental status
- Representation: sign template; desc 436222 Altered mental status.
- Alternatives: Glasgow score threshold rejected (E11).
- Basis: E1, E5, E11.
- Main risk: as s3_26.
- Confidence: medium.

## s3_32 Hypothermia (< 36 C)
- Representation: sign template; desc 3661548 Body temperature below reference range (includes 435371 Hypothermia);
  plus body temperature records (as s3_29) whose value is in that set or is Low (4267416, 45881666), Below reference
  range (4083207) or Abnormally low (4155143).
- Alternatives: numeric threshold rejected (E11).
- Basis: E1, E3, E11; data dictionary item 36.
- Main risk: as s3_29.
- Confidence: medium.
