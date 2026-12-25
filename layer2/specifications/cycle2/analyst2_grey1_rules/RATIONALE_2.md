# Rationale, part 2: rows s3_06 to s3_57

## Shared templates

### T1: presence of a clinical finding, symptom or comorbidity (E1, E3, E4, E5, G5, G6)

A person counts if any branch below matches. No time window.

- **CONDITION_OCCURRENCE.** condition_concept_id is in the concept set (cs). CDM conditions carry no rule-out diagnoses, so no negation filter is applied.
- **OBSERVATION, finding as the attribute.** observation_concept_id is in cs, and the record is not negated (G6):
  - value_as_concept_id and qualifier_concept_id are not negative answers;
  - value_as_number is not 0;
  - value_as_string is not no, n, 0, false, absent or negative.
- **OBSERVATION, finding as the value.** value_as_concept_id is in cs and the attribute asserts it. The qualifier must not be negative. Accepted attributes:
  - desc(1340204 *History of event*);
  - 3001062 *History of Past illness*, 4160039 *Co-morbid conditions*;
  - 3027027 *Diagnosis* (LOINC), 4234469 *Diagnosis* (SNOMED);
  - 46234711 *Problem* (LOINC), 4206460 *Problem* (SNOMED), 46234706 *Clinical finding* (LOINC);
  - 46234710 *Symptom*, 4303401 *Finding reported by subject or history provider*;
  - 37158808 *Chief complaint*, 37158809 *Complaint* (SNOMED), 46234707 *Complaint* (LOINC), 3025141 *Reason for visit*.

Never accepted:
- precoordinated negations ("No history of …", 4032324, 4030249), which are not descendants of the findings;
- family-history attributes.

Alternatives rejected for all T1 rows:
- Restricting to the ED visit: symptoms and comorbidities are per-patient eCRF answers, and E7 says not to add conditions without evidence.
- Text matching on source values: E1, last resort, not needed because standard concepts exist.

### T2: sign at ED evaluation

T1 with three differences:
- History attributes are removed. A "history of X" is not a sign at evaluation.
- A MEASUREMENT whose concept is in cs counts if it is not negated. Some of these concepts are in the Measurement domain, for example 40493512.
- A vital-sign MEASUREMENT counts if its value_as_concept_id is an interpretation or a concept in cs:
  - High (4328749 *High*, 4084765 *Above reference range*, 4155142 *Abnormally high*);
  - Low (4267416 *Low*, 4083207 *Below reference range*, 4155143 *Abnormally low*).

No sign is derived from numeric thresholds. The item is a Yes/No (or category) judgement, and its cut-offs are not given for most signs.

Alternative rejected: thresholds on value_as_number (for example heart rate > 90). The eCRF items are clinician Yes/No answers, so thresholds would reproduce a different variable (E11).

Confidence scale: high = representation almost certain; medium = one plausible alternative not covered; low = several plausible representations.

---

## s3_06 Over 65
- **Representation:** the age from age.sql (recorded age concept 3022304 / 4314456 / 4265453 first, otherwise completed years from PERSON at index_date), with age ≥ 66.
- **Alternatives:** an item-8 flag stored as an observation. Rejected: no standard concept exists for "older than 65", and the item is derived from age (rows.csv).
- **Basis:** rows.csv ("66 or more in completed years").
- **Main risk:** imputed birth day or month shifting completed years at the boundary.
- **Confidence:** high.

## s3_07 Men
- **Representation:** PERSON.gender_concept_id = 8507 *MALE*.
- **Alternatives:** none. This is the CDM convention for sex.
- **Main risk:** none known.
- **Confidence:** high.

## s3_09 Fever (symptom)
- **Representation:** T1.
- **Concept set:** desc(437663 *Fever*) minus desc(4328373 *Pyrexia of unknown origin*).
- **Why PUO is removed:** PUO is the most likely mapping of site of infection "Unknown" (item 45 = 12), and that is a different item (G4).
- **Main risk:** the ETL may code item 33 = 1 and item 36 = 2 (sign hyperthermia) with the same concept 437663. Then the symptom and sign rows cannot be told apart, and s3_09 also catches sign records.
  - The sign row uses Hyperthermia (37162916) and 4178904. Those are not descendants of 437663, so the sign row does not catch symptom records.
- **Confidence:** medium-high.

## s3_10 Shortness of breath
- **Representation:** T1.
- **Concept set:** desc(312437 *Dyspnea*).
- **Alternatives:** none needed. Dyspnea is the standard target of "shortness of breath".
- **Confidence:** high.

## s3_11 Cough
- **Representation:** T1.
- **Concept set:** desc(254761 *Cough*).
- **Confidence:** high.

