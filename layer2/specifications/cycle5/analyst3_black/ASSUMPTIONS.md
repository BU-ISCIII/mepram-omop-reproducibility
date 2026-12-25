# Global assumptions (revised version, replaces the version of the first batch)

My folder holds only BRIEF.md, expert_practice.md, inputs/ and vocabulary/. It has no ETL rules, no instance profile and no earlier specification. I chose every representation from the OMOP CDM v5.4 specification and conventions, practices E1 to E11 and searches of the instance vocabulary (VOCABULARY_LOG.md). Where the CDM allows several representations and nothing in the folder decides between them, the query covers the plausible ones. Each branch is justified (E7), and RATIONALE*.md lists every alternative I covered or rejected.

## G1. Cohort
Every person in PERSON is a study patient (brief section 3), so `cohort.sql` returns every row of PERSON.

## G2. Index date
The index date is the date of admission to the ED (item 2), taken as `visit_start_date` of the ED visit: `visit_concept_id` 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit (CDM VISIT_OCCURRENCE). If there are several, I use the earliest.
- Fallback 1: the latest `visit_start_date` of any visit.
- Fallback 2: the earliest `observation_period_start_date`.

The observation period is not used first, because its start must cover history events dated before the admission.

## G3. ED episode versus history (E10)
This applies only to items that exist both in the ED episode and in the history forms: site of infection (item 45) versus previous infections (item 75); blood cultures (items 93-99) versus previous infection and colonisation cultures; empirical antibiotic (item 92) versus previous antibiotics (items 88-89).

Items 60-73 and the comorbidities have no date, and a CRF ETL often attaches every form of a patient to the single ED visit. So the record's own date is always checked, together with its visit:
- **ED episode.** Record date on or after the index date, and (no visit, or a visit that started on or after the index date), and (for conditions) `condition_status_concept_id` is not 32906 Resolved condition, and the row is not under a history attribute.
- **History.** Record date before the index date, or a visit that started before the index date, or status 32906, or an observation whose attribute is a history attribute (G5).

Items that exist in only one form (symptoms, signs, comorbidities, scores, devices) get no context filter. G3 classifies each row by its own date and visit; it never links rows to each other (E6, E8).

## G4. Concept sets (E1)
- I use standard concepts plus all their descendants through `@cdm.concept_ancestor`, which includes the concept itself.
- An explicit EXCEPT is added where the descendants of one item's concept contain another item's concept. Examples:
  - Renal pain is a child of Abdominal pain.
  - Pyrexia of unknown origin is a child of Fever.
  - Lymphoma and leukaemia are under Malignant neoplastic disease.
  - AIDS is under Immunodeficiency disorder.
  - Septic shock is removed from Sepsis.
  - Cellulitis, Erysipelas and infected skin lesions are under Skin lesion.
  - Biliary tract infection and pyelonephritis are under Infectious disease of abdomen.
  - Urinary catheter infections are under Infection associated with catheter.
  - Liver abscess and viral hepatitis are under Disease of liver.
- I use exact concepts, without descendants, when the natural concept is so generic that its descendants cover other items: Surgical procedure, Implantation procedure, Procedure, Infectious disease, Bacterial infectious disease, Body temperature above reference range, Device, Catheter, Drain, Tube, Implant, Prosthesis, Shunt, Dependence on enabling machine or device, Infection associated with catheter, and Chronic disease of respiratory system.
- Name matching is used only in the last-resort branches of G7 and G11.

