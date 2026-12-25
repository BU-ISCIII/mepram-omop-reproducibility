# RATIONALE, part 1: shared conventions, core files, rows s3_06 to s3_32

Each entry uses the same headings: Table/fields, Concept set, Descendants, Values, Window, Alternatives, Rests on, Risk and Confidence. "desc(X)" means X and all its descendants in CONCEPT_ANCESTOR, which includes the row of X itself when X is standard. "exact" means the listed concept_ids only.

## 0. Shared conventions (used by many entries below)

- **Index visit and date (`ix` CTE).** The index visit is the person's first visit whose visit_concept_id is 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, or a descendant of either. If there is none, the first visit of any kind is used. index_date is that visit's start date; if the person has no visit, it is the start of the first observation period. Rests on the brief (ED admission is the index) and on E10.
- **Negation (NEG list, 24 concepts).** The list covers the "No", "Negative", "Absent", "Not detected" and "Not present" answers in SNOMED and LOINC, and is listed in ASSUMPTIONS.
  - An observation counts as a finding only if none of the following holds: its value_as_concept_id is in NEG; its qualifier_concept_id is in NEG; its value_as_number equals 0; or its value_as_string is a "no" or "negative" token.
  - A missing value counts as present, because the presence of the record states the finding (E3, E5, E6).
- **Attribute–value pattern (E3, E4).** A finding can also be stored as the value_as_concept_id of a generic attribute.
  - Current attributes: 4160001 Clinical finding present, 3027027 Diagnosis, 3025141 Reason for visit, 4206460 Problem, 3049423 Symptoms [RFC], 3013360 History of present illness.
  - History attributes: 1340204 History of event, 4214956 History of clinical finding in subject, 4188893 History of, 4215685 History of procedure, 3001062 History of past illness, 4160039 Co-morbid conditions, 3035885 Problem list – reported.
  - SNOMED "X in situ" and "H/O: X" concepts map to 1340204 with X, or the procedure that places X, as the value. The device rows rely on this.
- **Source concepts (E2).** Every branch also matches the *_source_concept_id field. Non-standard concepts that are known to be used as sources are listed explicitly, because CONCEPT_ANCESTOR holds standard concepts only.
- **Rule E, the ED episode.** A record belongs to the ED episode if its date is on or after index_date and either it is linked to the index visit, or it has no visit and its table has no record linked to any visit (E10).
- **Rule H, history.** A record is history if its date is before index_date, or it is linked to another visit, or it has no visit while its table does link records to visits (E10).
- **Rule B, blood cultures identified by specimen.** A generic culture linked to a blood specimen counts if it is linked to the index visit, or if it has no visit and is dated on or after index_date (E8, E9).
- **Links (E8).** Event fields are measurement_event_id with meas_event_field_concept_id and observation_event_id with obs_event_field_concept_id. Their field concepts are:
  - 1147127 and 1147663: condition_occurrence_id;
  - 1147138 and 1147729: measurement_id;
  - 1147165 and 1147762: observation_id;
  - 1147049 and 1147822: specimen_id.

  FACT_RELATIONSHIP rows between domains 19 (Condition), 21 (Measurement), 27 (Observation) and 36 (Specimen) are also used. Links are followed in both directions, at most two hops. No link is ever rebuilt from dates.
- **Output.** Each binary row file returns the person_id values that meet the definition (a union, so no duplicates). Persons not returned are 0. A missing item is never imputed as Yes (E6).

## 1. cohort.sql

- **Table/fields:**
  - PERSON (person_id);
  - VISIT_OCCURRENCE and OBSERVATION_PERIOD (index_date);
  - CONDITION_OCCURRENCE and OBSERVATION (sepsis);
  - MEASUREMENT, OBSERVATION, SPECIMEN and FACT_RELATIONSHIP (bc_positive).
