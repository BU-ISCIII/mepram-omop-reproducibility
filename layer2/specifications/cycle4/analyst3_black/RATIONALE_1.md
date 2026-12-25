# RATIONALE, part 1 of 3: core files and rows s3_06 to s3_24

Terms used in every entry:

- **D**: the concept and all its descendants, through CONCEPT_ANCESTOR. **exact**: the concept only.
- **Guard**: the negation filter of ASSUMPTIONS.md (E5). A record is dropped when any of these holds:
  - value_as_concept_id or qualifier_concept_id is in the NEG set (No, Absent, Negative, Not detected, …);
  - value_as_number = 0;
  - value_as_string is a negative word.
- **Index date**: the earliest visit whose visit_concept_id is in D(9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit). If there is none, the earliest visit of any type; if there is none, the earliest observation period start.
- **Link graph**: the explicit links between records (E8). It is built from measurement_event_id with meas_event_field_concept_id, observation_event_id with obs_event_field_concept_id, and FACT_RELATIONSHIP in both directions. It is followed for at most two steps. Links are never rebuilt from dates.

## cohort.sql
- **Representation:** one row per PERSON, with index_date as defined above.
  - sepsis = 1 if CONDITION_OCCURRENCE.condition_concept_id, or OBSERVATION.observation_concept_id (with the guard), is in the sepsis set.
  - bc_positive = 1 if the person has at least one isolate, using the same logic as isolates.sql.
- **Concept set:** 132797 Sepsis (D), minus 196236 Septic shock (D). Visits: 9203 and 262 (D).
- **Descendants:** yes.
- **Value constraints:** the guard, on OBSERVATION rows.
- **Time window:** none on the sepsis record. bc_positive takes the isolates window (culture record dated on or after the index date).
- **Alternatives:**
  - Counting septic shock as sepsis: rejected. Item 46 is sepsis, septic shock is a separate state, and 196236 is not a descendant of 132797.
  - Matching sepsis by text: rejected (E1).
  - Taking positivity from a "positive" culture result without an organism: kept only as the last fallback (candidate C in isolates.sql).
- **Basis:** E1, E5, E11. CDM: visit_concept_id; condition and observation domains.
- **Main risk:** item 46 may be stored as a Yes/No answer on a question concept, so sepsis would not appear as a condition concept.
- **Confidence:** medium.

## age.sql
- **Representation:** the recorded age is used first: OBSERVATION or MEASUREMENT value_as_number for 3022304 Age, 3007191 Age - Reported or 4314456 Current chronological age, taking the record closest to the index date. Otherwise, completed years between PERSON birth date and the index date. birth_datetime is used if present; otherwise make_date(year_of_birth, month or 7, day or 15).
- **Concept set:** 3022304, 3007191, 4314456.
- **Descendants:** no (exact concepts).
- **Value constraints:** value_as_number must not be null.
- **Time window:** the age record closest to the index date.
- **Alternatives:** computing age from year_of_birth only was rejected: it can be one year off. The mid-year default is used only when month or day is missing.
- **Basis:** E3, E7, E11 (item 4 "Age on admission to ED"). CDM: PERSON birth fields.
- **Main risk:** if only year_of_birth is filled, the mid-year default can move patients across the 65/66 border.
- **Confidence:** high.

## charlson.sql
- **Representation:** MEASUREMENT first, then OBSERVATION. The value is value_as_number, or value_as_string when it is numeric. The latest record is used.
- **Concept set:** 42538860 Charlson Comorbidity Index (priority 1); 715970 Age-adjusted Charlson comorbidity Index (fallback).
- **Descendants:** no.
- **Value constraints:** numeric value only.
- **Time window:** none. The latest record is used, because the item is collected once per patient.
- **Alternatives:**
  - Recomputing the index from the comorbidity rows: rejected (E7; item 28 is a recorded score).
  - Using the age-adjusted score as the main concept: rejected. It is used only when no plain index exists.
- **Basis:** E1, E3, E11 (s3_51: "the item is filled in for every patient").
- **Main risk:** if the ETL stored the age-adjusted score under 42538860, or the reverse.
- **Confidence:** medium.

## sofa.sql
- **Representation:** MEASUREMENT or OBSERVATION value_as_number. One value per person: the record closest to the ED (index) date. Concept priority breaks ties.
- **Concept set:** 1616852 SOFA Total Score, then 36684937 Sequential Organ Failure Assessment, then 1616328 Sequential Organ Failure Assessment SOFA.
- **Descendants:** no.
- **Value constraints:** numeric. Persons without a value are not returned (s3_53 excludes them).
- **Time window:** closest to the index date.
- **Alternatives:**
  - Summing SOFA organ subscores: rejected (E7). The item is the total score.
  - qSOFA concepts: excluded here; they are handled in s3_54 to s3_57.
