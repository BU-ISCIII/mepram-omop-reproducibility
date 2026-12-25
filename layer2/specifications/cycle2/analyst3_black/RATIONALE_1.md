# RATIONALE, part 1 of 2

This part covers the shared building blocks, cohort.sql, age.sql, charlson.sql, sofa.sql, isolates.sql, phenotypes.sql and rows s3_06 to s3_42. Part 2 (RATIONALE_2.md) covers rows s3_43 to s3_90.

Each entry gives:
- **Representation:** table, fields, concept set (ids and names; "desc." means the concept and all its descendants through CONCEPT_ANCESTOR), value constraints and time window.
- **Alternatives:** representations that are also covered, or that were rejected, with the reason.
- **Basis:** the expert practices (E1 to E11) and CDM v5.4 conventions the choice rests on.
- **Main risk:** the most likely way the query is wrong.
- **Confidence:** high, medium or low.

---

## 0. Shared building blocks

### 0.1 idx: index date and index visit

**Representation.**
- index_date is the visit_start_date of the person's first VISIT_OCCURRENCE whose visit_concept_id is in desc. 9203 "Emergency Room Visit" or desc. 262 "Emergency Room and Inpatient Visit". Ties are broken by visit_occurrence_id.
- If there is no such visit, the first visit of any type is used. If there is no visit at all, the earliest observation_period_start_date is used.
- index_visit_id is the visit chosen.

**Alternatives.**
- 262 is not a descendant of 9203 in the vocabulary, so both are listed.
- An index date derived from condition or measurement dates was rejected (E8: links and episodes are not rebuilt from dates).
- The first observation period start is kept only as a last fallback.

**Basis.** Item 2 (date of admission to the ED) is the anchor of every window in rows.csv. In CDM v5.4 an ED encounter is a VISIT_OCCURRENCE (E1 for the visit concepts, E10 for using the visit to tell the episode apart).

**Main risk.** A person with a recorded visit earlier than the index ED visit, if the ETL created visits for previous admissions. The ED filter protects against non-ED visits, but not against an earlier ED visit.

**Confidence.** High.

### 0.2 neg: negative and uninformative answers (E5)

**Representation.**
- Explicit ids, SNOMED and LOINC answers:

| Answer | Concept ids |
|---|---|
| No | 4188540, 45878245 |
| Absent | 4132135, 45884086 |
| Negative | 9189, 45878583 |
| Not detected | 9190, 45880296 |
| None | 4124462, 45878582 |
| False | 4272339, 45880729 |
| Not present | 45878588 |
| Known absent | 4253629 |
| No history of | 4032324 |
| No growth | 4139623, 42530718 |
| Not isolated | 4142856 |
| No organisms seen | 36307742 |
| Never | 763692 |
| Unknown | 4129922 |

- Plus any concept of class 'Answer' or 'Qualifier Value' (domain Meas Value or Observation) whose name is one of those words.

**Use.** A record is excluded when value_as_concept_id or qualifier_concept_id is in this set, when value_as_number = 0, or when value_as_string is a negative literal.

**Alternatives.**
- "Unknown" is treated as not positive, because a binary row counts only a recorded Yes (E6: do not fill).
- Records with no value at all count as present. Under E3, a finding recorded as the attribute with no value means the finding was observed.

**Main risk.** A Yes/No item stored with value_as_number 1/2 instead of 1/0. Then 2 would be read as positive.

**Confidence.** Medium.

### 0.3 hist: history attributes (E4)

**Representation.**
- desc. 1340204 "History of event", which includes its OMOP Extension window children: "within 1 week / 2 weeks / 3 weeks / 1 month / 2 months / 3 months / 6 months / 1 year / 3 years / 5 years / 10 years" and "longer than ...".
- Plus the non-standard 4214956 "History of clinical finding in subject". It maps to 1340204 and is included in case the ETL kept the source concept (E2).
- The past condition or procedure is read from value_as_concept_id (E3).
- Negated attributes (40481925 "No history of clinical finding", 4032324) are not in the set. A qualifier in neg excludes the record.

**Windowed variants.**
- W12 (12-month items): generic attribute or a window of at most 1 year (1340204, 4214956, 1340216, 1340217, 1340218, 1340220, 1340221, 1340222, 1340223, 1340226).
- W1 (1-month items): 1340216, 1340217, 1340221, 1340223.

