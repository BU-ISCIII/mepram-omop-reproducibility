# ASSUMPTIONS.md: global decisions (revised; replaces the version in batch 1)

References: E1-E11 are the practices in `expert_practice.md`. CDM means the OMOP CDM v5.4 table specifications and data model conventions (ohdsi.github.io/CommonDataModel). Vocabulary means release v5.0 27-AUG-25 (see VOCABULARY_LOG.md). This folder had no ETL rules, no profile and no earlier specification, so every decision rests on the CDM, the OHDSI conventions, E1-E11, the data dictionary and the vocabulary.

## G1. Population and index date
- The cohort is every row of PERSON (brief §3).
- index_date is the earliest visit_start_date of an Emergency Room Visit (9203) or an Emergency Room and Inpatient Visit (262). If the patient has neither, it is the earliest visit_start_date of any visit. If there is no visit, it is the earliest observation_period_start_date. Item 2 is the ED admission date (E10). Each patient has one episode, so there is no first-episode logic.

## G2. Concept sets (E1, E2)
- Each set is standard concepts plus their descendants from `@cdm.concept_ancestor`. I use an exact concept with no descendants only when the descendants would pick up other eCRF items. Examples: Skin lesion, Lesion of mucosa, Disorder of connective tissue, Surgical procedure, Implantation procedure, Infectious disease and Bacterial infectious disease for the unknown site, Dialysis procedure, and the generic device groupers. Exclusions are written with EXCEPT.
- I never match concept names with text. Source concept fields are used only where the natural concept is non-standard and has no valid 'Maps to' (E2). The one case is the deprecated Tenesmus concepts (s3_24). drug_source_concept_id is also searched for ATC codes.
- Organisms are compared by the concept_id of the SNOMED codes given in rows.csv. Those codes are exact (E11).

## G3. Where a Yes/No or categorical answer is searched
A patient is counted when a row asserts a concept of the row's set CS in any of these forms:
- **P1.** condition_occurrence.condition_concept_id is in CS.
- **P2.** observation.observation_concept_id is in CS and the row is not negated (G4).
- **P3.** observation.value_as_concept_id is in CS and the attribute asserts presence (E3, E4):
  - **History/assertion attributes (HIST).** The whole OMOP Extension "History of event" family, 1340204-1340226: generic, "within 1 week … 10 years" and "longer than 1 week … 10 years ago". Also 4214956, 4215685 and 4207283 (non-standard concepts that map to 1340204), 3021806 and 3027619 History of Medication use, 40770405 History of Procedure, 3002660 History of Past illness, 3035885 Problem list, 4160039 Co-morbid conditions, 4160001 Clinical finding present and 46234706 Clinical finding. Rows that need a time span restrict this list:
    - s3_59 drops the attributes that go beyond one year;
    - s3_62 keeps only the "within 1 month or less" attributes;
    - s3_68 needs a "within" attribute for 37204304;
    - s3_64 needs a generic attribute;
    - s3_61 and s3_66 use only the strict history attributes.
  - **Symptoms (SYM).** 3019237, 37158808, 37158809, 46234707, 46234710, 4303401, 3025141, 4160001, 46234706.
  - **Signs (SIGN).** 4217210 Sign, 4160001, 46234706.
  - **Sites.** Any attribute that is not a history attribute.

  Family-history and negated-history attributes are never used.
- **P4.** PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE, DRUG_EXPOSURE or MEASUREMENT rows, used where the concept's domain calls for them. Vital-sign measurements count for signs when their value concept is High/Low or above/below the reference range. Temperature also counts numerically: above 38 and at most 45, or at least 25 and below 36 °C.

## G4. Negations (E5)
An OBSERVATION or MEASUREMENT row counts as negated in any of these cases:
- value_as_concept_id or qualifier_concept_id is in NEG.
- value_as_number = 0.
- the verbatim value (value_as_string, or value_source_value for MEASUREMENT) is one of '0', 'no', 'n', 'false', 'negative', 'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown' or 'desconocido'.

NEG contains: No (4188540, 45878245); Negative (9189, 45878583); Not detected (9190, 45880296); Absent (4132135, 45884086); Known absent 4253629; Not present 45878588; None (4124462, 45878582); False (4272339, 45880729); No growth (4139623, 42530718); Unknown (4129922, 45877986); Not done (4301433, 45878559); Not applicable (4294169, 45882470); Normal (4069590, 45884153); 4189457; 40481925; 4166732; 4030249; 4032324; Susceptible (4038110, 36210475).

