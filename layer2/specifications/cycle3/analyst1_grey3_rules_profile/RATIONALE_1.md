# RATIONALE, part 1 of 2 (main files and rows s3_06 to s3_32)

## Shared building blocks (referred to by name below)

- **Descendants.** "X + descendants" means `concept_ancestor.ancestor_concept_id = X`. The CONCEPT_ANCESTOR table already contains the concept itself, at level 0. Concepts written as "(self)" are added on their own, without their descendants. Rests on: E1.
- **NN (non-negated observation).** All of these must hold:
  - `value_as_concept_id` and `qualifier_concept_id` are not in the NEG set of 22 concepts (No, Negative, Absent, Not detected, False, Unknown and their LOINC/SNOMED variants; full list in ASSUMPTIONS.md);
  - `value_as_number <> 0`;
  - `value_as_string` is not a negative token.
  A NULL value counts as an affirmative finding. Rests on: E3, E5, and E6 (an unknown answer is not a yes).
- **HX (history pattern).** An OBSERVATION whose `observation_concept_id` is one of:
  - 1340204 History of event + descendants (the "within 1 week / 2 weeks / 3 weeks / 1 month / 1 year" variants);
  - 4214956 History of clinical finding in subject;
  - 4160039 Co-morbid conditions.

  Its `value_as_concept_id` must be in the row's concept set. The qualifier must not be negative and `value_as_number <> 0`. Rests on: E3, E4.
- **IX (index date).** The start date of the person's ED visit:
  - visit_concept_id is 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit, or a descendant;
  - if there is none, the earliest visit;
  - if there is no visit, the earliest observation_period_start_date.

  IX also keeps the visit_occurrence_id and visit_end_date of that visit. Rests on: E10, E11 (the definitions anchor on "ED admission date"), and the CDM convention that VISIT_OCCURRENCE holds encounters.
- **LK (links).** Undirected edges between rows, built from three sources:
  - `measurement_event_id` + `meas_event_field_concept_id`;
  - `observation_event_id` + `obs_event_field_concept_id`;
  - FACT_RELATIONSHIP.

  Each field concept is translated to a domain: 1147049/1147822 → specimen 36, 1147138/1147729 → measurement 21, 1147165/1147762 → observation 27, 1147127/1147663 → condition 19. Links are never rebuilt from dates. Rests on: E8.

## cohort.sql
- **Representation:**
  - One row per PERSON; index_date from IX.
  - `sepsis` = 1 when the person has a CONDITION_OCCURRENCE, or an NN OBSERVATION, whose concept is in 132797 Sepsis + descendants but outside the 196236 Septic shock subtree. Any date and any status count.
  - `bc_positive` = 1 when the person has at least one isolate. Isolates are built by the same chain as isolates.sql.
- **Alternatives:**
  - Septic shock is rejected as evidence of sepsis because the source keeps it as its own item (47, separate from item 46). Counting it would let a different item decide the group (E11).
  - I rejected restricting sepsis to the ED visit. Item 46 is one value per patient and the visit link may be empty (E6, E10).
- **Rests on:** E1, E3, E5, E8, E9, E10, E11.
- **Main risk:**
  - bc_positive depends on how blood cultures are identified (see isolates.sql). If cultures carry only a generic test code (e.g. 6463-4 / 3002619) with no linked SPECIMEN and no linked blood-specific test, nobody is BC+.
  - An ED visit typed other than 9203/262 shifts the index date to the first visit.
- **Confidence:** sepsis high; bc_positive medium.

## age.sql
- **Representation:**
  - First choice: a recorded age, i.e. an OBSERVATION with 3022304 Age, 3007191 Age - Reported or 3023631 Age calculated (value_as_number), taking the record nearest IX.
  - Otherwise: completed years between the birth date (year_of_birth, month_of_birth, day_of_birth, built with make_date; missing month or day default to 1) and IX.
