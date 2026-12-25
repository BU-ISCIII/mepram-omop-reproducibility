# MePRAM-Cohort ETL (REDCap eCRF to OMOP CDM v5.4): basic rules

Draft for the reproducibility test, 21 December 2026. It describes the ETL release loaded on 21 December 2026 into
the instance under test.

## Scope

These rules describe how the ETL represents the eCRF in OMOP CDM v5.4 at the structural level: which table and fields
hold each kind of item, how answers, negations and missing values are encoded, which dates and visits the rows carry,
how rows are linked to each other, and which values the ETL derives or imputes. They are the kind of information an
ETL design document gives a network analyst.

They do not contain the item-by-item mapping table (which clinical concept represents each eCRF item or answer, and
which time qualifier each history item uses). The analyst still chooses those concepts from the vocabulary. The
concept_ids quoted below are structural concepts (types, statuses, fields, relationships, answers and placeholders)
used across many items.

Each rule has an identifier. Cite the rules a query depends on.

## G. General

G1. The instance holds only study patients, one PERSON per patient. Only complete or unverified eCRF forms are loaded;
forms that are entirely empty are skipped.

G2. Every clinical row has `*_type_concept_id` = 32809 (Case Report Form). Type concepts are not used to flag derived or
imputed values.

G3. Repeatable forms (symptoms, previous infections, previous colonisations, previous antibiotic treatments, blood
cultures, other cultures) give one independent set of rows per form instance. Instances are never merged, and no rule
depends on the order of the instances.

G4. `*_source_value` fields hold the raw eCRF content (the answer code, or the open code: SNOMED CT, ICD-10-CM or ATC)
or the eCRF variable name. The variable names are not part of these rules, and analyses should rely on the concept
fields. Empty source values are NULL.

## P. Person, visit, episode and dates

P1. PERSON: `gender_concept_id` 8507 or 8532 (item 5); `year_of_birth`, `month_of_birth`, `day_of_birth` and
`birth_datetime` from item 3. Item 4 (age on admission) is not loaded: age has to be derived from the date of birth and
the index date. Item 8 (over 65 years old) answered Yes is an OBSERVATION of an age finding, with the ED visit, the
index date and no value; answered No, it gives no row. In this instance item 8 is Yes exactly in the persons whose age
in completed years on the index date, derived from the date of birth, is 66 or more.

P2. VISIT_OCCURRENCE: exactly one per person, `visit_concept_id` 9203 (Emergency Room Visit), `visit_start_date` =
item 2 (date of admission to the ED). This is the index date. `visit_end_date` is the date of the last event of the
episode within the 7 days after admission (the admission date if there is none).

P3. OBSERVATION_PERIOD: one per person, from the index date minus 365 days to the end of the visit.

P4. EPISODE: one per person (`episode_concept_id` 32533 Disease Episode, `episode_object_concept_id` 432250 Infectious
disease). EPISODE_EVENT links it to the site-of-infection condition (S1), to the empirical drug exposures (D2) and to
the rows of the ED microbiology chains (M5). `episode_start_date` is the index date, or the day before it when an ED
culture linked to the episode is dated on that day; `episode_end_date` is the latest date of the rows linked to the
episode.

P5. Visit link. Everything recorded in the ED on admission carries the ED `visit_occurrence_id`: sociodemographic
observations, comorbidities and MDRO risk factors (including their explicit "No" rows), symptoms, signs, the sepsis
form, scores, the empirical treatment and the ED cultures. Previous infections, previous colonisations and previous
antibiotic treatments happened in other contacts and have `visit_occurrence_id` NULL.

P6. Dates. Items recorded on admission are dated on the index date, with three exceptions: symptoms are dated at their
onset (index date minus the symptom duration in days), ED cultures at the culture date of the eCRF (usually between the
day before admission and 7 days after it, sometimes earlier), and the previous events (previous infections, colonisations and treatments)
at their own eCRF date.

