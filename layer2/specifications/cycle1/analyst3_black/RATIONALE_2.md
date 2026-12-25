# RATIONALE, part 2: rows s3_06 to s3_32

"desc(x)" means x and its descendants, read from @cdm.concept_ancestor. "NEG" is the negation list of A7, and "attribute observation" means an observation whose observation_concept_id is an attribute and whose value_as_concept_id carries the meaning (E3).

## Template S (symptom rows s3_09 to s3_24)

**Representation:** a person counts if any of these exist:
- a condition_occurrence with condition_concept_id in the concept set (cs);
- an observation with observation_concept_id in cs that passes the negation filter (E5):
  - value_as_concept_id is not in NEG;
  - qualifier_concept_id is not in NEG;
  - the record is not "no concept and value_as_number = 0";
  - value_as_string is not a negative or unknown word;
- an attribute observation with an A6 symptom or problem attribute (3019237, 37158808, 37158809, 46234707, 46234710, 3013360, 3025141, 4206460, 46234711), value_as_concept_id in cs, and a qualifier that is not in NEG.

**Time window:** none. Item 33 is a single repeatable item of the episode (A3), so restricting to the visit would only risk losing records with an onset date before the index.

**Alternatives rejected**
- The measurement domain: symptoms are not measurements.
- Text matching (E1).
- History attributes (E4): those mark the past, not the current symptom.

**Basis:** E1, E3, E5, E7, E11.

**Common risk:** the ETL uses a sibling concept that is not in the set, or an attribute outside A6.

## Rows

**s3_06 Over 65.** Uses age.sql: age ≥ 66 completed years at index. Rows.csv says "66 or more"; a direct item-8 flag concept was not sought because age is the primary datum (E6, E7). Risk: an age boundary at a birthday when only year_of_birth is known. Confidence: high.

**s3_07 Men.** person.gender_concept_id = 8507 MALE. Basis: CDM PERSON conventions. Risk: none material. Confidence: high.

**s3_09 Fever (symptom).** cs = desc(437663 Fever) minus desc(4328373 Pyrexia of unknown origin) and minus desc(4260205 Hyperpyrexia).
- Pyrexia of unknown origin is held back as a candidate for "unknown site" and as previous-infection syndrome 14.
- Hyperpyrexia belongs to the sign row (item 36).
- Risk: the ETL encodes the symptom as 4178904 Body temperature above reference range, which is reserved for the sign s3_29.
- Confidence: medium-high.

**s3_10 Shortness of breath.** cs = desc(312437 Dyspnea). 317376 Tachypnea is not under Dyspnea and is kept for the sign row. Confidence: high.

**s3_11 Cough.** cs = desc(254761 Cough). Confidence: high.

**s3_12 Abdominal pain.** cs = desc(200219 Abdominal pain) minus desc(4012551 Renal angle pain, 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness).
- Renal angle pain and Renal pain sit under Abdominal pain. Without the exclusion, "Pain in the renal fossa" (value 8) would also count here (E11).
- Risk: an ETL that encoded abdominal pain with a renal concept.
- Confidence: high.

**s3_13 Vomiting.** cs = desc(441408 Vomiting). Confidence: high.

**s3_14 Dysuria.** cs = desc(197684 Dysuria). Confidence: high.

**s3_15 Diarrhoea.** cs = desc(196523 Diarrhea). Confidence: high.

**s3_16 Pain in the renal fossa.** cs = desc(4012551 Renal angle pain, 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness). "Renal fossa" has no exact SNOMED concept, so the closest findings were united. Risk: the ETL chose a different anatomical concept. Confidence: medium.

**s3_17 Joint pain.** cs = desc(77074 Pain of joint). Confidence: high.

**s3_18 Nausea.** cs = desc(31967 Nausea). Confidence: high.

**s3_19 Skin lesions.** cs = desc(4316083 Skin lesion) plus 37018424 Lesion of skin and/or skin-associated mucous membrane, exact only, because its descendants overlap mucosal lesions.
- Cellulitis and skin infections are not under Skin lesion, so the infection site is not mixed in.
- Risk: the ETL used a rash concept outside 4316083.
- Confidence: medium.

**s3_20 Cephalalgia.** cs = desc(378253 Headache). Confidence: high.

**s3_21 Rib pain.** cs = desc(4182327 Rib pain). Alternative: chest wall pain, rejected (E11, exact label). Confidence: medium-high.

**s3_22 Pollakiuria.** cs = desc(4012368 Increased frequency of urination); "Pollakiuria" is its synonym, and the concept is in the Observation domain. Confidence: high.