- **Basis:** E1, E11.
- **Main risk:** the total score stored under an organ-subscore concept.
- **Confidence:** medium.

## isolates.sql
- **Representation:** one row per blood-culture organism record of the ED episode. There are three candidate forms, used in order of precedence:
  - **A:** a MEASUREMENT whose value_as_concept_id is an organism (the culture test is in measurement_concept_id).
  - **B:** an OBSERVATION whose observation_concept_id is an organism, with the guard.
  - **C:** a culture-test MEASUREMENT with a positive value and no organism. It is used only for persons with no A or B record, and gives organism_concept_id 0 and aetiology "Other bacteria".
  - B is used only for persons with no A record.
- **Blood:** a record counts as blood when any of these holds:
  - the test concept is a blood culture test;
  - it is linked (link graph) to a SPECIMEN in D(4001225 Blood specimen) (E9);
  - it is linked to a blood culture measurement;
  - it reaches a blood specimen in two steps.
- **MDRO:** a positive MDRO assertion linked to the isolate (itself, one step, or two steps without passing through a specimen, a visit or another isolate). Alternatively, the organism concept itself is in D(37017134, 45770553).
- **Concept set:**
  - Organisms: D(4259632 Organism), minus 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism and 4249826 Resistant bacteria.
  - Culture tests: D of 4189544 Microbial culture, 4107893 Blood culture, and the LOINC culture panels 3023368, 3002619, 3024461, 3005745, 3006673, 3013867, 3011298, 3042936, 3000494, 3000372, 3009171, 1176227, 3004730, 3007827, 3017348, 3017879, 1469621, 1470017, 1617249. The blood subset is defined in ASSUMPTIONS.md.
  - MDRO attributes: D of 37017134, 45770553, 21491103, 1988251, 36304673 and 37016308.
  - MDRO values: 36307673 Multidrug-resistant organism (MDRO) and 1621092 Multi-resistant.
  - Aetiology, exact concepts:
    - 4011683 Escherichia coli
    - 4209452 Klebsiella pneumoniae
    - 4149419 Staphylococcus aureus
    - 4198675 Pseudomonas aeruginosa
    - 4321152 Streptococcus pneumoniae
  - Other Enterobacterales: D(4166716 Enterobacterales), minus the two named species. Everything else is "Other bacteria".
- **Descendants:** yes for organisms, tests and Enterobacterales. No for the five named species (exact, as rows s4_02 to s4_06 define).
- **Value constraints:** NEG excluded on the organism and on the MDRO assertion.
- **Time window:** culture record date on or after the index date. This separates the ED blood culture from previous-infection and colonisation cultures.
- **Alternatives:**
  - Visit linkage as the ED discriminator: rejected, because it depends too much on how visits were built.
  - Linking records by date: rejected (E8).
  - Text matching on organism names: rejected (E1).
- **Basis:** E1, E8, E9, E11. CDM v5.4 event-field links and FACT_RELATIONSHIP.
- **Main risks:**
  - Blood is not identifiable when there is no specimen link and the test concept is a generic culture.
  - The MDRO flag is not linked to the isolate.
- **Confidence:** medium (aetiology); low to medium (MDRO).

## phenotypes.sql
- **Representation:** the isolates logic, plus resistance records linked to each isolate through the link graph. A record is resistant when its concept is in the phenotype set and its value is not in the non-resistant set.
- **Concept set** (LOINC susceptibility tests, "Isolate" and "Positive blood culture" panels):

  | Phenotype | Concepts |
  |---|---|
  | 1 | 37042456 Ampicillin, 3967595 Ampicillin, 37074113 Penicillin, 37052798 Penicillin G |
  | 2 | 37060998 Methicillin, 37025855 Oxacillin |
  | 3 | 37042923 Vancomycin |
  | 4 | 37038447, 3967504 Amoxicillin+Clavulanate |
  | 5 | 37055082, 3967555 Piperacillin+Tazobactam |
  | 6 | 37050543, 3967472 cefTRIAXone; 37030670, 3967634 Cefotaxime |
  | 7 | 37022081, 3967667 Cefepime |
  | 8 | 37061061, 3967521 cefTAZidime |
  | 9 | 37048138, 3967436 Ciprofloxacin |
  | 10 | 37070099, 3967285 Meropenem |
  | 11 | 37071989, 3967502 Ceftolozane+Tazobactam |
  | 12 | 37075895, 3967281 cefTAZidime+Avibactam |

  Non-resistant values: the NEG set, plus 4038110 and 36210475 Susceptible, and 4043352 and 45881795 Intermediate.