P7. Current ED contact. Item 2 is also loaded, for every person, as an OBSERVATION of the ED contact, with the ED visit,
the index date and no value. Its concept is not a hospital admission concept and does not descend from one: the eCRF
does not record whether the patient was admitted to hospital after the ED, so no row of the instance records a current
admission. Previous admissions (items 60 and 61) follow H2 and H3: the admission concept is in `value_as_concept_id`,
never in `observation_concept_id`, and the row is dated on the index date (P6).

## V. Vocabulary

V1. All concepts are standard and valid in the vocabulary of the instance (release v5.0 27-AUG-25). When the concept
chosen for an item is not standard, the ETL writes its valid 'Maps to' target. When there is no valid 'Maps to', it
writes `*_concept_id` = 0 and keeps the original concept in `*_source_concept_id` (where the table has that field).

V2. Open codes (organisms as SNOMED CT codes, cancer types as ICD-10-CM codes, antimicrobials as ATC codes) are mapped
with 'Maps to'. A code with several valid 'Maps to' targets gives one row per target, with the same source value; count
persons or source values, not rows.

V3. Antimicrobials (ATC) give one DRUG_EXPOSURE per standard RxNorm ingredient of the ATC code: `drug_concept_id` = the
ingredient, `drug_source_concept_id` = the ATC concept, `drug_source_value` = the ATC code. A combination gives one row
per ingredient.

## H. Answers, history items and negations

H1. A clinical finding present in the ED (a symptom, a sign category, sepsis, septic shock, the site of infection) is a
CONDITION_OCCURRENCE of the finding concept; a finding whose standard concept is in the Observation domain is an
OBSERVATION with that concept in `observation_concept_id`.

H2. A past-history item (comorbidities, causes of immunosuppression, MDRO risk factors) answered Yes is an OBSERVATION
with a "History of" concept in `observation_concept_id` and the condition, procedure or healthcare-contact concept in
`value_as_concept_id`. The "History of" concept is 1340204 (History of event) or a time-qualified concept of the same
family, such as "History of event within 1 month" or "History of event within 1 year"; which one each item uses belongs
to the mapping table.

H3. Explicit "No" answers are loaded as rows, not omitted:

- no history of a condition: `observation_concept_id` 40481925 (No history of clinical finding in subject) with the
  condition concept in `value_as_concept_id`;
- no history of a procedure or healthcare contact: 4166732 (No history of procedure) with the procedure or contact
  concept as value;
- finding absent in the ED (for example hypoxaemia, altered mental status): 4189457 (Clinical finding absent) with the
  finding concept as value; sepsis and septic shock are the exception (S2);
- procedure not done in the ED (for example vasopressors): 4168192 (Procedure not done) with the procedure concept as
  value.

A query must therefore never count a row only because the finding appears in `value_as_concept_id`.

The negation rows carry no time window: the window of a history item is in its "History of" concept (H2), and the "No"
row of the same item uses the plain negation concept. For that reason H3 has two exceptions, where a "No" answer is not
loaded because another item of the same form asserts the event that the plain negation would deny:

- item 20 (neoplasia) answered No is not loaded when item 22 (lymphoma) or item 23 (leukaemia) is Yes or item 21 (cancer
  type) holds a code, because its row negates malignant neoplasms in general and would deny that malignancy;
- item 61 (hospital admission < last month) answered No is not loaded when item 60 (hospital admission < last 12 months)
  is Yes, because its row would deny the admission of item 60.

H4. An item with several answers maps each answer to its own concept: the levels of one item can map to different
concepts (for example a severity level to a more specific condition), each under the pattern of H2.
When the concept of a level does not descend in the vocabulary from the concept of the item (for example a
complication of the disease), the level also gets a row with the concept of the item, with the same date, visit and
source value, so that the concept of the item with its descendants finds every Yes answer.