**s3_23 Mucous membranes lesions.** cs = desc(4077967 Lesion of mucosa). Confidence: medium.

**s3_24 Tenesmus.**
- cs = desc(4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder).
- Also counts condition_source_concept_id or observation_source_concept_id = 4149860 Tenesmus. That concept is non-standard and has no "Maps to", so E2 applies.
- Risk: the ETL stored the source concept elsewhere.
- Confidence: medium.

## Template G (sign rows s3_26 to s3_30 and s3_32; A8)

**Representation**
- **Flag concept set (fs).** A person counts when fs appears as any of:
  - a condition_occurrence;
  - an observation or measurement that is not negated. For measurement the text check uses value_source_value, because MEASUREMENT has no value_as_string in CDM v5.4;
  - a vital-sign measurement (vs) whose value_as_concept_id is in fs, or is a direction answer (high or low as relevant).
- **Numeric fallback.** Used only when the instance holds no record of fs at all, in any of those forms. A vs measurement beyond the clinical threshold then counts.
- **Time window:** none, because these are single items of the ED evaluation (A3).

**Alternatives rejected**
- Always applying the numeric threshold: the item is a clinician flag and should not be overridden by raw values (E6, E11).
- Applying the threshold per patient: a patient without a flag record has the flag "No".

**Basis:** E1, E3, E5, E6, E11.

**Risk:** the ETL records the flag under an unexpected concept, while the instance also holds other fs records, so the fallback stays off.

## Sign rows

**s3_26 Tachycardia.**
- fs = desc(444070 Tachycardia).
- vs = heart rate 3027018, 4301868, 3001376, 21490872, 4224504.
- High-direction answers: 4328749, 45876384, 4084765, 4124458, 1620380.
- Fallback: heart rate > 90 and < 300.
- Confidence: medium-high.

**s3_27 Hypoxaemia.**
- fs = desc(437390 Hypoxemia) plus 4306572 Hypoxia, 40493512 Oxygen saturation below reference range and 45883922 Hypoxia (LOINC answer).
- vs = SpO2 3013502, 3016502, 40762499, 4196147, 4011919, 4096101, 4098046, 40762508.
- Low-direction answers: 4267416, 45881666, 4083207, 4053347, 1990315.
- Fallback: SpO2 < 90 % and > 30.
- Confidence: medium.

**s3_28 Hypotension.**
- fs = desc(317002 Low blood pressure) plus 45876625 Hypotension (LOINC answer).
- vs = SBP 3004249, 4152194, 4217013, 21490779 and MAP 3027598, 4239021.
- Fallback: SBP < 90 (and > 20) or MAP < 65 (and > 10).
- Confidence: medium-high.

**s3_29 Fever (sign, item 36 = 2).**
- fs = 4178904 Body temperature above reference range (exact), desc(37162916 Hyperthermia) and desc(4260205 Hyperpyrexia).
- A temperature measurement counts if its value_as_concept_id is in fs, is a high-direction answer, or is 437663 Fever.
- Temperature concepts (vs): 3020891, 4302666, 3006322, 3025085, 3022060, 3025163, 3025926, 4174894, 21490590, 3007416, 3025704.
- Fallback: temperature > 38 °C and < 46 °C. Fahrenheit (unit 9289) is converted.
- 437663 Fever is not a flag here, because it belongs to the symptom row (E11).
- Risk: the ETL encodes item 36 = 2 as 437663 Fever and the patient is missed. Equally, if the flag were taken from 437663, the symptom and sign rows could not be told apart.
- Confidence: medium.

**s3_30 Tachypnoea.**
- fs = desc(317376 Tachypnea) plus 45879564 (LOINC answer).
- vs = respiratory rate 3024171, 4313591.
- Fallback: respiratory rate > 20 and < 80.
- Confidence: medium-high.

**s3_31 Altered mental status.**
- fs = desc(436222 Altered mental status), read from condition, observation and measurement, each not negated. There is no numeric fallback, because there is no reliable numeric proxy (E6).
- Alternatives: 40481424 Decreased level of consciousness and 4268911 Disorientated were not added (E7, E11).
- Confidence: medium.

**s3_32 Hypothermia (item 36 = 1).**
- fs = desc(3661548 Body temperature below reference range), which includes 435371 Hypothermia.
- Low-direction answers as in s3_27.
- Fallback: temperature < 36 °C and ≥ 25 °C.
- Confidence: medium-high.