- **Concept set, sepsis (item 46):** desc(132797 Sepsis) EXCEPT desc(196236 Septic shock), plus the non-standard source concepts 3545371, 3545372 and 3573860 "Sepsis". A record counts if it is a condition with the concept or source in the set, a non-negated observation with that concept, or a current attribute whose value is in the set.
- **Concept set, bc_positive (item 95):** a patient is BC+ when isolates.sql produces at least one isolate row for them; the cohort file repeats the same branches. A blood culture is one of:
  - one of 24 tests in the "identified in Blood by culture" family (LOINC and SNOMED: 3023368 Bacteria identified in Blood by Culture, 3005745 aerobe, 3006673 anaerobe, 3027095 #2, 3017348 #3, and so on);
  - a generic culture linked to a specimen in desc(4001225 Blood specimen) under Rule B (generic cultures: 3002619 Bacteria identified in Specimen by Culture, 3024461 Microorganism identified in Specimen by Culture, 3013867, 4189544 Microbial culture, 3042936).

  It is positive when it carries an organism, in desc(4259632 Organism), or a positive value: 9191 or 45884084 Positive, 4188539 or 45877994 Yes, 4126681 Detected, 4181412 Present.
- **Descendants:** yes, for sepsis and the organisms; septic shock is excluded because it is a separate item (47).
- **Values:** NEG excluded.
- **Window:** the ED episode for blood cultures (Rule B, index visit); none for sepsis, since the CRF holds one episode per patient.
- **Alternatives:**
  - Counting 196236 Septic shock as sepsis was rejected, because item 47 is a separate field and would add patients coded only for shock.
  - Text matching was rejected (E1).
- **Rests on:** E1, E3, E5, E8, E9; brief section 3.
- **Risk:** if the ETL wrote item 46 only as a sepsis code under 196236, sepsis is under-counted. If the culture tests are unlinked and not in the blood family, BC+ is under-counted.
- **Confidence:** medium.

## 2. age.sql

- **Table/fields:** OBSERVATION and MEASUREMENT (value_as_number, unit_concept_id); PERSON (year_of_birth, month_of_birth, day_of_birth, birth_datetime).
- **Concept set:** recorded age. Standard concepts: 3022304 Age, 3007191 Age – reported, 40766621 Current age or age at death, 4314456 Current chronological age, 4265453 Age. Source concepts: 40266879 and 40567867 Age.
- **Descendants:** no (exact).
- **Values:** 0–130, unit 0 (none) or 9448 (year). The record closest to index_date is used.
- **Window:** closest to index.
- **Alternatives:** if there is no recorded age, the age in completed years at index_date is computed from birth_datetime, or from year, month and day of birth (a missing month counts as 7, a missing day as 1).
- **Rests on:** item 4 (age on admission to the ED); E11.
- **Risk:** recorded and computed ages may differ by one year for some patients.
- **Confidence:** high.

## 3. charlson.sql

- **Table/fields:** MEASUREMENT and OBSERVATION, value_as_number.
- **Concept set:** 42538860 Charlson Comorbidity Index is preferred; 715970 Age-adjusted Charlson comorbidity index is the fallback.
- **Descendants:** no.
- **Values:** one value per patient, ordered by preferred concept, then distance to index, then latest date, then highest value.
- **Window:** closest to index.
- **Alternatives:** recomputing the index from comorbidities was rejected, because item 28 is recorded and E11 refers to it.
- **Rests on:** item 28; E7, E11.
- **Risk:** if the ETL used the age-adjusted concept for an unadjusted value, it is still taken (fallback), which is correct. If it stored the index under another concept, the value is missed.
- **Confidence:** medium-high.

## 4. sofa.sql

- **Table/fields:** MEASUREMENT and OBSERVATION, value_as_number.
- **Concept set:** standard 36684937 Sequential Organ Failure Assessment, 1616852 SOFA Total Score, 1616328 SOFA; source concepts 37156961, 37394662, 37394663, 604789.
- **Descendants:** no.
- **Values:** one value per patient, with the same ordering as charlson.sql. Patients with no value are not returned (row s3_53 excludes them).
- **Window:** closest to index.
- **Alternatives:** summing the SOFA components (items 49–54) was rejected, because the total (item 48) is recorded (E11).
- **Rests on:** item 48; E11.
- **Risk:** component scores stored under a total concept would be read as totals.
- **Confidence:** medium.

## 5. isolates.sql

- **Table/fields:** MEASUREMENT, OBSERVATION, SPECIMEN, FACT_RELATIONSHIP and the event fields.
- **Isolate rows:**
  - T1: a blood-culture measurement that carries an organism.
  - T2: an organism row linked to a blood culture that has no organism of its own.
  - T2b: an organism observation linked to a blood specimen of the ED episode that has no linked culture and no organism of its own.
  - T3: a positive culture with no organism (organism_concept_id null).
- **Aetiology:** exact 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae. desc(4166716 Enterobacterales) minus those gives "Other Enterobacterales"; everything else is "Other bacteria". The seven groups partition the isolates (rows s4_02 to s4_08).
- **MDRO (item 98):** an MDRO record attached to the isolate, its culture or its specimen (one hop; to the parent or specimen only if that parent or specimen has a single isolate). MDRO records are 45770553 Multidrug resistant organism, 37017134 Multidrug-resistant bacteria, 36307673 MDRO, 1621092 Multi-resistant, 1988251 MDR gram-negative classification and 44806682, with NEG excluded. An organism in desc(37017134, 45770553) also counts.
- **Descendants:** yes for organisms; aetiology uses exact ids for the named species, per rows.csv.
- **Window:** the ED episode.
- **Alternatives:** counting cultures instead of organisms was rejected, because the brief counts isolates.
- **Rests on:** E8, E9, E11.
- **Risk:** a culture with several organisms but no links, if any exists, is counted once per organism row. An MDRO flag that is not linked is not attributed to the isolate.
- **Confidence:** medium.

## 6. phenotypes.sql

- **Table/fields:** MEASUREMENT and OBSERVATION attached to the isolate (same attachment as isolates.sql).
- **Concept set:** susceptibility tests are matched by antibiotic name, using ILIKE on the LOINC "<antibiotic> [Susceptibility]" names (case-insensitive because LOINC writes cefTRIAXone and cefTAZidime), mapped to codes 1–12:
  - 1 ampicillin or penicillin;
  - 2 oxacillin or methicillin;
  - 3 vancomycin;
  - 4 amoxicillin-clavulanate;
  - 5 piperacillin-tazobactam;
  - 6 ceftriaxone or cefotaxime;
  - 7 cefepime;
  - 8 ceftazidime;
  - 9 ciprofloxacin;
  - 10 meropenem;
  - 11 ceftolozane-tazobactam;
  - 12 ceftazidime-avibactam.

  The value must be 4148441 or 45878594 Resistant. Resistant-organism concepts also count: desc(4019195 MRSA, 46272514 Methicillin-resistant Staphylococcus) gives 2; desc(4034133 VRE, 4225532 VRSA, 4249133 VISA/VRSA) gives 3; desc(4253018 penicillin-resistant S. pneumoniae, 37118023 ampicillin-resistant bacteria) gives 1.
- **Descendants:** yes, for the organism concepts.
- **Window:** follows the isolate.
- **Alternatives:** text matching on susceptibility names is used, and it is the only text matching in the delivery. It is a last resort (E1): the vocabulary has no hierarchy that groups LOINC susceptibility tests by antibiotic.
- **Rests on:** item 99; E1, E8.
- **Risk:** if the ETL stored the phenotype as a coded value rather than as susceptibility results, phenotypes are missed.
- **Confidence:** low-medium.

## 7. s3_06 Over 65

- **Table/fields:** OBSERVATION; PERSON.
- **Concept set:** 4010349 Age more than 65 years (exact).
- **Values:** if the item is recorded, it decides the row: Yes if any record is non-negated. Otherwise the age in completed years at index_date must be 66 or more.
- **Window:** index.
- **Alternatives:** age alone was rejected, because the item is recorded (E11).
- **Rests on:** item 8; E5, E11.
- **Risk:** minimal.
- **Confidence:** high.

## 8. s3_07 Men

- **Table/fields:** PERSON (gender_concept_id, gender_source_concept_id).
- **Concept set:** 8507 MALE.
- **Values:** gender_concept_id = 8507, or gender_concept_id 0 or null with source 8507.
- **Alternatives:** none.
- **Rests on:** item 5; CDM conventions.
- **Risk:** minimal.
- **Confidence:** high.

## 9. Symptom rows s3_09 to s3_24 (item 33, repeatable)

These rows share one template:
- **Table/fields:** CONDITION_OCCURRENCE (concept or source); OBSERVATION (concept or source, non-negated); OBSERVATION as attribute–value, with a current or history attribute and a non-negated qualifier.
- **Window:** none (the CRF has one episode).
- **Alternatives:** restricting to the ED visit was rejected, because symptoms may be dated at onset (item 34), which precedes the visit. Text matching was rejected (E1).
- **Rests on:** E1, E3, E5, E11.
- **Shared risk:** if the ETL coded a symptom outside the chosen hierarchy, the row is under-counted.

One entry per row:

- **s3_09 Fever (value 1):** desc(437663 Fever) EXCEPT desc(4328373 Pyrexia of unknown origin, 4141062 Fever greater than 100.4 °F). The exclusions keep the previous-infection "FUO" category and the sign row apart. Risk: if the sign "hyperthermia" (item 36) was coded as a bare Fever condition, it lands here (see s3_29). Confidence: medium.
- **s3_10 Shortness of breath (value 3):** desc(312437 Dyspnea). Confidence: high.
- **s3_11 Cough (value 2):** desc(254761 Cough). Confidence: high.
- **s3_12 Abdominal pain (value 11):** desc(200219 Abdominal pain) EXCEPT the renal-fossa concepts (desc 4152353 Loin pain, 4167250 Renal pain, 4090433 Flank pain, 4012551 Renal angle pain, 4010657 Renal angle tenderness), so the two rows stay disjoint. Confidence: medium-high.
- **s3_13 Vomiting (value 10):** desc(441408 Vomiting). Confidence: high.
- **s3_14 Dysuria (value 5):** desc(197684 Dysuria). Confidence: high.
- **s3_15 Diarrhoea (value 12):** desc(196523 Diarrhea). Confidence: high.
- **s3_16 Pain in the renal fossa (value 8):** desc(4152353, 4167250, 4090433, 4012551, 4010657). The concept chosen by the ETL is uncertain; loin and flank pain are the closest SNOMED terms. Confidence: medium.
- **s3_17 Joint pain (value 16):** desc(77074 Joint pain). Confidence: high.
- **s3_18 Nausea (value 9):** desc(31967 Nausea). Confidence: high.
- **s3_19 Skin lesions (value 13):** desc(4316083) EXCEPT the skin-infection subtrees desc(201093, 435613, 4320030), so that infections, which belong to the site of infection, do not count as the symptom. Risk: a generic "skin lesion" coded elsewhere is missed. Confidence: medium.
- **s3_20 Cephalalgia (value 15):** desc(378253 Headache). Confidence: high.
- **s3_21 Rib pain (value 4):** desc(4182327) plus 4010016 exact. Confidence: medium.
- **s3_22 Pollakiuria (value 6):** desc(4012368) plus 200843, 40519497, 40447486 (frequency of micturition variants). Confidence: medium.
- **s3_23 Mucous membranes lesions (value 14):** desc(4077967) plus 4318379. Confidence: medium-low.
- **s3_24 Tenesmus (value 7):** desc(4120294, 37205044) plus 15 non-standard tenesmus source concepts. "No tenesmus" (4012365, 40304490) is excluded. Confidence: medium.

## 10. Sign rows s3_26 to s3_32 (items 36, 38, 40, 42, 44, 59)

These rows share one template:
- **Table/fields:** the symptom template restricted to current attributes, plus:
  - MEASUREMENT with the finding concept (non-negated);
  - MEASUREMENT or OBSERVATION of the vital sign whose value_as_concept_id is the finding or a directional value. High: 4328749, 45876384, 4084765 Above reference range, 4146067 and 36032515 Increased, 1620380 Elevated. Low: 4267416, 45881666, 4083207 Below reference range, 4053347 and 1990315 Decreased.
- **Values:** numeric thresholds are never applied. The rows are the recorded Yes/No items (E11), not values recomputed from items 35, 37, 39, 41 and 43.
- **Window:** none.
- **Alternatives:** deriving the sign from the vital value (for example heart rate above 90) was rejected under E11.
- **Rests on:** E3, E11.
- **Shared risk:** if the ETL wrote the sign only as a numeric vital with no flag, the row is under-counted. That is by design.

One entry per row:

- **s3_26 Tachycardia:** desc(444070 Tachycardia). Heart-rate attributes: 3027018 Heart rate, 3003841, 4239408, 4301868 Pulse rate; value High. Confidence: medium-high.
- **s3_27 Hypoxaemia:** desc(437390 Hypoxemia, 4306572 Hypoxia), plus 45883922 and 40510985. SpO2 attributes: 40762499, 3016502, 3013502, 4011919, 4196147, 3024385; value Low. Confidence: medium.
- **s3_28 Hypotension:** desc(317002 Low blood pressure), plus 40316030, 40350983, 45876625 and 45877010. Blood-pressure, systolic and mean arterial pressure attributes: 3004249, 4152194, 3027598, 4239021, 4326744, 36203185, 40758413; value Low. Confidence: medium.
- **s3_29 Fever (sign, item 36 = 2):** desc(37162916 Hyperthermia), plus 4178904 Body temperature above reference range, 4166729, 4141062, 40263096, 4273765, 40616788. Temperature attributes: 3020891, 4302666, 45771331, 3006322, 3022060, 3025085, 3025163. Value: the finding, 437663 Fever or High.
  - A bare 437663 Fever condition is never counted, because it is the symptom.
  - Risk: if the ETL coded item 36 = 2 as a bare Fever condition, this row under-counts and s3_09 over-counts.
  - Confidence: medium-low.
- **s3_30 Tachypnoea:** desc(317376 Tachypnea), plus 40478545. Respiratory-rate attributes: 3024171, 4313591; value High. Confidence: medium-high.
- **s3_31 Altered mental status (item 59):** desc(436222 Altered mental status), plus 36307852 (LOINC answer "altered level of consciousness"). Confidence: medium.
- **s3_32 Hypothermia (item 36 = 1):** desc(435371 Hypothermia), plus 3661548 Body temperature below reference range. Temperature attributes; value Low. Confidence: medium.