H5. Signs. The measured value (temperature, heart rate, respiratory rate, systolic blood pressure, oxygen saturation)
is a MEASUREMENT with `value_as_number` and unit. The categorical sign item (hypo- or hyperthermia, tachycardia,
tachypnoea, hypotension, hypoxaemia) is a CONDITION_OCCURRENCE of the abnormal finding when present and of the
corresponding normal finding when absent (hypoxaemia absent follows H3). When the categorical item is empty and the
value is recorded, the ETL derives it with fixed thresholds: temperature below 36 or above 38 °C, heart rate above 90
per minute, respiratory rate 22 per minute or more, systolic pressure 100 mmHg or less, saturation 94 % or less.

H6. Scores (Charlson index, Karnofsky, SOFA total and its components, qSOFA) and other numeric results are MEASUREMENT
rows with `value_as_number`; scores carry unit 44777566 (score).

H7. Indwelling devices (the MDRO risk factors venous catheter, urinary catheter, nasogastric tube, prosthetic cardiac
valve and other indwelling devices) are history items under H2 and H3: 1340204 (History of event) when Yes and 4166732
(No history of procedure) when No, with the procedure that places the device (insertion or implantation) as value. That
value is the one the vocabulary gives ("Maps to value") to the SNOMED finding "<device> in situ" for the device; for
other indwelling devices the finding is Device in situ. The eCRF records that the device is present, not when it was
placed or removed, so DEVICE_EXPOSURE is not used (N1).

## S. Sepsis form

S1. The site of infection is a CONDITION_OCCURRENCE dated on the index date with `condition_status_concept_id` 32890
(Admission diagnosis). These are the only condition rows with a condition status. An empty site is loaded as the answer
Unknown (12), with the same concept.

S2. Sepsis and septic shock answered Yes are CONDITION_OCCURRENCE rows of the finding on the index date. Answered No,
they give no row: both items are mandatory in the eCRF, so a person without the condition row was answered No.

## M. Microbiology chains

M1. Each culture record of the eCRF (blood culture form, other cultures form, and the culture of each previous infection
and colonisation) gives a SPECIMEN and a culture MEASUREMENT:

- SPECIMEN: `specimen_concept_id` = the specimen type known from the form (blood for the blood culture form; urine or
  the unspecified 'Specimen' for other cultures; the unspecified 'Specimen' for previous infections and colonisations).
- Culture MEASUREMENT: `measurement_concept_id` is the LOINC culture test that names the specimen of the form and the
  kind of organism isolated, "<Bacteria|Fungus|Virus> identified in <Blood|Urine|Specimen> by Culture" (blood 600-7,
  601-5, 5883-4; urine 630-4, 40435-0, 14457-6; unspecified specimen, which includes previous infections and
  colonisations, 6463-4, 580-1, 6584-7). The kind of organism is the kingdom of the organism concept in the vocabulary.
  A negative culture has the bacteria test of its specimen; a protozoon, 38401-6 (Protozoa identified in Specimen) for
  any specimen; a record without organism (M2), 3024461 (Microorganism identified in Specimen by Culture, LOINC
  11475-1). `value_as_concept_id` 9191 (Positive) or 9189 (Negative), `meas_event_field_concept_id` 1147049
  (specimen.specimen_id) and `measurement_event_id` = the specimen_id. For blood cultures the result is item 95; the
  cultures of previous infections and colonisations are always Positive. `measurement_source_concept_id` holds the LOINC
  test "Bacteria identified in <specimen> by Culture" when the organism is a bacterium or the culture is negative, and
  is NULL otherwise.

M2. The organism of a positive culture is an OBSERVATION whose `observation_concept_id` is the organism concept (the
'Maps to' of the SNOMED CT code of the eCRF), with `obs_event_field_concept_id` 1147138 (measurement.measurement_id) and
`observation_event_id` = the measurement_id of its culture. A record without organism gets 4259632 (Organism). Negative
cultures have no organism row. The eCRF holds one organism per record, so a polymicrobial culture arrives as several
records, each with its own specimen, culture and organism; they are not grouped.