Unknown, not-done and not-applicable answers count as not positive. Negating attribute concepts are in no set. CONDITION_OCCURRENCE has no negation field, so its rows are read as assertions.

## G5. Time windows (E11)
No date window applies by default. This covers symptoms, signs, comorbidities, sepsis, the Yes/No device and procedure risk factors, previous infection (s3_61, apart from separating the episode) and colonisation (s3_69). Dateless eCRF answers carry recording dates, not event dates, and the eCRF has no items about the current admission. Dates are used only where a row or form needs them:
- **Sites of infection (item 45):** on or after index_date, and condition status not "Resolved condition" 32906.
- **Previous infection as a plain condition or observation (s3_61):** before index_date or status 32906. History-pattern rows can have any date. For s3_66 every branch must be strictly before index_date (reference definition).
- **Previous antibiotics (s3_60):** a DRUG_EXPOSURE start or observation date on or before index + 365. DRUG_EXPOSURE rows that start on the index date are excluded, because that date belongs to the ED empirical antibiotic (item 92).
- **Hospital admission (s3_59):** a plain Hospital admission attribute must have a positive value or a date before the index date. This keeps a record of the index ED admission from counting.
- **Hospital admission within one month (s3_62):** dated records count between index - 31 and index - 1.
- **s3_72:** colonisation record dated from index - 365 to index, both included.
- **Blood culture records:** on or after index - 7 (G7).

## G6. Separating items that share concepts
- The symptom Fever excludes Pyrexia of unknown origin and 4141062. The sign Hyperthermia (s3_29) uses 37162916, 4178904 (exact), 4141062 and temperature measurements.
- Abdominal pain excludes Renal pain and Ureteric pain, which belong to the renal fossa row.
- Sites of infection are made mutually exclusive with EXCEPT:
  - Biliary, urinary, genital, obstetric and liver concepts are removed from intra-abdominal.
  - Catheter infections are removed from cardiovascular and from skin.
  - Osteoarticular concepts are removed from skin.
  - Urinary concepts are removed from obstetric-gynaecological.
- Neoplasia excludes haematological neoplasms. Immunosuppression excludes HIV/AIDS. Sepsis excludes Septic shock.
- Previous infections exclude liver disease (comorbidity), HIV/AIDS, bacteraemia/fungaemia, sepsis and septic shock.
- 37204304 Implantation procedure as a history value goes to s3_68 under a "within" attribute and to s3_64 under a generic one. ICU admission (4138933) is not part of hospital admission.

## G7. Microbiology (E8, E9)
- **Blood culture record.** A MEASUREMENT or OBSERVATION row qualifies if its concept is either:
  - a blood-specific culture test: desc(4107893), 3023368, 3005745 or 3006673; or
  - a generic culture test (desc of 4189544, 4016945, 3002619, 3024461, 3033740, 3013867, 3042936 or 46235829) linked to a SPECIMEN of desc(4001225 Blood specimen).

  The record must be dated on or after index_date - 7. There is no upper bound.
- **Isolate.** An isolate is a record whose value is an organism (desc 4259632). There are two person-level fallbacks:
  1. Positive or null-valued records with a linked organism, for patients with no organism-valued record.
  2. Bacteremia or Fungemia conditions, for patients with no culture isolate. Their organism comes from a linked row or from 'Has causative agent'.
- **BC+.** At least one isolate.
- **MDRO flag and phenotypes.** Read only through explicit links (G8).

## G8. Links (E8)
"Linked" means one of the following. Dates and persons are never used to link rows.
- a FACT_RELATIONSHIP row, in either direction and with any relationship_concept_id;
- measurement_event_id or observation_event_id together with meas_event_field_concept_id or obs_event_field_concept_id. The field concepts are 1147138/1147729 measurement, 1147165/1147762 observation, 1147049/1147822 specimen, 1147127/1147663 condition, 1147082/1147810 procedure, 1147094/1147707 drug and 1147115/1147693 device.
- for isolates, a SPECIMEN linked to exactly one isolate. For s3_66, one intermediate record is also allowed.

## G9. Numeric items
The value is value_as_number from MEASUREMENT or OBSERVATION. If that is empty, a numeric verbatim value is used. Each patient gets one value: the record closest to index_date, with ties broken by the lowest id. For Charlson, 42538860 is preferred over the age-adjusted 715970. qSOFA rows use round(value) = k.

## G10. Output
Each file holds one SELECT with CTEs and no trailing semicolon. Tables are written as `@cdm.<table>`. Persons are deduplicated with UNION or DISTINCT. isolate_id is 'M', 'O' or 'C' followed by the record id, and phenotypes.sql uses the same ids.
