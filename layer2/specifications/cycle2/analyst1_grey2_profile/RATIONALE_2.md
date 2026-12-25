# RATIONALE, part 2 of 4: signs (s3_26 to s3_32) and comorbidities (s3_34 to s3_50)

The notation (desc, NEG, the attribute groups, the negation checks) is defined at the top of RATIONALE_1.md and in
ASSUMPTIONS.md.

## Signs at the ED (template G)

Template G is template S (RATIONALE_1.md) plus one more branch:
- **Extra branch:** a MEASUREMENT row with measurement_concept_id in the set, value_as_concept_id not in NEG and
  value_as_number not 0. Some sign concepts (Oxygen saturation below reference range, Fever greater than 100.4 F) are
  in the Measurement domain, so an ETL that follows the domains will put them in MEASUREMENT.
- **Infection descendants:** template G does not remove them, because sign concepts are not infection concepts.
- **Rejected for all signs:** deriving a sign from raw vital signs (heart rate, respiratory rate, SpO2, temperature,
  blood pressure) with thresholds. The items are recorded Yes/No findings and the definitions give no thresholds
  (E11). A threshold rule would also count patients whose source item is No (E7).
- **Basis:** E1, E3, E5, E7 and E11; CDM MEASUREMENT and OBSERVATION.
- **Common risk:** the ETL loaded only the raw vital signs and not the Yes/No items. In that case the sign rows come
  out nearly empty.

### s3_26 Tachycardia
- **Set:** desc(444070 Tachycardia).
- **Confidence:** medium-high.

### s3_27 Hypoxaemia
- **Set:** desc(437390 Hypoxemia), desc(4306572 Hypoxia) and desc(40493512 Oxygen saturation below reference range).
- **Alternatives:** "hypoxaemia" can be coded as the disorder or as the measurement finding, so both are covered.
- **Confidence:** medium.

### s3_28 Hypotension
- **Set:** desc(317002 Low blood pressure).
- **Confidence:** medium-high.

### s3_29 Fever (sign)
- **Set:** 4178904 Body temperature above reference range on its own, plus desc(37162916 Hyperthermia) and
  desc(4141062 Fever greater than 100.4 Fahrenheit). 437663 Fever is never used here.
- **Alternatives:** desc(4178904) was rejected because it contains 437663 Fever, which is kept for the fever symptom
  (s3_09). The symptom and the sign are separate items, so they need separate concepts.
- **Main risk:** if the ETL coded both items with 437663 Fever, this row misses the patients with only the sign and
  s3_09 picks them up.
- **Confidence:** low-medium.

### s3_30 Tachypnoea
- **Set:** desc(317376 Tachypnea).
- **Confidence:** medium-high.

### s3_31 Altered mental status
- **Set:** desc(436222 Altered mental status), desc(381273 Confusional state), desc(4038794 Acute confusion) and
  desc(40481424 Decreased level of consciousness), minus desc(4182210 Dementia).
- **Alternatives:**
  - Dementia is removed because it is a comorbidity item (s3_42), and some dementia concepts sit under Confusional
    state, for example "Multi-infarct dementia with delirium".
  - A Glasgow Coma Scale value below 15 (item 50) was rejected as a substitute, because the definition uses the
    Yes/No item.
- **Main risk:** two eCRF items mean altered mentation (the sign, and item 59 in the sepsis section). Both are counted
  together, which matches either definition but cannot tell them apart.
- **Confidence:** medium.

### s3_32 Hypothermia
- **Set:** desc(435371 Hypothermia) plus 3661548 Body temperature below reference range.
- **Confidence:** medium.

## Comorbidities (template C)

Template C is used for rows s3_34 to s3_50:
- **Representation:**
  - CONDITION_OCCURRENCE rows with the concept in the set.
  - OBSERVATION rows with the concept in the set, or with an attribute in HIST or ATTR_DX whose value is in the set.
    These rows must pass the negation checks.
  - No time window: comorbidities exist before the episode, and history records may carry any date (E4). The
    definitions give no window.
- **Alternatives:**
  - DRUG_EXPOSURE proxies (insulin for diabetes, immunosuppressants for immunosuppression) were rejected. The items
    are Yes/No diagnoses, and a drug proxy adds false positives (E7).
  - Where a comorbidity hierarchy contains infection concepts, those are removed (stated per row). This stops
    site-of-infection or previous-infection records from counting as the comorbidity.
- **Basis:** E1, E3, E4, E5 and E7; CDM CONDITION_OCCURRENCE and OBSERVATION.
- **Common risk:** the ETL coded the item to a concept outside the chosen hierarchy. These are Yes/No items, so each
  is coded to a single concept and the risk is all-or-nothing for the row.

### s3_34 Diabetes
- **Set:** desc(201820 Diabetes mellitus).
- **Confidence:** high.

### s3_35 Immunosuppression
- **Set:** desc(4242843 Immunosuppression), desc(4157007 Patient immunosuppressed), desc(4153516 Patient
  immunocompromised) and desc(433740 Immunodeficiency disorder), minus desc(439727 Human immunodeficiency virus
  infection).