M3. The MDRO flag of an organism is an OBSERVATION of the multidrug-resistance finding concept with
`value_as_concept_id` 9191 (Yes) or 9189 (No), `obs_event_field_concept_id` 1147165 (observation.observation_id) and
`observation_event_id` = the organism observation. An empty flag gives no row.

M4. Each resistance phenotype marked for an organism is a MEASUREMENT of the LOINC susceptibility test of the
antibiotic that defines the phenotype ("<antibiotic> [Susceptibility]"), `value_as_concept_id` 45878594 (Resistant),
`meas_event_field_concept_id` 1147165 and `measurement_event_id` = the organism observation. Phenotypes are loaded only
when the MDRO flag is Yes.

M5. Every row of an ED chain (blood culture and other cultures) carries the ED visit and an EPISODE_EVENT. The chains
of previous infections and colonisations have no visit. All rows of a chain share person and date.

M6. Identifying blood cultures. The test of most blood cultures names the blood specimen (M1), but the protozoa test
and the test of a record without organism do not name any specimen; the SPECIMEN separates every blood culture from
any other culture. Blood cultures are the only cultures with `specimen_concept_id` 4001225 (Blood specimen). Other ED
cultures have 4046280 (Urine specimen) or 4048506 (Specimen), and the cultures of
previous infections and colonisations have 4048506 and no visit. 4048506 means that the form does not record the
specimen type; it is not a missing value to be filled in from other rows. In particular, it must not be inferred from the
date: most other ED cultures are dated on the same day as a blood culture of the same patient. Nor can
`measurement_source_concept_id` replace the specimen: it holds the LOINC test of the specimen ("Bacteria identified in
Blood by Culture" for blood cultures), but it is NULL when the organism is not a bacterium (M1).

## L. Previous infections and colonisations

L1. Previous infection (repeatable form): a CONDITION_OCCURRENCE of the infection syndrome, dated on the infection date,
with `condition_status_concept_id` NULL and `visit_occurrence_id` NULL, plus the chain M1 to M4 on the same date, plus a
FACT_RELATIONSHIP from the condition (`domain_concept_id_1` 19) to the organism observation (`domain_concept_id_2` 27)
with `relationship_concept_id` 44818768 (Has causative agent), and the reverse row with 44818866 (Causative agent of).
An empty syndrome is loaded as 4327875 (Infection of uncertain etiology) with `condition_source_value` NULL. The form
holds one organism per record, so a previous infection with two organisms gives two conditions.

L2. Previous colonisation (repeatable form): an OBSERVATION of the carrier state on the colonisation date
(`visit_occurrence_id` NULL), plus the chain M1 to M4, plus FACT_RELATIONSHIP 44818768 and 44818866 between the carrier
observation (domain 27) and the organism observation (domain 27).

L3. The site-of-infection condition and each empirical drug exposure are related by FACT_RELATIONSHIP 44818832 (May be
treated by) and 44818734 (May treat).

## D. Antimicrobial treatments

D1. Previous antibiotic treatment (repeatable form): DRUG_EXPOSURE rows as in V3, `visit_occurrence_id` NULL,
`drug_exposure_start_date` = the administration date of the eCRF, `drug_exposure_end_date` = start + duration in days
- 1 (start + 29 days when the duration is missing). The route is not loaded. A record without antimicrobial is not
loaded.

D2. Empirical treatment in the ED: DRUG_EXPOSURE rows as in V3, with the ED visit, start and end on the index date.

## N. Not loaded

N1. Item 4 (age) as said in P1; symptom and treatment durations (used only for dates); the route of previous treatments.
DEATH, LOCATION and DEVICE_EXPOSURE are empty (devices follow H7).
