# RATIONALE, part 2 of 3: comorbidities and severity (s3_34 to s3_57)

Notation as in RATIONALE_1.md.

## Template C (comorbidity rows s3_34 to s3_50, items 10-27, 29)
- **Representation (E4, G4):** three branches.
  - CONDITION_OCCURRENCE with the condition.
  - OBSERVATION with the condition as `observation_concept_id` and a value that is not negative.
  - OBSERVATION with a history attribute (1340204 History of event, standard; 4214956 History of clinical finding in subject, non-standard) and the condition as `value_as_concept_id`.
  - The vocabulary maps "History of X" concepts to 1340204 plus a 'Maps to value' of X. For example, 4163874 History of myocardial infarction maps to 1340204 with value 4329847.
- **Negations (E5):** the qualifier must not be in NEG. For the attribute branch, the value must not be in NEG or 0, and the string must not be no or false. Absence attributes (4199812 Disorder excluded, 4032324 No history of, family history) are never read, because only the listed attributes are accepted.
- **Window:** none. Charlson comorbidities are history at the ED date, whatever date the ETL gives them (E4, E10).
- **Checks against other items (G1):** each set was compared with the infection set (desc 432250 plus all site sets; 9,411 concepts). The overlaps are only combination concepts, for example "Left ventricular failure with sepsis", "Intracranial septic thrombophlebitis", "Dementia with AIDS" and "Gastric ulcer caused by Helicobacter pylori". Those are not plausible targets for the site or previous-infection items, so no infection subtraction is applied (E7). Exceptions are noted per row.
- **Common risk:** comorbidity coded only through the Charlson total (item 28), with no item-level record. Then the rows are empty. Rows cannot be derived from the total (E6).

## s3_34 Diabetes (item 27 = 1 or 2)
- **Template C.** desc(201820 Diabetes mellitus; 132 concepts, includes "with complications"). Both values count. Confidence: high.

## s3_35 Immunosuppression (item 29)
- **Template C.** desc(4242843 Immunosuppression, 433740 Immunodeficiency disorder, 4157007 Patient immunosuppressed, 4153516 Patient immunocompromised) minus desc(439727 HIV infection) and desc(4267414 AIDS), because AIDS is item 24.
- **Alternatives:** four natural targets for "inmunosupresión"; no other item maps there.
- **Rejected:** the causes in item 30 (transplant, corticosteroids, chemotherapy, ...). They are attributes of item 29, not the item itself (E3, E11).
- **Risk:** the item stored only as a cause (for example 4314777 Immunosuppressive therapy). Confidence: medium.

## s3_36 Neoplasia, solid (item 20 = 2 or 3)
- **Template C.** desc(438112 Neoplastic disease, 443392 Malignant neoplastic disease, 432851 Metastatic malignant neoplasm), minus the haematological desc(4147164 Malignant tumor of lymphoid hemopoietic and related tissue, 4212328 Neoplasm affecting hematopoietic structure, 4079147 Lymphoproliferative disorder, 437233 Multiple myeloma, 432571 Malignant lymphoma, 317510 Leukemia).
- Also MEASUREMENT desc(36769180 Metastasis, Cancer Modifier) that is not negated.
- **Why "Neoplastic disease" and not only malignant:** item 21 (cancer type) allows ICD-10 D00-D49 (in situ, benign, uncertain), so the type record of a solid-neoplasm patient can be non-malignant.
- **Why the haematological subtraction:** lymphoma and leukaemia are separate items (22, 23), and item 20 is only for solid tumours.
- **Risk:** item 21 coded C81-C96 for a solid-neoplasm patient (then it is not counted from that record; the item-20 record still counts). Confidence: medium-high.

## s3_37 Chronic kidney disease (item 19)
- **Template C.** desc(46271022 Chronic kidney disease; includes end-stage renal disease). No overlap with infections.
- **Rejected:** dialysis dependence, which is items 66 and 67. Confidence: high.

## s3_38 Congestive heart failure (item 11)
- **Template C.** desc(316139 Heart failure). It contains 319835 Congestive heart failure; Charlson "CHF" is clinically any heart failure. Confidence: high.