## s3_12 Abdominal pain
- **Representation:** T1.
- **Concept set:** desc(200219 *Abdominal pain*) minus desc(4167250 *Renal pain*, 4152353 *Loin pain*, 4090433 *Flank pain*, 4010657 *Renal angle tenderness*).
- **Why the subtraction:** those concepts are what item 33 = 8 (pain in the renal fossa) maps to, and some sit under abdominal pain (G4).
- **Main risk:** if "Pain in renal fossa" maps to a generic abdominal-pain concept, those patients are counted here too.
- **Confidence:** medium-high.

## s3_13 Vomiting
- **Representation:** T1.
- **Concept set:** desc(441408 *Vomiting*).
- **Confidence:** high.

## s3_14 Dysuria
- **Representation:** T1.
- **Concept set:** desc(197684 *Dysuria*).
- **Confidence:** high.

## s3_15 Diarrhoea
- **Representation:** T1.
- **Concept set:** desc(196523 *Diarrhea*).
- **Confidence:** high.

## s3_16 Pain in the renal fossa
- **Representation:** T1.
- **Concept set:** desc(4167250 *Renal pain*, 4152353 *Loin pain*, 4090433 *Flank pain*, 4010657 *Renal angle tenderness*).
- **Alternatives:**
  - Text "renal fossa": rejected (E1). There is no standard concept with that name. The Spanish "fosa renal" is clinically loin/flank pain or renal-angle tenderness.
- **Main risk:** the ETL may have chosen only one of these concepts, which is fine, or a concept outside the set such as "Costovertebral angle pain".
- **Confidence:** medium.

## s3_17 Joint pain
- **Representation:** T1.
- **Concept set:** desc(77074 *Pain of joint*).
- **Confidence:** high.

## s3_18 Nausea
- **Representation:** T1.
- **Concept set:** desc(31967 *Nausea*).
- **Confidence:** high.

## s3_19 Skin lesions
- **Representation:** T1.
- **Concept set:** desc(4316083 *Skin lesion*) minus desc(432250 *Infectious disease*, 438112 *Neoplastic disease*, 132797 *Sepsis*).
- **Why the subtraction:** cellulitis, skin infections and skin cancers belong to the site-of-infection and neoplasia items (G4).
- **Alternatives:** desc(4029048?) "Disorder of skin". Rejected as far too broad (E7).
- **Main risk:** the eCRF answer "skin lesions" may be mapped to a generic skin-finding concept outside desc(4316083).
- **Confidence:** medium.

## s3_20 Cephalalgia
- **Representation:** T1.
- **Concept set:** desc(378253 *Headache*).
- **Confidence:** high.

## s3_21 Rib pain
- **Representation:** T1.
- **Concept set:** desc(4182327 *Rib pain*).
- **Main risk:** mapping to "Chest wall pain" instead.
- **Confidence:** medium-high.

## s3_22 Pollakiuria
- **Representation:** T1.
- **Concept set:** desc(4012368 *Increased frequency of urination*; Observation domain, synonym "Pollakiuria"), plus exact 200843 *Finding of frequency of urination*.
- **Why 200843 is exact:** its descendants include decreased frequency.
- **Main risk:** a mapping to "Urinary urgency".
- **Confidence:** medium-high.

## s3_23 Mucous membranes lesions
- **Representation:** T1.
- **Concept set:** desc(4077967 *Lesion of mucosa*) minus desc(432250, 438112, 132797), plus exact 4318379 *Disorder of mucous membrane*.
- **Why 4318379 is exact:** its descendants are too broad.
- **Main risk:** no obvious target concept. The ETL may have used a site-specific concept such as "Oral mucosal lesion"; those under 4077967 are covered.
- **Confidence:** medium-low.

## s3_24 Tenesmus
- **Representation:**
  - T1 on desc(4120294 *Anorectal tenesmus*, 37205044 *Tenesmus of urinary bladder*);
  - plus these non-standard concepts, in both the concept fields and condition_source_concept_id / observation_source_concept_id (E2): 4149860 *Tenesmus* (SNOMED, deprecated, no 'Maps to'), 4279274 *Rectal tenesmus*, 35211337 *Vesical tenesmus* (ICD10CM R30.1), 45602017 (ICD10 R30.1), 45908185 *Tenesmus* (CIEL), 45914541 *Rectal Tenesmus* (CIEL).
- **Why the source branch:** the natural code 267053000 *Tenesmus* has no standard target. An ETL may leave condition_concept_id = 0 and keep the source concept, or store the non-standard id.
- **Alternatives:** text "tenesm" in source_value. Rejected: the source-concept branch covers the same records with less risk (E1).
- **Main risk:** the ETL coded tenesmus only as free text with concept 0.
- **Confidence:** medium.