- **Alternatives:** HIV is removed because AIDS is a separate item (s3_49). A drug-based definition was rejected
  (see template C).
- **Main risk:** the ETL coded the item to an unexpected concept, for example "On immunosuppressive therapy" (a
  procedure or a regime).
- **Confidence:** medium-low.

### s3_36 Solid neoplasm
- **Set:** desc(438112 Neoplastic disease) minus desc(432571 Malignant lymphoma) and desc(317510 Leukemia), with
  443392 Malignant neoplastic disease and 432851 Metastatic malignant neoplasm kept explicitly.
- **Alternatives:**
  - Hodgkin's disease (4038835) and non-Hodgkin's lymphoma (4038838) are under 432571, so removing that branch
    keeps them out.
  - desc(443392) on its own was rejected because an ETL may use the generic 438112.
- **Main risks:**
  - The set also contains benign neoplasms and myeloma. No other eCRF item creates such records, so the practical
    risk is low.
  - If the source counts myeloma as haematological, it would be counted here.
- **Confidence:** medium-high.

### s3_37 Chronic kidney disease
- **Set:** desc(46271022 Chronic kidney disease), desc(198185 Chronic renal failure) and desc(36716947 Chronic renal
  insufficiency), minus infection descendants. The last two are under 46271022 but are listed explicitly.
- **Main risk:** dialysis dependence is coded but CKD itself is not. Dialysis is a separate item (s3_74, s3_75).
- **Confidence:** high.

### s3_38 Heart failure
- **Set:** desc(316139 Heart failure) and desc(319835 Congestive heart failure), minus infection descendants.
- **Confidence:** high.

### s3_39 Chronic lung disease
- **Set:** desc(4063381 Chronic disease of respiratory system), desc(4186898 Chronic lung disease) and desc(255573
  Chronic obstructive pulmonary disease), minus desc(432250) and desc(438112).
- **Alternatives:**
  - COPD is under 4063381 but not under 4186898, so 4186898 alone would miss it.
  - Asthma (317009) is not under 4063381 and is not added. Item 15 is a single Yes/No item, so the ETL codes one
    concept, and asthma is not a natural target for it.
- **Main risk:** the item was coded as asthma, or as a respiratory-failure concept.
- **Confidence:** medium-high.

### s3_40 Cerebrovascular disease
- **Set:** desc(381591 Cerebrovascular disease), minus infection descendants. CVA 381316 is included.
- **Confidence:** high.

### s3_41 Peripheral vascular disease
- **Set:** desc(321052 Peripheral vascular disease), minus infection descendants.
- **Confidence:** high.

### s3_42 Dementia
- **Set:** desc(4182210 Dementia).
- **Confidence:** high.

### s3_43 Liver disease
- **Set:** desc(194984 Disease of liver) and desc(4163735 Hemochromatosis), minus desc(201901 Abscess of liver).
- **Alternatives:**
  - Chronic viral hepatitis (4012113, also under infection) is kept: it is a liver disease, and the infection
    exclusion is deliberately not applied to this row.
  - Liver abscess is removed because it is an intra-abdominal site of infection.
  - Hemochromatosis is added because hereditary hemochromatosis (4148231) is not under 194984.
- **Main risk:** a transient liver condition of the episode (for example, acute hepatitis) recorded as a condition.
- **Confidence:** medium-high.

### s3_44 Myocardial infarction
- **Set:** desc(4329847 Myocardial infarction), including 314666 Old myocardial infarction.
- **Confidence:** high.

### s3_45 Lymphoma
- **Set:** desc(432571 Malignant lymphoma), which includes Hodgkin's disease and non-Hodgkin's lymphoma.
- **Confidence:** high.

### s3_46 Leukaemia
- **Set:** desc(317510 Leukemia).
- **Confidence:** high.

### s3_47 Collagenopathy
- **Set:** desc(255334 Collagen disease). It has 49 descendants, including systemic lupus erythematosus, Sjögren
  syndrome, polymyalgia rheumatica and 4134867 Mixed collagen vascular disease.
- **Alternatives:** rheumatoid arthritis (80809) is not under 255334 and is not added. "Collagenopathy" in Spanish
  clinical use usually means the connective-tissue diseases.
- **Main risk:** the source counted rheumatoid arthritis or vasculitis as collagenopathy, but they were coded to a
  concept outside 255334.
- **Confidence:** medium.

### s3_48 Peptic ulcer
- **Set:** desc(4027663 Peptic ulcer).
- **Confidence:** high.

### s3_49 AIDS
- **Set:** desc(4267414 AIDS) and desc(439727 Human immunodeficiency virus infection). The infection exclusion is
  not applied.
- **Alternatives:** AIDS alone was rejected because an ETL may code the Charlson item "AIDS" as HIV infection.
- **Main risk:** HIV without AIDS counted when the source item was No. This is unlikely, because no other item
  records HIV.
- **Confidence:** medium-high.

### s3_50 Hemiplegia
- **Set:** desc(374022 Hemiplegia) and desc(4065756 Hemiparesis).
- **Confidence:** high.