- **Alternatives:**
  - Using birth_datetime only was rejected because it is often empty.
  - Year difference without month/day was rejected because the row definitions speak of completed years.
- **Rests on:** CDM convention (PERSON birth fields, OBSERVATION for reported age), E2, E11.
- **Main risk:** the birth day is missing, so the computed age is off by one year near birthdays.
- **Confidence:** high.

## charlson.sql
- **Representation:** MEASUREMENT or OBSERVATION `value_as_number`. Concept 42538860 Charlson Comorbidity Index is preferred (priority 1) over 715970 Age-adjusted Charlson Comorbidity Index (priority 2). One value per person: the highest priority first, then the record nearest IX.
- **Alternatives:** I rejected computing the index from the comorbidity rows. The item is the recorded score (E11), and a computed score would differ in how age is scored.
- **Rests on:** E1, E3, E11; CDM convention that scores are MEASUREMENTs.
- **Main risk:** the ETL may store the age-adjusted score under 42538860, or vice versa.
- **Confidence:** medium-high.

## sofa.sql
- **Representation:** MEASUREMENT or OBSERVATION `value_as_number`, one value per person (highest priority, then nearest IX). Priorities:
  1. 1616852 SOFA Total Score, or 36684937 Sequential Organ Failure Assessment;
  2. 1616328 Sequential Organ Failure Assessment SOFA (LOINC panel);
  3. source concepts 37156961 or 37394663 (non-standard SOFA score concepts, E2).

  Persons without a value return no row, matching the "patients with a value" denominator.
- **Alternatives:** computing SOFA from component labs was rejected (E7, E11).
- **Rests on:** E1, E2, E11.
- **Main risk:** a SOFA sub-score stored under a total-score concept.
- **Confidence:** medium-high.