**Confidence.** Medium. The OHDSI convention for history is clear, but the ETL may use the plain concept with an earlier date instead. That case is covered by the non-history branches.

### 0.4 Row templates

| Template | Branches | Used by |
|---|---|---|
| T-SYM | CONDITION_OCCURRENCE.condition_concept_id in the set, union OBSERVATION.observation_concept_id in the set with the positive filter (0.2). No date window: items 33 to 59 exist only for the index episode and rows.csv applies no date limit (E11). | Symptoms and signs |
| T-COM | T-SYM plus OBSERVATION with an attribute in hist and value_as_concept_id in the set. | Comorbidities |
| T-RF | T-COM plus PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE (device only when the set holds Device-domain concepts). | Risk factors (part 2) |
| T-SITE | CONDITION_OCCURRENCE / OBSERVATION with date ≥ index_date, minus the exclusion set. | Sites of infection (part 2) |

Notes on the templates:
- **Union of condition and observation.** Many symptom concepts are standard in the Observation domain (for example 4012368 "Increased frequency of urination", 436222 "Altered mental status", 4153516 "Patient immunocompromised"). The ETL places each record by the domain of its concept, so both tables are always read (E1).
- **No measurement branch** except where the set holds Measurement-domain concepts (s3_27, s3_29).

---

## 1. cohort.sql

**Representation.** One row per PERSON, with:
- **index_date** from idx (0.1).
- **sepsis = 1** when the person has a CONDITION_OCCURRENCE, or a positive OBSERVATION (0.2), whose concept is in desc. 132797 "Sepsis" minus desc. 196236 "Septic shock". No date window. This is item 46 Yes.
- **bc_positive = 1** when the person has a positive blood-culture result (item 95 Yes, BRIEF section 3). A positive blood-culture result is any of:
  - (a) a blood-culture result measurement (BCR) whose value is an organism (desc. 4259632 "Organism"), a positive answer (POS), or value_as_number = 1;
  - (b) an organism row linked to a BCR;
  - (c) an organism OBSERVATION linked to a blood specimen inside the ED episode.

**What counts as a BCR.** A MEASUREMENT whose concept is either:
- in BCTEST: desc. 3023368 "Bacteria identified in Blood by Culture" (LOINC 600-7), 3005745, 3006673, 3045060, 3045264 and 4107893 "Blood culture" (SNOMED); or
- a generic culture concept (CULT: 3002619 LOINC 6463-4, 3024461, 3013867, 3011298, 3042936, 3000494, 4189544 "Microbial culture", 4016945 "Bacterial culture") linked to a blood specimen. A blood specimen is a SPECIMEN with concept in desc. 4001225 "Blood specimen" (E9).

Links are read from FACT_RELATIONSHIP and from measurement_event_id / observation_event_id with their field concepts (E8). A BCR dated before the index date on a different visit is excluded. Such records are the cultures of previous infections and colonisations, which use the same LOINC 6463-4 (items 77 and 84).

**Alternatives.**
- Positivity from the SPECIMEN table alone was rejected: the specimen has no result.
- EPISODE / EPISODE_EVENT was not used. No item describes a disease episode, and E7 applies.
- Septic shock is a separate concept tree. It is left out so that a septic-shock record does not set the sepsis flag on its own.

**Basis.** E1, E3, E5, E8, E9, E10, E11.

**Main risk.** The sepsis flag stored in another form, for example an OBSERVATION "Sepsis" with value No (handled), or a non-SNOMED local concept (not handled). For BC+: a positive culture with no organism value, no POS answer and no link (not detectable).

**Confidence.** Sepsis high; bc_positive medium.

## 2. age.sql

**Representation.**
- First choice: a recorded age (item 4) from OBSERVATION or MEASUREMENT with concept 3022304 "Age", 4314456 "Current chronological age", 3007191 "Age - Reported", 3023631 "Age calculated" or 4265453 "Age". The record closest to index_date is used; ties go to the lowest row id. value_as_number is cast to numeric.
- Otherwise: completed years between the birth date and index_date (date_part('year', age(...))). The birth date comes from birth_datetime, then from make_date(year, month, day), then from the year only.

**Alternatives.** Computing the age only from PERSON was rejected as the first choice, because item 4 is an explicit CRF value (E11). It stays as the fallback, because PERSON.year_of_birth is mandatory in the CDM.