## s3_39 Chronic lung disease (item 15)
- **Template C.** desc(4186898 Chronic lung disease, 255573 COPD) plus 4063381 Chronic disease of respiratory system (exact; its descendants include upper-airway disorders).
- **Rejected:** asthma as a separate root.
- **Risk:** an ETL mapping to Asthma or Bronchiectasis outside 4186898. Confidence: medium.

## s3_40 Cerebrovascular disease (item 13)
- **Template C.** desc(381591 Cerebrovascular disease). Confidence: high.

## s3_41 Peripheral vascular disease (item 12)
- **Template C.** desc(321052 Peripheral vascular disease). No overlap with cardiovascular infection concepts (checked). Confidence: high.

## s3_42 Dementia (item 14)
- **Template C.** desc(4182210 Dementia). Confidence: high.

## s3_43 Liver disease (item 25 = 1 or 2)
- **Template C.** desc(194984 Disease of liver) plus desc(4291005 Viral hepatitis). Item 26 lists K70-K77 and B15-B19, and viral hepatitis is not under Disease of liver in every branch.
- **Risk:** desc(194984) contains liver abscess and other infective liver disorders (161 infection overlaps). These are not plausible targets for the site item (intra-abdominal goes to 4028062). Confidence: medium-high.

## s3_44 Myocardial infarction (item 10)
- **Template C.** desc(4329847 Myocardial infarction; includes 314666 Old myocardial infarction, the natural history target). Confidence: high.

## s3_45 Lymphoma (item 22)
- **Template C.** desc(432571 Malignant lymphoma; includes Hodgkin and non-Hodgkin). Confidence: high.

## s3_46 Leukaemia (item 23)
- **Template C.** desc(317510 Leukemia). Confidence: high.

## s3_47 Collagenopathy (item 17)
- **Template C.** desc(255334 Collagen disease; its children are SLE, Sjogren, mixed connective tissue disease and polymyalgia rheumatica) plus desc(134442 Systemic sclerosis) and desc(80809 Rheumatoid arthritis). These are the classic collagen vascular diseases outside 255334, and no other item maps there (E7).
- **Rejected:** 253549 Disorder of connective tissue, which is too broad (Marfan, Ehlers-Danlos).
- **Risk:** dermatomyositis or vasculitis coded alone. Confidence: medium.

## s3_48 Peptic ulcer (item 16)
- **Template C.** desc(4027663 Peptic ulcer). Confidence: high.

## s3_49 AIDS (item 24)
- **Template C.** desc(4267414 AIDS) plus desc(439727 HIV infection). An ETL may code the Charlson "AIDS" item as HIV disease, and no other item produces HIV concepts. Previous infections (item 75) are bacterial and site syndromes, and HIV is subtracted from them in s3_61.
- **Risk:** HIV without AIDS is counted (Charlson AIDS is stricter). Confidence: medium.

## s3_50 Hemiplegia (item 18)
- **Template C.** desc(374022 Hemiplegia).
- **Rejected:** paraplegia (not in the item label).
- **Risk:** hemiplegia due to stroke coded only as cerebrovascular disease. Confidence: high.

## s3_51 Charlson index
- Implemented in charlson.sql; see RATIONALE_1. The interface gives at most one value per patient.

## s3_53 SOFA
- Implemented in sofa.sql; see RATIONALE_1. Patients without a value are absent.

## s3_54 to s3_57 qSOFA = 0, 1, 2, 3 (item 58)
- **Concepts:** 1616732 Quick SOFA score (LOINC 96791-9) first, then 506600 qSOFA (SNOMED). These are the only standard qSOFA concepts.
- **Representation:** `value_as_number` in MEASUREMENT or OBSERVATION, with numeric source text accepted. One value per patient, chosen by preferred concept, then earliest date, then lowest id (G12). Each row tests equality with 0, 1, 2 or 3.
- **Rejected:** computing qSOFA from the components (altered mental status, respiratory rate, systolic BP). The row is item 58, and E6 applies.
- **Risk:** values stored as answer concepts rather than numbers. Confidence: medium-high.