- **Descendants:** no.
- **Value constraints:** any value that is not susceptible, intermediate or negative counts as resistant.
- **Time window:** inherited from the isolate.
- **Alternatives:**
  - Deriving phenotypes from organism plus MDRO alone: rejected (E6; an attribute that is not recorded stays unknown).
  - Intermediate counted as resistant: rejected.
- **Basis:** E6, E8, E11 (item 99).
- **Main risk:** susceptibility results not linked to the isolate (they would be lost), or stored with a numeric MIC only.
- **Confidence:** low to medium.

## s3_06 Over 65
- **Representation:** age.sql logic; age >= 66 in completed years.
- **Concept set:** as age.sql.
- **Descendants:** no.
- **Value constraints:** age >= 66.
- **Time window:** at the index date.
- **Alternatives:** looking for a stored "over 65" flag (item 8) was rejected as redundant with age (E7).
- **Basis:** E11.
- **Main risk:** imputed birth day or month.
- **Confidence:** high.

## s3_07 Men
- **Representation:** PERSON.gender_concept_id = 8507 MALE.
- **Concept set:** 8507.
- **Descendants:** no.
- **Value constraints:** none.
- **Time window:** none.
- **Alternatives:** reading gender_source_value was rejected (CDM requires the standard gender concept).
- **Basis:** CDM PERSON.
- **Main risk:** none known.
- **Confidence:** high.

## Symptom rows s3_09 to s3_24 (shared pattern)
- **Representation:** CONDITION_OCCURRENCE.condition_concept_id in the set, or OBSERVATION.observation_concept_id in the set with the guard (E3, E5).
- **Time window:** none. Item 33 belongs to the ED episode, and no other form records symptoms.
- **Alternatives:** text matching was rejected (E1). Measurement forms do not apply to symptoms.
- **Basis:** E1, E3, E5, E11.

The per-row fields are below.

### s3_09 Fever (symptom)
- **Concept set:** D(437663 Fever), minus D(4328373 Pyrexia of unknown origin) and D(4260205 Hyperpyrexia).
- **Descendants:** yes.
- **Value constraints:** guard.
- **Main risk:** the ETL may have used 4178904 "Body temperature above reference range" for the symptom. That concept is reserved for the sign row s3_29, because 437663 is its child.
- **Confidence:** medium.

### s3_10 Shortness of breath
- **Concept set:** D(312437 Dyspnea).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_11 Cough
- **Concept set:** D(254761 Cough).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_12 Abdominal pain
- **Concept set:** D(200219 Abdominal pain), minus D(4167250 Renal pain). Renal pain is a child of abdominal pain and belongs to s3_16.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** flank pain coded as abdominal pain.
- **Confidence:** medium.

### s3_13 Vomiting
- **Concept set:** D(441408 Vomiting).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_14 Dysuria
- **Concept set:** D(197684 Dysuria).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_15 Diarrhoea
- **Concept set:** D(196523 Diarrhea).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_16 Pain in the renal fossa
- **Concept set:** D of 4012551 Renal angle pain, 4167250 Renal pain, 4152353 Loin pain and 4090433 Flank pain.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** the ETL may have chosen a concept outside this set.
- **Confidence:** medium.

### s3_17 Joint pain
- **Concept set:** D(77074 Pain of joint).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_18 Nausea
- **Concept set:** D(31967 Nausea).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** "Nausea and vomiting" combined concepts, if they sit under Nausea, count in both rows.
- **Confidence:** high.

### s3_19 Skin lesions
- **Concept set:** D(4316083 Skin lesion), minus D of 432250 Infectious disease, 201093 Infection of skin and/or subcutaneous tissue and 435613 Cellulitis. The skin infections are site-of-infection concepts, not symptoms.
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** the ETL may have used a generic concept such as "Eruption".
- **Confidence:** medium.

### s3_20 Cephalalgia
- **Concept set:** D(378253 Headache).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_21 Rib pain
- **Concept set:** D(4182327 Rib pain).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** chest wall pain used instead.
- **Confidence:** medium.

### s3_22 Pollakiuria
- **Concept set:** D(4012368 Increased frequency of urination).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** high.

### s3_23 Mucous membranes lesions
- **Concept set:** D(4077967 Lesion of mucosa), D(37016130 Lesion of oral mucosa), and exact 4318379 Disorder of mucous membrane and 4028076 Mucosal finding.
- **Descendants:** yes for the lesion concepts; no for the two broad parents. Their descendants include many diseases that are not lesions.
- **Value constraints:** guard.
- **Main risk:** an organ-specific mucosal concept outside these subtrees.
- **Confidence:** medium-low.

### s3_24 Tenesmus
- **Concept set:** D(4120294 Anorectal tenesmus) and D(37205044 Tenesmus of urinary bladder).
- **Descendants:** yes. **Value constraints:** guard.
- **Main risk:** low.
- **Confidence:** medium.