**Basis.** CDM conventions for PERSON; E2; E6 (no imputation beyond the CDM's own birth fields).

**Main risk.** Only year_of_birth is populated, which can put the age off by up to one year. This matters for s3_06 at the 65/66 boundary.

**Confidence.** High.

## 3. charlson.sql

**Representation.**
- One value per person, from value_as_number.
- Concepts, in order of preference: MEASUREMENT 42538860 "Charlson Comorbidity Index", then MEASUREMENT 715970 "Age-adjusted Charlson comorbidity Index", then OBSERVATION 42538860, then OBSERVATION 715970.
- Within the same preference: closest to index_date, then lowest row id.

**Alternatives.**
- Recomputing the index from the comorbidity rows was rejected (E6, E11: item 28 is recorded).
- The age-adjusted variant is kept only as a fallback.

**Basis.** CDM convention: scores are Measurement-domain concepts. E1.

**Main risk.** The ETL stores the item under the age-adjusted concept while the value is the unadjusted index, or the reverse. Both are read, so the risk is in the label, not in coverage.

**Confidence.** Medium.

## 4. sofa.sql

**Representation.**
- One value per person, from value_as_number.
- Concepts: 36684937 "Sequential Organ Failure Assessment" (SNOMED) and 1616852 "SOFA Total Score" (LOINC) come first. 1616328 "Sequential Organ Failure Assessment SOFA" (LOINC) comes second.
- The non-standard source concepts 37156961, 37394662 and 37394663 are also read through *_source_concept_id (E2).
- MEASUREMENT comes before OBSERVATION. Then closest to index_date, then row id.
- Persons without a value are absent, which is how rows.csv wants them (mean over patients with a value).

**Alternatives.** Rebuilding SOFA from its components was rejected (E6, E7).

**Main risk.** A local concept, or a SOFA component stored under the total-score concept.

**Confidence.** Medium.

## 5. isolates.sql

**Representation.** One row per blood-culture isolate of the index episode (items 93 to 99).

Building blocks:
- **BCR:** as in cohort.sql.
- **Organism rows:**
  - MEASUREMENT rows whose value is an organism and whose concept is not in the MDRO set;
  - OBSERVATION rows whose value or attribute is an organism, whose concept is not MDRO, whose value is not 37017134 / 37018321, and which are not negated.

Isolates are collected in four steps:
- **i1:** a BCR whose value is an organism.
- **i2:** an organism row linked to a BCR whose own value is not an organism. One isolate per row.
- **i2b:** an organism OBSERVATION linked to a blood specimen within the ED episode, not already found in i1 or i2.
- **i3:** a positive BCR with no organism, for persons who have no organism isolate. organism_concept_id is NULL for these.

isolate_id is built from the row the organism comes from.

**aetiology:** a CASE in the order given in rows.csv:
1. exact match on the five named species: 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae;
2. then desc. 4166716 "Enterobacterales";
3. then the residual category "Other bacteria".

**mdro = 1** when any row in the isolate's context shows MDRO. The context is the isolate's own row, its BCR, linked specimens, and the MEASUREMENT / OBSERVATION / CONDITION rows linked to any of these. A row shows MDRO when:
- its value is in the MDRO set, or
- its attribute is in the MDRO set and is not negated, or
- it is a condition whose concept is in the MDRO set, or
- the organism itself is in desc. 37017134.

The MDRO set is desc. 37017134 "Multidrug-resistant bacteria", 37018321 "Extensively drug resistant bacteria" and 37016308 "Infection caused by multi drug resistant bacteria", plus the explicit ids 36307673, 1621092, 1988251, 21491103, 3032808, 3034634, 3035240, 36311052 and 4201099.

**Alternatives.**
- Organism under the specimen or the culture test (E3/E8): covered by i1, i2 and i2b.
- MDRO as a value or as an attribute: both covered.
- Pairing isolates by date was rejected (E8).

**Basis.** E1, E3, E5, E8, E9, E11.

**Main risks.**
- Several isolates per culture coded only as several values on one BCR row (handled), versus an organism row with no link (lost).
- MRSA coded as 4019195 falls in "Other bacteria", because rows.csv asks for an exact code.

**Confidence.** Medium-low.

## 6. phenotypes.sql

**Representation.**
- For each isolate, the phenotype codes 1 to 12 of item 99 are derived from resistant results: value_as_concept_id 4148441 or 45878594 "Resistant".
- The results come from MEASUREMENT or OBSERVATION rows in the isolate's context (as in isolates.sql).
- The susceptibility test is identified by LOINC name, matched case-insensitively on "<drug> [susceptibility]...":

| Code | Drug |
|---|---|
| 1 | ampicillin / penicillin / penicillin G |
| 2 | methicillin / oxacillin |
| 3 | vancomycin |
| 4 | amoxicillin + clavulanate |
| 5 | piperacillin + tazobactam |
| 6 | ceftriaxone / cefotaxime |
| 7 | cefepime |
| 8 | ceftazidime |
| 9 | ciprofloxacin |
| 10 | meropenem |
| 11 | ceftolozane + tazobactam |
| 12 | ceftazidime + avibactam |

- The match is case-insensitive because LOINC uses tall-man spelling (cefTRIAXone).

**Alternatives.** A phenotype concept stored directly, such as "Methicillin resistant S. aureus", is not used as a phenotype source. The 12 codes are drug-level categories, and no standard concept matches them one to one (E7).

**Main risk.** The phenotype is stored only as a local code or a free-text value. Or the categories in item 99 are defined on Gram stain plus drug, which name matching cannot see.

**Confidence.** Low.

---

## 7. Rows s3_06 and s3_07

| Row | Representation | Alternatives | Basis | Main risk | Confidence |
|---|---|---|---|---|---|
| s3_06 Over 65 | age.sql logic, age ≥ 66 completed years | Item 8 is not read directly: rows.csv defines it by completed years (E11), and it has no specific standard concept | E11, E6 | Year-only birth dates | High |
| s3_07 Men | PERSON.gender_concept_id = 8507 MALE | — | CDM PERSON convention | None material | High |

## 8. Symptom rows (item 33, repeatable; template T-SYM)

All symptom rows use desc. of the listed concepts, condition plus observation, with no date window. Exclusions keep a concept that has its own row from being counted twice (E7, E11).

| Row | Concept set | Alternatives / exclusions | Main risk | Conf. |
|---|---|---|---|---|
| s3_09 Fever | desc. 437663 Fever, minus desc. 4328373 Pyrexia of unknown origin and 4141062 Fever > 100.4 F | PUO is a diagnosis, not the symptom; 4141062 is the measured sign that belongs to s3_29 | The ETL uses 4178904 or 37162916 for the symptom | Medium |
| s3_10 Shortness of breath | desc. 312437 Dyspnea | — | — | High |
| s3_11 Cough | desc. 254761 Cough | — | — | High |
| s3_12 Abdominal pain | desc. 200219 Abdominal pain, minus desc. 4167250 Renal pain | Renal pain (and renal angle pain) sits under abdominal pain but has its own row, s3_16 | Flank pain coded under abdominal pain | Medium |
| s3_13 Vomiting | desc. 441408 Vomiting | — | — | High |
| s3_14 Dysuria | desc. 197684 Dysuria | — | — | High |
| s3_15 Diarrhoea | desc. 196523 Diarrhea | — | — | High |
| s3_16 Pain in the renal fossa | desc. 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain | All three are common translations of "dolor en fosa renal" | Coded as abdominal pain | Medium-low |
| s3_17 Joint pain | desc. 77074 Pain of joint | — | — | High |
| s3_18 Nausea | desc. 31967 Nausea | — | — | High |
| s3_19 Skin lesions | desc. 4316083 Skin lesion | Cellulitis and other skin infections are not under it, so site-of-infection concepts do not leak in | — | Medium |
| s3_20 Cephalalgia | desc. 378253 Headache | — | — | High |
| s3_21 Rib pain | desc. 4182327 Rib pain | — | Coded as chest wall pain | Medium |
| s3_22 Pollakiuria | desc. 4012368 Increased frequency of urination (Observation domain) | Read from both tables | — | High |
| s3_23 Mucous membranes lesions | desc. 4318379 Disorder of mucous membrane, 442121 Mucosal ulcer, 37016130 Lesion of oral mucosa | Stomatitis is under 4318379 | The broad parent takes in non-lesion mucosal disorders | Medium |
| s3_24 Tenesmus | desc. 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder; plus a source-concept branch (records with concept 0 and source concept 4149860 Tenesmus, 4012229, 3532823, 4279274, 4010540, 4118585, 4012228) | 4149860 is deprecated with no "Maps to", so E2 applies. 4012365 "No tenesmus" is a negation and is not included | The ETL maps tenesmus to a parent symptom | Medium-low |

## 9. Sign rows (items 36 to 59; template T-SYM)

| Row | Concept set | Alternatives | Main risk | Conf. |
|---|---|---|---|---|
| s3_26 Tachycardia | desc. 444070 Tachycardia | Heart rate values are not used (the item is Yes/No; E6) | — | High |
| s3_27 Hypoxaemia | desc. 437390 Hypoxemia, 4306572 Hypoxia, 40493512 Oxygen saturation below reference range; also a MEASUREMENT branch (40493512 is Measurement domain), excluding negated values and value 0 | SpO2 values are not used (E6) | Represented as SpO2 with an abnormal flag only | Medium |
| s3_28 Hypotension | desc. 317002 Low blood pressure | Blood pressure values are not used | — | High |
| s3_29 Fever (sign, item 36 = 2) | desc. 37162916 Hyperthermia, plus exactly 4178904 Body temperature above reference range and 4141062 Fever > 100.4 F; MEASUREMENT branch as in s3_27 | The symptom Fever 437663 is left out, because it is s3_09; temperature values are not used (E6, E11) | The ETL codes item 36 = 2 as 437663 Fever, which would make this row empty | Medium-low |
| s3_30 Tachypnoea | desc. 317376 Tachypnea | — | — | High |
| s3_31 Altered mental status | desc. 436222 Altered mental status (Observation domain) | Glasgow Coma Scale values are not used | Coded as confusion or delirium outside this tree | Medium |
| s3_32 Hypothermia (item 36 = 1) | desc. 3661548 Body temperature below reference range | — | Coded as 4.. "Hypothermia" outside the tree | Medium-low |

## 10. Comorbidity rows s3_34 to s3_42 (template T-COM)

| Row | Concept set | Alternatives / exclusions | Main risk | Conf. |
|---|---|---|---|---|
| s3_34 Diabetes | desc. 201820 Diabetes mellitus | Item 27 = 1 or 2: both levels are under 201820 | Gestational diabetes counted | High |
| s3_35 Immunosuppression | desc. 4242843 Immunosuppression, 4153516 Patient immunocompromised, 433740 Immunodeficiency disorder, minus desc. 439727 HIV infection | AIDS has its own item (24, s3_49) and its own representation; without the exclusion every AIDS patient would count here even when item 29 = No | Immunosuppressive drugs recorded only in DRUG_EXPOSURE (not read; E7) | Medium-low |
| s3_36 Neoplasia | desc. 438112 Neoplastic disease, minus desc. 432571 Malignant lymphoma and 317510 Leukemia | Lymphoma and leukaemia have their own items (22, 23) | Benign neoplasms counted | Medium |
| s3_37 Chronic kidney disease | desc. 46271022 Chronic kidney disease | Chronic renal failure is under it; dialysis dependence is not, and has its own rows | — | High |
| s3_38 Congestive heart failure | desc. 316139 Heart failure | — | — | High |
| s3_39 Chronic lung disease | desc. 4186898 Chronic lung disease, plus desc. 255573 COPD, 317009 Asthma, 256449 Bronchiectasis, 4119786 Interstitial lung disease, minus desc. 432250 Infectious disease | COPD, asthma, bronchiectasis and ILD are not under 4186898, so they are listed explicitly. Infectious descendants (for example infective exacerbations or tuberculosis) are removed so that the index pneumonia does not count | Asthma not counted in the CRF's definition | Medium |
| s3_40 Cerebrovascular disease | desc. 381591 Cerebrovascular disease | — | — | High |
| s3_41 Peripheral vascular disease | desc. 321052 Peripheral vascular disease, 317309 Peripheral arterial occlusive disease, 3654996 Peripheral arterial disease | — | — | High |
| s3_42 Dementia | desc. 4182210 Dementia | — | — | High |

The basis for every row in sections 8 to 10 is E1 (standard concepts and descendants), E3 (attribute plus value in OBSERVATION), E4 (history attribute, comorbidities only), E5 (negations excluded), E6 (no derivation from numeric values) and E11 (rows.csv definitions decide the scope).