## isolates.sql
- **Representation:** one isolate per culture MEASUREMENT (`isolate_id = 'm' || measurement_id`).
  - **What counts as a culture:**
    - either a blood-specific culture test (BCT: 3023368 Bacteria identified in Blood by Culture, 3005745 and 3006673 aerobe/anaerobe, 3053320/3049876 Bacteria #2/#3, 3009171/1470017/1469621 Fungus in Blood, 4107893 Blood culture, 1176227 preliminary growth panel, + descendants);
    - or a generic culture test (GCT: 3002619, 3024461, 3033740, 3042936, 3000494, 3011298 + descendants) that LK links to a SPECIMEN in 4001225 Blood specimen + descendants, or to a BCT measurement.
  - **Time:** the culture must be in the index visit, or have no visit and a date on or after the index date.
  - **Isolate records:**
    - Organism records have a value in 4259632 Organism + descendants.
    - Positive records (value 9191/45884084 Positive, 4126681/45877985 Detected, 4181412/45879438 Present) are isolates only if no organism record hangs below them.
    - Their organism is taken from a linked observation or measurement.
    - A positive record with no organism is kept only when the person has no isolate with an organism.
  - **`aetiology`:** an exact match on 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa or 4321152 S. pneumoniae. Otherwise "Other Enterobacterales" for 4166716 + descendants, else "Other bacteria".
  - **`mdro`:** 1 when an NN MDR flag (multidrug-resistant organism/answer concepts, see RATIONALE_2 s3_66) is reachable from the isolate in up to 2 LK hops through measurement/observation nodes.
- **Alternatives:**
  - Taking every organism value in any measurement was rejected, because urine and other cultures would leak in (E9).
  - Rebuilding culture-to-result links from equal dates was rejected (E8).
  - Mapping descendants of the five species (e.g. MRSA) to the species was rejected. The aetiology list reads as exact organism codes; this is a literal reading, noted as a risk.
- **Rests on:** E1, E3, E5, E8, E9, E10, E11.
- **Main risks:**
  - No isolates if blood cultures use only a generic test with no SPECIMEN link.
  - The MDRO flag is lost if it is not linked to the isolate.
  - Strains coded as children of a species become "Other bacteria".
- **Confidence:** medium-low.

## phenotypes.sql
- **Representation:**
  - One row per isolate and per resistance phenotype (1–12).
  - A phenotype is present when a susceptibility MEASUREMENT reachable from the isolate (up to 2 LK hops) meets two conditions:
    - its concept is in that phenotype's LOINC antibiotic-test hierarchy (the mapping is written out in the file);
    - its result is resistant: value 4148441 / 45878594 Resistant or 1075633 R (EUCAST 2019), or a bare positive value whose source string is not a susceptible/intermediate token.
- **Alternatives:** the phenotype answer could be a direct coded value of the blood culture record. Item 99 is a local list with no standard concepts, so it is used only if linked (E2, E7).
- **Rests on:** E1, E3, E5, E8, E11.
- **Main risk:** the ETL may store item 99 as a local source value with no standard concept and no AST measurements. In that case all phenotypes are empty.
- **Confidence:** low.

## Symptom rows (s3_09 to s3_24): common design
- **Representation:** CONDITION_OCCURRENCE with condition_concept_id in the set, at any date, or an NN OBSERVATION with observation_concept_id in the set.
- **Alternatives:** I rejected a time window and an ED-visit filter. The definition is "at least one record of item 33" with no time anchor (E11), and visit links may be empty (E6).
- **Rests on:** E1, E3, E5, E11.
- **Main risk:** an older episode's symptom recorded for the same person (low risk in a single-episode study).

## s3_06 Over 65
- **Representation:** the same age as age.sql; `floor(age) >= 66`.
- **Rests on:** E11 ("66 or more in completed years").
- **Risk:** as age.sql.
- **Confidence:** high.

## s3_07 Men
- **Representation:** PERSON.gender_concept_id = 8507 MALE.
- **Rests on:** CDM convention.
- **Confidence:** high.

## s3_09 Fever (symptom)
- **Set:** 437663 Fever + descendants, plus 4011766 Feeling feverish + descendants. Excluded subtrees: 4328373 Pyrexia of unknown origin, 4260205 Hyperpyrexia, 4141062 Fever >100.4 F and 37162916 Hyperthermia. Those are diagnoses or measured signs, which belong to row s3_29.
- **Risk:** if the ETL codes both the symptom and the sign as 437663, this row also catches sign-only patients.
- **Confidence:** medium.

## s3_10 Shortness of breath
- **Set:** 312437 Dyspnea + descendants.
- **Confidence:** high.

## s3_11 Cough
- **Set:** 254761 Cough + descendants.
- **Confidence:** high.

## s3_12 Abdominal pain
- **Set:** 200219 Abdominal pain + descendants, minus the 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain and 4010657 Renal angle tenderness subtrees. Those belong to s3_16.
- **Risk:** flank pain coded as a child of abdominal pain would be moved to s3_16.
- **Confidence:** medium-high.

## s3_13 Vomiting
- **Set:** 441408 Vomiting + descendants.
- **Confidence:** high.

## s3_14 Dysuria
- **Set:** 197684 Dysuria + descendants.
- **Confidence:** high.

## s3_15 Diarrhoea
- **Set:** 196523 Diarrhea + descendants.
- **Confidence:** high.

## s3_16 Pain in the renal fossa
- **Set:** 4152353 Loin pain, 4090433 Flank pain, 4167250 Renal pain and 4010657 Renal angle tenderness, each + descendants. There is no single SNOMED concept for "renal fossa pain".
- **Risk:** the ETL may have used a different concept.
- **Confidence:** medium.

## s3_17 Joint pain
- **Set:** 77074 Pain of joint + descendants.
- **Confidence:** high.

## s3_18 Nausea
- **Set:** 31967 Nausea + descendants.
- **Confidence:** high.

## s3_19 Skin lesions
- **Set:** 4316083 Skin lesion + descendants (this includes 140214 Eruption), minus the 432250 Infectious disease and 438112 Neoplastic disease subtrees. Cellulitis and skin tumours are diagnoses, not the symptom.
- **Risk:** the ETL may have coded the symptom as a broader concept, such as "Disorder of skin".
- **Confidence:** medium.

## s3_20 Cephalalgia
- **Set:** 378253 Headache + descendants.
- **Confidence:** high.

## s3_21 Rib pain
- **Set:** 4182327 Rib pain + descendants.
- **Confidence:** high.

## s3_22 Pollakiuria
- **Set:** 4012368 Increased frequency of urination + descendants, plus 200843 Finding of frequency of urination (self). The parent alone is used because its other children include decreased frequency.
- **Confidence:** medium-high.

## s3_23 Mucous membranes lesions
- **Set:** 4077967 Lesion of mucosa + descendants and 37016130 Lesion of oral mucosa + descendants, plus 4318379 Disorder of mucous membrane (self; its descendants are diseases).
- **Confidence:** medium.

## s3_24 Tenesmus
- **Set:** 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder, + descendants.
- **Source branch:** `*_source_concept_id` in 4149860 Tenesmus, 4279274 Rectal tenesmus and the "Tenesmus NOS" concepts 4012229/3532823/40304492. These are non-standard and have no "Maps to" to one tenesmus concept (E2).
- **Risk:** the ETL may map tenesmus to some other standard concept.
- **Confidence:** medium.

## Sign rows (s3_26 to s3_32): common design
- **Representation:** as for symptoms: a CONDITION_OCCURRENCE, or an NN OBSERVATION, on the set, with no time window.
- **Alternatives:**
  - Deriving signs from vital-sign MEASUREMENTs with thresholds was rejected. The rows are the recorded "Yes" items with no thresholds given, apart from temperature (E11, E7).
  - A visit filter was rejected because visit links may be empty (E6).
- **Risk:** chronic records of the same condition (e.g. chronic hypoxaemia) are counted.

## s3_26 Tachycardia
- **Set:** 444070 Tachycardia + descendants.
- **Confidence:** high.

## s3_27 Hypoxaemia
- **Set:** 437390 Hypoxemia + descendants.
- **Confidence:** high.

## s3_28 Hypotension
- **Set:** 317002 Low blood pressure + descendants. I checked that septic shock is not a descendant.
- **Confidence:** high.

## s3_29 Fever (sign, > 38 °C)
- **Primary set:**
  - 4178904 Body temperature above reference range (self) and 4141062 Fever greater than 100.4 F (self);
  - 4260205 Hyperpyrexia and 37162916 Hyperthermia, + descendants;
  - looked up in CONDITION_OCCURRENCE, NN OBSERVATION and non-negated MEASUREMENT;
  - plus OBSERVATION or MEASUREMENT with value 45879562 Hyperthermia (LOINC answer).
- **Fallback:** only if the primary set finds nobody in the whole instance, use 437663 Fever records dated on the index date.
- **Alternatives:** a temperature measurement > 38 was rejected, because the item is a categorical answer (item 36 = 2) and E7 applies.
- **Risk:** if the ETL coded item 36 = 2 as plain 437663 Fever while other "hyperthermia" concepts appear elsewhere, the fallback does not fire.
- **Confidence:** low-medium.

## s3_30 Tachypnoea
- **Set:** 317376 Tachypnea + descendants.
- **Confidence:** high.

## s3_31 Altered mental status
- **Set:** 436222 Altered mental status + descendants (Observation domain). Dementia is not a descendant.
- **Confidence:** high.

## s3_32 Hypothermia (< 36 °C)
- **Set:** 435371 Hypothermia and 3661548 Body temperature below reference range, + descendants. Also OBSERVATION or MEASUREMENT with value 45884826 Hypothermia (LOINC answer for item 36 = 1).
- **Confidence:** medium-high.
