# RATIONALE, part 2 of 3: rows s3_26 to s3_57

Terms (D, exact, guard, index date, link graph) are defined at the top of RATIONALE_1.md.

## Sign rows s3_26 to s3_32 (shared pattern)
- **Representation:** a CONDITION_OCCURRENCE.condition_concept_id in the set, or an OBSERVATION.observation_concept_id in the set with the guard (E3, E5).
- **Temperature branch (s3_29 and s3_32 only):** a MEASUREMENT or OBSERVATION whose concept is a temperature concept and whose value_as_concept_id is a high or low category.
  - Temperature concepts: D of 3020891 Body temperature (LOINC), 4302666 Body temperature (SNOMED), 3006322 and 4218834 Oral temperature, 4174894 Core body temperature, and 45771331 Temperature.
- **Time window:** none. The signs belong to the ED evaluation, and no other form records them.
- **Alternatives rejected:**
  - Using a numeric threshold on value_as_number (for example > 38 °C). Item 36 is a category, not a reading, and a measured value is a different variable (E7, E11).
  - Text matching (E1).
- **Basis:** E1, E3, E5, E11.

### s3_26 Tachycardia
- **Concept set:** D(444070 Tachycardia).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** a heart-rate measurement with no categorical value is not counted.
- **Confidence:** high.

### s3_27 Hypoxaemia
- **Concept set:** D(437390 Hypoxemia).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** an SpO2 measurement with no categorical value.
- **Confidence:** high.

### s3_28 Hypotension
- **Concept set:** D(317002 Low blood pressure).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** a shock concept used instead.
- **Confidence:** high.

### s3_29 Fever (sign, hyperthermia > 38 °C)
- **Concept set:** exact 4178904 Body temperature above reference range; D(37162916 Hyperthermia); D(4260205 Hyperpyrexia).
- **Temperature branch values:** 4178904, 37162916, 4260205, 437663 Fever, 45879562 Hyperthermia (LOINC answer), 4328749 High, 45876384 High, 4084765 Above reference range, 4155142 Abnormally high, 1620380 Elevated.
- **Descendants:** 4178904 is exact, because its descendants include 437663 Fever, which is the symptom row s3_09. The other concepts take descendants.
- **Value constraints:** guard; the category value in the temperature branch.
- **Alternatives:** 437663 Fever as a condition concept is left to the symptom row. The rows file says the sign row is distinct from the symptom row.
- **Main risk:** the ETL may have coded the sign with 437663 Fever, in which case this row undercounts and s3_09 overcounts.
- **Confidence:** medium-low.

### s3_30 Tachypnoea
- **Concept set:** D(317376 Tachypnea).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** a respiratory-rate measurement with no category.
- **Confidence:** high.

### s3_31 Altered mental status
- **Concept set:** D(436222 Altered mental status).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** coding as confusion, delirium or a GCS score, which are outside the set.
- **Confidence:** medium.

### s3_32 Hypothermia (< 36 °C)
- **Concept set:** D(435371 Hypothermia); exact 3661548 Body temperature below reference range.
- **Temperature branch values:** 435371, 3661548, 4267416 Low, 45881666 Low, 4083207 Below reference range, 4155143 Abnormally low, 4053347 Decreased, 1990315 Decreased.
- **Descendants:** yes for 435371; exact for 3661548.
- **Value constraints:** guard; the category value in the temperature branch.
- **Main risk:** accidental (environmental) hypothermia concepts are included because they sit under 435371.
- **Confidence:** medium.

## Comorbidity rows s3_34 to s3_50 (shared pattern)
- **Representation:** three branches.
  - A CONDITION_OCCURRENCE.condition_concept_id in the set.
  - An OBSERVATION.observation_concept_id in the set, with the guard.
  - A history branch: OBSERVATION.observation_concept_id in D(1340204 History of event), with value_as_concept_id in the set and the guard on qualifier, number and string (E4). The current vocabulary maps "History of X" codes to 1340204, with "Maps to value" X.
- **Time window:** none. Comorbidities are permanent states.
- **Alternatives rejected:**
  - Inferring comorbidities from drugs, such as insulin for diabetes (E6, E7).
  - Text matching (E1).
- **Basis:** E1, E3, E4, E5, E6, E11.

### s3_34 Diabetes
- **Concept set:** D(201820 Diabetes mellitus).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** gestational or drug-induced diabetes counted.
- **Confidence:** high.