## s3_26 Tachycardia
- **Representation:** T2.
- **Concept set:** desc(444070 *Tachycardia*).
- **Vital-sign concepts:** 3027018 *Heart rate*, 4301868 *Pulse rate*, with value High / Above / Abnormally high, or a value in cs.
- **Main risk:** item 38 stored only as a numeric heart rate. That is not covered, by design (T2).
- **Confidence:** medium-high.

## s3_27 Hypoxaemia
- **Representation:** T2.
- **Concept set:** desc(437390 *Hypoxemia*, 4306572 *Hypoxia*, 40493512 *Oxygen saturation below reference range*; Measurement domain).
- **Vital-sign concepts:** 3016502 *Oxygen saturation in Arterial blood*, 40762499 *… by Pulse oximetry*, 4020553 *Oxygen saturation measurement*, with value Low / Below / Abnormally low.
- **Confidence:** medium-high.

## s3_28 Hypotension
- **Representation:** T2.
- **Concept set:** desc(317002 *Low blood pressure*).
- **Vital-sign concepts:** 3004249 / 4152194 *Systolic blood pressure*, 3012888 *Diastolic blood pressure*, 3027598 / 4239021 / 37168599 / 4108290 mean pressures, 4298391 *Arterial blood pressure*, 4326744 *Blood pressure*, with value Low / Below / Abnormally low.
- **Main risk:** a low diastolic-only interpretation counted as hypotension. This is rare.
- **Confidence:** medium-high.

## s3_29 Fever (sign, item 36 = 2)
- **Representation:** T2.
- **Concept set:** desc(37162916 *Hyperthermia*) plus exact 4178904 *Body temperature above reference range*.
- **Why 4178904 is exact:** its descendants include 437663 *Fever*, the symptom.
- **Vital-sign concepts:** desc(3020891 *Body temperature* LOINC, 4302666 *Body temperature* SNOMED), with value High / Above / Abnormally high, or a value in cs.
- **Why not 437663:** the symptom row owns it. Item 36 is a 3-category temperature item (hypothermia / normal / hyperthermia), which most naturally maps to a temperature measurement with an interpretation value, or to the hyperthermia / above-reference concepts.
- **Main risk:** the ETL coded item 36 = 2 as 437663 *Fever*. The row would then return almost nobody, and s3_09 would absorb these records.
- **Confidence:** medium-low.

## s3_30 Tachypnoea
- **Representation:** T2.
- **Concept set:** desc(317376 *Tachypnea*).
- **Vital-sign concepts:** 3024171 / 4313591 *Respiratory rate*, 4108446 *Total breath rate*, with value High / Above / Abnormally high.
- **Confidence:** medium-high.

## s3_31 Altered mental status
- **Representation:** T2 without the vital-sign branch.
- **Concept set:** desc(436222 *Altered mental status*; Observation domain).
- **Main risk:** a mapping to "Confusion" or "Decreased level of consciousness" outside desc(436222). Most of these are descendants.
- **Confidence:** medium-high.

## s3_32 Hypothermia (item 36 = 1)
- **Representation:** T2.
- **Concept set:** desc(3661548 *Body temperature below reference range*), which includes 435371 *Hypothermia*.
- **Vital-sign concepts:** body temperature as in s3_29, with value Low / Below / Abnormally low.
- **Confidence:** medium-high.

## s3_34 Diabetes
- **Representation:** T1.
- **Concept set:** desc(201820 *Diabetes mellitus*).
- **Why this covers both values:** item 27 values 1 and 2 (without or with organ damage) both fall under it.
- **Alternatives:** prediabetes or gestational diabetes. Not removed, because the eCRF answer would not produce them.
- **Confidence:** high.

## s3_35 Immunosuppression
- **Representation:** T1.
- **Concept set:** desc(4242843 *Immunosuppression*, 4153516 *Patient immunocompromised*, 433740 *Immunodeficiency disorder*) minus desc(439727 *HIV infection*, 4267414 *AIDS*).
- **Why HIV/AIDS are removed:** they are item 24 (s3_49), and AIDS sits under secondary immunodeficiency.
- **Alternatives:**
  - Item 30 (causes of immunosuppression) codes such as long-term steroid use or chemotherapy, stored as drug or procedure records. Not used: the row is "item 29 Yes", and the causes would also be recorded under other items.
- **Main risk:** item 29 stored only via its causes, for example a "Long-term current use of immunosuppressant" observation outside this set.
- **Confidence:** medium.