## G5. Where each kind of item is searched
- **Findings and disorders:** `condition_occurrence.condition_concept_id`; `observation.observation_concept_id`, with the negation guard of G6; and `observation.value_as_concept_id`, only when the attribute asserts the value (E3). Signs also search MEASUREMENT, either as the measurement concept or as the value.
- **Attribute sets** (OBSERVATION `observation_concept_id` that gives meaning to the value):
  - Symptoms and signs: 46234710 Symptom (LOINC 75325-1), 46234706 Clinical finding (LOINC 75321-0).
  - History set H (E4): 1340204 History of event and all its descendants (the time-bounded 1340205-1340226). It also holds 4214956 History of clinical finding in subject and 4215685 History of procedure, which are non-standard and map to 1340204 with 'Maps to value' but are accepted in case they were stored unmapped.
    - Comorbidities and devices also accept 762456 Clinical finding present on admission and 46234706 Clinical finding.
    - Surgery also accepts 4058419 History of surgery.
    - Previous infections do not accept 762456, because "present on admission" describes the ED episode.
  - Site of infection: 4084383 Source of infection (non-standard SNOMED attribute, as concept or as source concept), 46234706, 762456.
  - Never accepted: family-history attributes, and negated-history attributes (40481925 No history of clinical finding in subject and its children, and "X excluded").
- **Procedures and devices:** PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE, plus OBSERVATION with an H attribute and the procedure or device as value.
- **Previous hospital and ICU admissions:** OBSERVATION (8715 Hospital admission, 4205408 Inpatient stay, 4214577 Inpatient care; ICU 4138933), and earlier inpatient or ICU stays in VISIT_OCCURRENCE (9201, 262, 32037, 32760) and VISIT_DETAIL (32037) that started before the index date, within the item's window.
- **Antibiotics:** DRUG_EXPOSURE with descendants of ATC J 21602795 (RxNorm through CONCEPT_ANCESTOR), excluding J06 and J07, in `drug_concept_id` or in `drug_source_concept_id` (ATC is the source coding of item 89).
- **Microbiology:** MEASUREMENT, SPECIMEN and their links (G9, G10). **Colonisation:** 4280828 Carrier of infectious organism and the "Colonization of ..." findings.
- **Scores** (Charlson, SOFA, qSOFA) and recorded age: `value_as_number` in MEASUREMENT or OBSERVATION. **Sex:** `person.gender_concept_id` 8507.

## G6. Negations (E5)
A row asserts its finding only if none of the following is true:
- `value_as_concept_id` or `qualifier_concept_id` is in the absence set: No 4188540/45878245; Negative 9189/45878583; Absent 4132135/45884086; Known absent 4253629; Not detected 9190/45880296; Not present 45878588; None 4124462/45878582; False 4272339/45880729; Never 763692/45876662; No growth 4139623/42530718; No history of 4032324; No past history of 4030249; No history of clinical finding in subject 40481925; Unknown 4129922/45877986; Not done 4301433/45878559.
- `value_as_number` = 0 (eCRF code 0 = No).
- `value_as_string` is a negative or unknown word.

Negated SNOMED situations are not descendants of the finding concepts, so they never match. CONDITION_OCCURRENCE has no negation field in v5.4, so a condition row is read as an assertion.

## G7. Time windows (E11)
- The row definitions decide. A window that is part of an undated item is taken from the eCRF answer and not re-checked against dates. Dates are checked only where the definition requires them: s3_60 (not more than 365 days after admission), s3_66 (infection date strictly before admission), s3_72 (colonisation date 0-365 days before admission, both limits included).
- Dated stays in VISIT_OCCURRENCE and VISIT_DETAIL are held to the item's window: 365 days for s3_59 and s3_71, 31 days for s3_62.
- Items 60 and 61 differ only by their window:
  - s3_59 accepts 1340204, the unmapped history concepts, and 1340218 within 1 year with its descendants, plus direct records.
  - s3_62 accepts only:
    - 1340216 within 1 month and its descendants;
    - direct records dated 1-31 days before the index date;
    - as a last resort (E1), a direct record whose source value names a month but not 12 months or a year.

## G8. Source concepts (E2)
Source-concept fields are searched only where the natural concept is non-standard and has no valid 'Maps to':
- 4149860 Tenesmus (deprecated, only 'Concept poss_eq to' 4120294 and 37205044);
- the non-standard attributes 4084383 Source of infection and 4058419 History of surgery.