### s3_35 Immunosuppression
- **Concept set:** D of 4242843 Immunosuppression, 433740 Immunodeficiency disorder and 4153516 Patient immunocompromised, minus D(439727 Human immunodeficiency virus infection) and D(4267414 AIDS). AIDS is under 433740 and belongs to s3_49.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** the ETL may have recorded immunosuppressive treatment as a drug only, which this row does not count (E6).
- **Confidence:** medium.

### s3_36 Neoplasia (solid)
- **Concept set:** D(438112 Neoplastic disease), minus D(432571 Malignant lymphoma) and D(317510 Leukemia). Those are rows s3_45 and s3_46.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** benign neoplasms are included because they sit under 438112. A narrower "malignant" parent would lose neoplasms of uncertain behaviour.
- **Confidence:** medium.

### s3_37 Chronic kidney disease
- **Concept set:** D(46271022 Chronic kidney disease). Checked: chronic renal failure, ESRD and chronic renal insufficiency are descendants.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_38 Congestive heart failure
- **Concept set:** D(316139 Heart failure).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_39 Chronic lung disease
- **Concept set:** D(4063381 Chronic disease of respiratory system) and D(4186898 Chronic lung disease). Checked: 4186898 is under 4063381.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** chronic upper-airway disease, such as chronic sinusitis, is included.
- **Confidence:** medium.

### s3_40 Cerebrovascular disease
- **Concept set:** D(381591 Cerebrovascular disease).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_41 Peripheral vascular disease
- **Concept set:** D(321052 Peripheral vascular disease). Checked: peripheral arterial disease is a descendant.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** venous disease under PVD is counted.
- **Confidence:** high.

### s3_42 Dementia
- **Concept set:** D(4182210 Dementia).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_43 Liver disease
- **Concept set:** D(194984 Disease of liver) and D(4148231 Hereditary hemochromatosis). Hemochromatosis is not under 194984. Viral hepatitis and chronic viral hepatitis are under 194984.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** acute or transient liver conditions are counted.
- **Confidence:** medium.

### s3_44 Myocardial infarction
- **Concept set:** D(4329847 Myocardial infarction). Old MI is a descendant.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_45 Lymphoma
- **Concept set:** D(432571 Malignant lymphoma).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_46 Leukaemia
- **Concept set:** D(317510 Leukemia).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_47 Collagenopathy
- **Concept set:** D(255334 Collagen disease); exact 253549 Disorder of connective tissue.
- **Descendants:** yes for 255334; exact for 253549, whose descendants are far broader.
- **Value constraints:** guard.
- **Main risk:** the ETL may have coded a specific disease, such as lupus or systemic sclerosis, that sits outside 255334.
- **Confidence:** medium-low.

### s3_48 Peptic ulcer
- **Concept set:** D(4027663 Peptic ulcer).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_49 AIDS
- **Concept set:** D(439727 Human immunodeficiency virus infection) and D(4267414 AIDS). AIDS is under HIV infection, and the item is commonly collected as HIV/AIDS.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** HIV without AIDS is counted.
- **Confidence:** medium.

### s3_50 Hemiplegia
- **Concept set:** D(374022 Hemiplegia) and D(4065756 Hemiparesis). Hemiparesis is not under hemiplegia.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** hemiparesis is counted, while the Charlson item may intend hemiplegia only.
- **Confidence:** medium.

## qSOFA rows s3_54 to s3_57 (shared pattern)
- **Representation:** value_as_number of MEASUREMENT (source rank 1) or OBSERVATION (source rank 2). Exactly one value per person, chosen in this order:
  1. smallest absolute difference between the record date and the index date;
  2. MEASUREMENT before OBSERVATION;
  3. the higher value.
- **Concept set:** 506600 qSOFA - quick Sequential Organ Failure Assessment; 1616732 Quick SOFA score SOFA.quick.
- **Descendants:** no.
- **Value constraints:** v = 0 (s3_54), 1 (s3_55), 2 (s3_56), 3 (s3_57).
- **Time window:** the record closest to the index date.
- **Alternatives rejected:**
  - Recomputing qSOFA from respiratory rate, mental status and blood pressure (E7; item 58 is a recorded score).
  - Taking the maximum over all records, because the four rows must partition the patients.
- **Basis:** E1, E3, E11.
- **Main risk:** the score is stored as a value concept, such as a LOINC answer, instead of a number.
- **Confidence:** medium.
