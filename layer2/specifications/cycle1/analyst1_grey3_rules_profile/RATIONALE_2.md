# RATIONALE, part 2: rows s3_34 to s3_65

Comorbidity template (s3_34 to s3_50): G4 findings (CONDITION_OCCURRENCE; OBSERVATION attribute, non-negated per G5)
plus history rows (observation_concept_id 1340204 History of event or 40770405 History of Procedure with the item as
value, qualifier not negated); no time window (the items describe the patient's baseline). Basis common to all: E1, E3,
E4, E5; CDM CONDITION_OCCURRENCE (history goes to OBSERVATION). Negated history (40481925, 4189457, "No history of X"
concepts) is never counted because those concepts are not in any set.

## s3_34 Diabetes
- Representation: comorbidity template; desc 201820 Diabetes mellitus (both values 1 and 2 of item 27 count; complicated
  diabetes concepts are descendants).
- Alternatives: separate sets for values 1 and 2 not needed (the row joins them).
- Basis: common basis; rows.csv.
- Main risk: low; target-organ damage coded only as the complication outside desc 201820.
- Confidence: medium.

## s3_35 Immunosuppression
- Representation: comorbidity template; desc 4242843 Immunosuppression, desc 4153516 Patient immunocompromised,
  433740 Immunodeficiency disorder (exact: its descendants include specific immunodeficiencies that are not the
  Yes/No item).
- Alternatives: the causes of item 30 (transplant, neutropenia, corticosteroids, chemotherapy, radiotherapy) rejected:
  they are recorded only for item 29 Yes and the same concepts can come from other sources (E7).
- Basis: common basis; data dictionary items 29 and 30.
- Main risk: the ETL may record item 29 only through the cause (item 30); those patients would be missed.
- Confidence: low.

## s3_36 Neoplasia (solid)
- Representation: comorbidity template; desc 438112 Neoplastic disease minus desc of the haematological sets 4189640
  Neoplasm of hematopoietic cell type, 4147164 Malignant tumor of lymphoid hemopoietic and related tissue, 4212328
  Neoplasm affecting hematopoietic structure, 4173971 Lymphoreticular tumor, 432571 Malignant lymphoma, 317510
  Leukemia (rows s3_45 and s3_46).
- Alternatives: malignant neoplasms only rejected: item 21 includes ICD-10 D00 to D49 (in situ, benign, uncertain
  behaviour). Metastatic and non-metastatic both count (item 20 = 2 or 3).
- Basis: common basis; data dictionary items 20 and 21; G3.
- Main risk: benign neoplasms recorded for other reasons are counted; a solid tumour coded only with a haematological
  concept is lost.
- Confidence: medium.

## s3_37 Chronic kidney disease
- Representation: comorbidity template; desc 46271022 Chronic kidney disease.
- Alternatives: dialysis concepts rejected (separate items 66 and 67).
- Basis: common basis.
- Main risk: renal failure coded without "chronic" (outside the set).
- Confidence: medium.

## s3_38 Congestive heart failure
- Representation: comorbidity template; desc 316139 Heart failure (includes 319835 Congestive heart failure).
- Alternatives: 319835 alone rejected (the Charlson item covers heart failure in general).
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_39 Chronic lung disease
- Representation: comorbidity template; desc 4186898 Chronic lung disease and desc 255573 Chronic obstructive lung
  disease.
- Alternatives: asthma and other chronic respiratory disorders outside these hierarchies not added (E7).
- Basis: common basis.
- Main risk: asthma or bronchiectasis coded alone would be missed.
- Confidence: medium.

## s3_40 Cerebrovascular disease
- Representation: comorbidity template; desc 381591 Cerebrovascular disease.
- Alternatives: none needed.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_41 Peripheral vascular disease
- Representation: comorbidity template; desc 321052 Peripheral vascular disease.
- Alternatives: none needed.
- Basis: common basis.
- Main risk: aortic disease coded outside the set.
- Confidence: medium.

## s3_42 Dementia
- Representation: comorbidity template; desc 4182210 Dementia.
- Alternatives: none needed.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_43 Liver disease
- Representation: comorbidity template; desc 194984 Disease of liver (values 1 and 2 of item 25; item 26 types K70 to
  K77 and viral hepatitis are liver diseases).
- Alternatives: severity split not needed.
- Basis: common basis; data dictionary items 25 and 26.
- Main risk: item 26 codes outside the liver hierarchy (for example E83.110) recorded alone.
- Confidence: medium.

## s3_44 Myocardial infarction
- Representation: comorbidity template; desc 4329847 Myocardial infarction (includes 314666 Old myocardial infarction).
- Alternatives: none needed.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_45 Lymphoma
- Representation: comorbidity template; desc 432571 Malignant lymphoma.
- Alternatives: none needed.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_46 Leukaemia
- Representation: comorbidity template; desc 317510 Leukemia.
- Alternatives: none needed.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_47 Collagenopathy
- Representation: comorbidity template; desc 255334 Collagen disease plus 253549 Disorder of connective tissue (exact).
- Alternatives: desc 253549 rejected (far broader than "collagenopathy"; E1 prefers the precise ancestor).
- Basis: common basis; E1.
- Main risk: a specific connective tissue disease outside desc 255334 (for example rheumatoid arthritis) coded alone.
- Confidence: low.

## s3_48 Peptic ulcer
- Representation: comorbidity template; desc 4027663 Peptic ulcer.
- Alternatives: none needed.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_49 AIDS
- Representation: comorbidity template; desc 4267414 AIDS.
- Alternatives: 439727 Human immunodeficiency virus infection rejected (the item is AIDS; E11).
- Basis: common basis; E11.
- Main risk: the ETL maps the item to HIV infection.
- Confidence: medium.

## s3_50 Hemiplegia
- Representation: comorbidity template; desc 374022 Hemiplegia.
- Alternatives: hemiparesis or paraplegia not added (E7).
- Basis: common basis.
- Main risk: hemiparesis coded instead.
- Confidence: medium.

## qSOFA rows (s3_54 to s3_57), shared description
- Representation: value_as_number of 1616732 Quick SOFA score (LOINC) or 506600 qSOFA (SNOMED), in MEASUREMENT or
  OBSERVATION, values 0 to 3 only; one value per patient (G13: record closest to the index date, then highest value);
  each row keeps the patients whose value equals its number.
- Alternatives: recomputing qSOFA from items 39, 41 and 59 rejected (item 58 is the recorded number; E11).
- Basis: E1, E11; CDM MEASUREMENT.
- Main risk: another qSOFA concept, or several records with different values for the same patient.

## s3_54 qSOFA 0
- As the shared description, value = 0. Extra risk: patients without a record are not counted here.
- Confidence: medium.

## s3_55 qSOFA 1
- As the shared description, value = 1.
- Confidence: medium.

## s3_56 qSOFA 2
- As the shared description, value = 2.
- Confidence: medium.

## s3_57 qSOFA 3
- As the shared description, value = 3.
- Confidence: medium.

## s3_59 Hospital admission < last 12 months
- Representation: OBSERVATION with attribute desc 8715 Hospital admission, desc 4205408 Inpatient stay or 3019044
  History of Hospitalization (non-negated), or history rows with those values; no date restriction (G11).
- Alternatives: earlier inpatient visits in VISIT_OCCURRENCE rejected (the item has no date and a visit needs one; E7);
  PROCEDURE_OCCURRENCE rejected (Observation domain); 4138933 ICU admission is not a descendant of 8715 and stays in
  s3_71.
- Basis: E1, E3, E4, E5, E7, E11; CDM OBSERVATION.
- Main risk: the ETL may use the broader 4128596 Admission to establishment or a custom concept.
- Confidence: medium.

## s3_60 Antibiotics < last 3 months
- Representation: DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id in desc 21602795 ANTIINFECTIVES FOR
  SYSTEMIC USE, except the ED empirical treatment (G2 drug rule); or OBSERVATION 1340204, 40770405 or 3021806 History of
  Medication use with the drug as value, qualifier not negated; any record dated more than 365 days after the index
  date excluded.
- Alternatives: re-checking the 3-month window rejected (rows.csv says it is not re-checked; E11); separating previous
  and empirical drugs by visit only rejected (G2 revision: previous antibiotics recorded during the ED visit keep their
  own date, item 88).
- Basis: rows.csv; data dictionary items 88, 89, 92 (ATC J coding); E2 (source concept field for ATC), E10, E11.
- Main risk: a previous antibiotic dated on the index date is taken as the empirical treatment; an empirical antibiotic
  stored with a date other than the index date is taken as previous.
- Confidence: medium.

## s3_61 Infection < last 12 months
- Representation: infection set = desc 432250 Infectious disease, 4328373 Pyrexia of unknown origin (item 75 = 14),
  195588 Cystitis, 198199 Pyelonephritis, 195856 Cholangitis (not under 432250), minus desc 132797 Sepsis, 196236 Septic
  shock (index episode items 46 and 47), 4291005 Viral hepatitis, 439727 HIV infection, 4267414 AIDS (comorbidity items
  24 and 26). Counted from CONDITION_OCCURRENCE or non-negated OBSERVATION records that are not in the index episode
  (G2), and from history rows with an infection value; no date restriction.
- Alternatives: requiring a culture or organism rejected (the row needs only item 75); a 12-month window rejected
  (rows.csv: no date restriction).
- Basis: rows.csv; data dictionary items 74 and 75; E4, E5, E10, E11; G2.
- Main risk: a previous infection dated on the index date is taken as the site of infection of the episode; other
  infectious comorbidities recorded outside the episode are counted.
- Confidence: medium.

## s3_62 Hospital admission < last month
- Representation: the s3_59 records; a patient counts when a record is dated 1 to 31 days before the index date, or when
  the patient has two or more distinct qualifying records (items 60 and 61 both recorded with the same concept).
- Alternatives: the s3_59 set alone rejected (it cannot tell item 61 from item 60); a "last month" concept does not
  exist in the vocabulary.
- Basis: E11 (item 61 is a separate row); E6 (no date is imputed by the query).
- Main risk: the ETL may merge items 60 and 61 into one record, or encode the window in a field not read here; a single
  record of item 60 dated 1 to 31 days before the index date is a false positive.
- Confidence: low.

## s3_63 Venous catheter
- Representation: devices desc 4124377 Venous catheter, desc 4179206 Central venous catheter; procedures desc 4214115
  Catheterization of vein, desc 4052413 Central venous cannula insertion, desc 4322380 Insertion of peripherally
  inserted central catheter; PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE, OBSERVATION (non-negated) and history rows
  ("Central venous catheter in situ" maps to 1340204 with value 4052413).
- Alternatives: none rejected beyond G4.
- Basis: E1, E4, E5; CDM DEVICE_EXPOSURE, PROCEDURE_OCCURRENCE; VOCABULARY_LOG ("in situ" mappings).
- Main risk: a dialysis catheter or port coded under another hierarchy.
- Confidence: medium.

## s3_64 Other indwelling devices
- Representation: exact concepts 37204303 Insertion procedure, 4164278 Catheterization, 4169265 Device, 4060422
  Catheter, in the same tables as s3_63 ("Device in situ" maps to 1340204 with value 37204303).
- Alternatives: descendants rejected (they contain the specific device rows and every device).
- Basis: E1, E4, E7; VOCABULARY_LOG.
- Main risk: the ETL codes the item with a specific device (pacemaker, stent) that is not in the exact set.
- Confidence: low.

## s3_65 Ambulatory invasive procedures < last month
- Representation: PROCEDURE_OCCURRENCE or history rows with desc 4155973 Outpatient procedure, desc 4004517 Ambulatory
  surgery, or 4322976 Procedure (exact; the standard target of the upgraded 405808008 Invasive procedure); no date
  restriction (G11).
- Alternatives: descendants of 4322976 rejected (all procedures).
- Basis: E1, E2 (the item's natural concept 405808008 is non-standard and maps to 4322976), E7.
- Main risk: any generic "Procedure" record is counted; a specific procedure concept would be missed.
- Confidence: low.