The one other source field used is `drug_source_concept_id` for ATC, which is the documented source coding of item 89.

## G9. Links (E8)
- **One-hop links:** FACT_RELATIONSHIP rows read in both directions, and the v5.4 event fields `measurement_event_id`/`meas_event_field_concept_id` and `observation_event_id`/`obs_event_field_concept_id`. The field concepts map to domains: 1147138/1147729 Measurement (21); 1147165/1147762 Observation (27); 1147049/1147822 Specimen (36); 1147127/1147663 Condition (19).
- **Two hops** over these links are used where a form has three linked elements: previous infection to culture to MDRO flag (s3_66); carrier to culture to organism (s3_69, s3_72).
- **EPISODE_EVENT co-membership** groups the elements of one history form (s3_66, s3_69, s3_72).
  - In s3_66 an MDRO flag reached only through an episode must be dated before the index date, so an episode spanning the whole stay cannot carry over the flag of an ED blood culture.
  - Episodes are not used at isolate level (isolates, MDRO, phenotypes).
- Links are never rebuilt from dates or from the person.

## G10. Specimen and ED blood cultures (E9, E6)
- **Blood culture.** A culture row is a blood culture if:
  - its test names blood: LOINC 600-7, 17928-3, 17934-1 and their numbered variants, 601-5 and variants, 90423-5 (1176227), or SNOMED 4107893; or
  - it is linked to a SPECIMEN whose `specimen_concept_id` descends from 4001225 Blood specimen.
- A generic culture test with no linked specimen has an unknown specimen and is not a blood culture.
- **ED blood culture.** It also has to be in the ED episode under G3: measurement date on or after the index date, and no visit or a visit that started on or after the index date.

## G11. Isolates, MDRO, phenotypes
- **Isolate.** An isolate is an ED blood-culture measurement that either has an organism as its value (descendant of 4259632 Organism), or is a non-negative culture with a linked organism row.
- **isolate_id.** `'bc' || anchor measurement_id || '-' || organism_concept_id`.
- **Aetiology.** The five named species are matched on their exact concept (E11): 4011683, 4209452, 4149419, 4198675, 4321152. Other Enterobacterales is any other descendant of 4166716 Enterobacterales. Everything else is Other bacteria.
- **MDRO.** An isolate is MDRO if a non-negated multidrug-resistance row is linked to its anchor rows or is itself one of them, or if the organism concept is itself a multidrug-resistant organism.
- **Phenotypes.** A phenotype comes from a linked susceptibility test of the matching antibiotic (LOINC Hierarchy "<drug> | Isolate | Antibiotic susceptibilities" and its descendants) with value Resistant (4148441, 45878594, 1075633). It can also be linked through the MDRO row.
- **Last resort (E1).** For linked rows with concept_id 0, the source text is matched against antibiotic names and MDRO words.

## G12. Scores
At most one value per patient. I take the preferred concept first, then the record closest to the index date, then the lowest row id. No value is imputed.

## G13. Age
- If a recorded age exists (3022304, 3007191, 3023631, 4314456; value 0-120, the one closest to the index date), I use it.
- Otherwise age is the completed years from the birth date (birth_datetime, or year/month/day) to the index date. If only the year of birth exists, I use the year difference.
- "Over 65" means completed age of 66 or more.

## G14. Missing data (E6)
Nothing is imputed, and a patient with no record for an item is not returned. "Unknown" site of infection (s3_81) is an explicit value, not missing data ("unspecified is not missing"). It is taken only from explicit records in the ED episode: generic infectious disease, infection of uncertain etiology, or the Source of infection attribute with value Unknown. Patients with no site record are not counted as Unknown.

## G15. SQL conventions
PostgreSQL. Every table is written as `@cdm.<table>`. Each file holds one SELECT with CTEs and no trailing semicolon. UNION removes duplicates. Explicit concept lists are looked up in `@cdm.concept`, so an id missing from the instance simply drops out.