## s3_36 Neoplasia (solid)
- **Representation:** T1.
- **Concept set:** desc(438112 *Neoplastic disease*) minus the haematological branches: desc(4189640 *Neoplasm of hematopoietic cell type*, 4212328 *Neoplasm affecting hematopoietic structure*, 4147164 *Malignant tumor of lymphoid hemopoietic and related tissue*, 4173971 *Lymphoreticular tumor*, 432571 *Malignant lymphoma*, 317510 *Leukemia*, 437233 *Multiple myeloma*, 443743 *Plasma cell neoplasm*, 4175485 *Myeloproliferative disorder*).
- **Alternatives:** desc(443392 *Malignant neoplastic disease*). Rejected: item 21 cancer types are ICD-10 codes that can include D codes (in situ, uncertain behaviour), and these map outside 443392.
- **Main risk:** benign neoplasms recorded elsewhere would be counted.
- **Confidence:** medium.

## s3_37 Chronic kidney disease
- **Representation:** T1.
- **Concept set:** desc(46271022 *Chronic kidney disease*, 198185 *Chronic renal failure*).
- **Confidence:** high.

## s3_38 Congestive heart failure
- **Representation:** T1.
- **Concept set:** desc(316139 *Heart failure*).
- **Alternatives:** desc of "Congestive heart failure" only. Rejected as too narrow: Charlson CHF is coded broadly (I50).
- **Confidence:** high.

## s3_39 Chronic lung disease
- **Representation:** T1.
- **Concept set:** desc(4186898 *Chronic lung disease*, 255573 *Chronic obstructive pulmonary disease*).
- **Main risk:** asthma, if coded, may sit outside 4186898.
- **Confidence:** medium-high.

## s3_40 Cerebrovascular disease
- **Representation:** T1.
- **Concept set:** desc(381591 *Cerebrovascular disease*).
- **Confidence:** high.

## s3_41 Peripheral vascular disease
- **Representation:** T1.
- **Concept set:** desc(321052 *Peripheral vascular disease*).
- **Confidence:** high.

## s3_42 Dementia
- **Representation:** T1.
- **Concept set:** desc(4182210 *Dementia*).
- **Confidence:** high.

## s3_43 Liver disease
- **Representation:** T1.
- **Concept set:** desc(194984 *Disease of liver*, 4212540 *Chronic liver disease*).
- **Why both values:** item 25 values 1 and 2 (mild, moderate-severe) map to item 26 ICD-10 codes (K70–K76, B18, I85…), which all fall under these.
- **Main risk:** viral hepatitis B18 mapping only under "Viral hepatitis" (an infectious disease) and not under 194984. In SNOMED, chronic viral hepatitis is also a liver disease.
- **Confidence:** medium-high.

## s3_44 Myocardial infarction
- **Representation:** T1.
- **Concept set:** desc(4329847 *Myocardial infarction*), which includes 314666 *Old myocardial infarction*.
- **Confidence:** high.

## s3_45 Lymphoma
- **Representation:** T1.
- **Concept set:** desc(432571 *Malignant lymphoma*).
- **Confidence:** high.

## s3_46 Leukaemia
- **Representation:** T1.
- **Concept set:** desc(317510 *Leukemia*).
- **Confidence:** high.

## s3_47 Collagenopathy
- **Representation:** T1.
- **Concept set:** desc(255334 *Collagen disease*), the SNOMED connective-tissue-disease group.
- **Main risk:** rheumatoid arthritis or polymyalgia coded outside 255334.
- **Confidence:** medium.

## s3_48 Peptic ulcer
- **Representation:** T1.
- **Concept set:** desc(4027663 *Peptic ulcer*).
- **Confidence:** high.

## s3_49 AIDS
- **Representation:** T1.
- **Concept set:** desc(4267414 *AIDS*, 439727 *Human immunodeficiency virus infection*).
- **Why HIV is included:** the eCRF item "AIDS" is the Charlson component, which an ETL commonly maps to B20–B24 / HIV disease.
- **Main risk:** asymptomatic HIV patients with item 24 = No but an HIV record from another item.
- **Confidence:** medium-high.

## s3_50 Hemiplegia
- **Representation:** T1.
- **Concept set:** desc(374022 *Hemiplegia*).
- **Confidence:** high.

## s3_54 – s3_57 qSOFA 0 / 1 / 2 / 3
- **Representation:** MEASUREMENT or OBSERVATION with 1616732 *Quick SOFA score SOFA.quick* (LOINC, first choice) or 506600 *qSOFA* (SNOMED).
  - Value: value_as_number, or a numeric value_source_value / value_as_string.
  - One value per person, chosen as in G12. The row tests value = k.
- **Alternatives:** computing qSOFA from respiratory rate, mental status and blood pressure. Rejected: item 58 is a recorded score.
- **Main risk:** the score stored with a different concept, or as a value concept such as "qSOFA score 2".
- **Confidence:** medium-high.
