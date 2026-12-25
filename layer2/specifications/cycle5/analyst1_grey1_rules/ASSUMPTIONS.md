# ASSUMPTIONS: global decisions

Materials used: BRIEF.md, expert_practice.md (E1-E11), inputs/ (rows.csv, S1 data dictionary, table shells) and the vocabulary files (release v5.0 27-AUG-25). This folder has no ETL rules, no instance profile and no earlier specification. So every decision rests on the OMOP CDM v5.4 specification (cdm54.html), the data model conventions, THEMIS, the Book of OHDSI, E1-E11 and the vocabulary. Notation: `desc(X)` means concept X and all its descendants in `@cdm.concept_ancestor`.

## G1. What the instance can contain
Brief section 3 says every person is a study patient and that the instance was loaded from the eCRF. I therefore assume that every clinical record comes from an item of the S1 data dictionary. A concept set can then produce false positives in only two ways: (a) records that state an absence (G5), or (b) another eCRF item whose concept falls inside the set. I checked every set against the other items of the dictionary, not against the whole of medicine. Where another item could plausibly be mapped inside a set, I subtract those descendants explicitly. Examples: renal-fossa pain is removed from abdominal pain, pyrexia of unknown origin from fever, HIV and viral hepatitis from infections and from immunosuppression, and the ED admission concepts from hospital admission. Some items have two or three equally natural target concepts (for example Hypoxemia, Hypoxia, and Oxygen saturation below reference range). In those cases I include all of them, because no other item can produce them, so the extra branch adds no false positive here (E7). Each such case is listed in RATIONALE. The vocabulary IMPACT-COHORTE is present in the instance but belongs to another cohort; it has no concept for any item of this eCRF and is not used.

## G2. Cohort and index date
- Cohort: every row of PERSON (brief section 3).
- Index date: the earliest `visit_start_date` of an emergency visit in VISIT_OCCURRENCE, where `visit_concept_id` is in desc(9203 Emergency Room Visit) or desc(262 Emergency Room and Inpatient Visit). Item 2 is the date of admission to the ED, and the CDM represents a contact with the ED as a visit (VISIT_OCCURRENCE; E10).
- Fallbacks, used only for a person with no ED visit: the earliest visit of any type, then `observation_period_start_date`. The observation period is not used first because it also covers dated history (previous infections, colonisations, antibiotics).

## G3. Clinical groups
- Sepsis (item 46 Yes): a CONDITION_OCCURRENCE in desc(132797 Sepsis), or an OBSERVATION whose `observation_concept_id` is in desc(132797) with a non-negative value (G5).
  - Septic shock (196236) is not a descendant of Sepsis in this vocabulary (its parents are Shock and Acute infectious disease), so item 47 cannot enter the group. This matches the brief.
  - No time restriction: no other item produces sepsis concepts.
- BC+ (item 95 Yes): the person has at least one isolate as defined in isolates.sql (G10, G11), or a positive result (value Positive / Detected / Yes / Present) on a blood-culture test in the ED episode.
- Isolate (one record of the blood-culture form with item 95 = Yes): a MEASUREMENT whose `value_as_concept_id` is an organism, i.e. in desc(4259632 Organism). This is the usual OMOP form of a culture result: the test is the attribute and the organism is the value (E3). Alternatively, an OBSERVATION whose `observation_concept_id` is an organism (organism concepts have domain Observation). The record must also meet all four conditions below:
  1. It is a blood culture: the test is a blood-specific culture LOINC (600-7, 17928-3, 17934-1, 601-5 and their numbered variants), or it is linked to a SPECIMEN in desc(4001225 Blood specimen) (item 96; E9), or it is linked to a blood-culture test row.
  2. It is not linked to a negative culture result (item 95 No).
  3. It is not linked to a previous-infection or colonisation record.
  4. It belongs to the ED episode (G6).

## G4. Where each kind of item is looked for
The domain of the standard concept decides the table (CDM conventions, "Concepts"). Answers to eCRF questions and negated answers can also land in OBSERVATION. The queries therefore read:
- Current findings (symptoms, signs, sepsis, site of infection): CONDITION_OCCURRENCE, plus OBSERVATION with the finding as `observation_concept_id` and a non-negative value (E3).
  - Symptoms (item 33 is a question whose answers are coded): also OBSERVATION with a symptom or complaint attribute (LOINC 75325-1 Symptom, 8661-1 Chief complaint, SNOMED Chief complaint, Complaint, Finding reported by subject) and the symptom as `value_as_concept_id`.
- Comorbidities (history): CONDITION_OCCURRENCE; OBSERVATION with the condition as attribute; and OBSERVATION with a history attribute (1340204 History of event, plus the non-standard 4214956 and 4215685) and the condition as value (E4).
  - The vocabulary maps every "History of X" concept to 1340204 with 'Maps to value' X. For example, 4163874 History of myocardial infarction maps to 1340204 with value 4329847.
- MDRO risk factors: PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE, OBSERVATION (attribute, or history value), and CONDITION_OCCURRENCE where the concept is a finding.
  - Previous admissions: also VISIT_OCCURRENCE (inpatient or ICU visits before the index date).
  - Device "in situ" findings map to 1340204 plus the insertion procedure (for example Urinary catheter in situ maps to 1340204 with value 36715149). Those values are included.
- Scores (Charlson, SOFA, qSOFA, age): `value_as_number` of MEASUREMENT and OBSERVATION (THEMIS "records with values").
- Microbiology: MEASUREMENT for the culture and organism, SPECIMEN for the specimen type, and LOINC "[Susceptibility]" measurements with value Resistant for the phenotypes (G10).
- Drugs (previous antibiotics): DRUG_EXPOSURE, matched on `drug_concept_id` or on `drug_source_concept_id` in desc(21602795 ATC J), plus OBSERVATION history with the drug as value (E4).

## G5. Negations (E5)
- CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE rows are taken as positive assertions. The CDM has no negation field there, and rule-out or negated diagnoses must not be stored in CONDITION_OCCURRENCE (cdm54 user guide).
- OBSERVATION and MEASUREMENT rows are rejected when any of the following holds:
  - `value_as_concept_id` or `qualifier_concept_id` is in NEG = {4188540 No, 45878245 No (LOINC), 9189 Negative, 9190 Not detected, 4132135 Absent, 4124462 None, 4139623 No growth, 4142856 Not isolated, 4272339 False, 763692 / 45876662 Never, 4032324 No history of, 4211787 No evidence of, 4301433 Not done, 4294169 Not applicable, 4129922 Unknown, 4069590 Normal};
  - `value_as_number` = 0 (a 0/1 answer stored as a number);
  - `value_as_string` is '0', 'no', 'n', 'false', 'absent', 'negative' or 'none'.
- Following the cdm54 OBSERVATION convention, a positive assertion has value Yes (4188539) or no value. Both are accepted.
- Attributes that state an absence (4199812 Disorder excluded, 4168192 Procedure not done, family-history attributes) are never read. The queries accept only attributes listed explicitly (E3).
- Susceptibility rows with Susceptible, Sensitive, Intermediate or Susceptible-dose dependent are not resistance phenotypes.

## G6. Presenting episode versus history (E10)
Where an item belongs to the ED episode (site of infection, blood cultures, vital-sign fallback) or explicitly to the past (previous infections, colonisations, antibiotics), each record is classified as follows.
- ED episode:
  - the record's date is on or after the index date, and its visit starts on or after the index date (the ED visit, or a later visit of the same episode); or
  - the record has no visit, and the ETL does not link records of that kind to visits for this person (no record of the same family has a visit). In that case date alone decides.
- Previous (history): dated before the index date; or without a visit when the person's records of the same kind are linked to visits; or a history-attribute observation.

This adaptive rule works for an ETL that links only episode records to the visit, for one that links nothing, and for one that links everything (dates then decide). Exceptions where a definition requires it (E11):
- Blood cultures linked to an ED visit are kept whatever their date ("whatever its date", brief section 3).
- Undated isolates from a generic culture test dated before the index are treated as previous-infection cultures. The dictionary codes previous-infection cultures with the generic LOINC 6463-4.

## G7. Time windows
The windows of the Yes/No items ("< last 12 months", "< last month", "< last 3 months") belong to the meaning of the item and are not re-checked, with these exceptions:
- s3_62 (hospital admission in the last month): items 60 and 61 can only be told apart by date, so records dated from index - 31 days up to the index date are kept. If the ETL dates both items at the index date, this row will over-count (stated in RATIONALE).
- Visit-based admissions: start in [index - 366 days, index) for 12 months, and [index - 31 days, index) for 1 month.
- s3_60, s3_66 and s3_72 apply exactly the date rules written in rows.csv (E11).

## G8. Standard versus source concepts (E2)
- Standard `*_concept_id` fields are always used first.
- Source concept fields are read only where the vocabulary shows that the natural concept is non-standard:
  - 4149860 Tenesmus (deprecated, no valid 'Maps to') and CIEL 45908185 Tenesmus;
  - drugs whose ATC code did not map (`drug_source_concept_id` in desc(ATC J));
  - 4041259 Implantation of prosthetic device and 40573496 Invasive procedure.
- Concept names are never matched as text. For scores only, a numeric `value_source_value` / `value_as_string` is parsed when `value_as_number` is empty.

## G9. Descendants
- Concept sets use desc() of precise ancestors (E1). The ancestors and exclusions are listed per row in RATIONALE.
- Exact concepts with no descendants are used where an item is generic and its descendants would be other items' concepts:
  - 4301351 Surgical procedure (non-prosthetic surgery);
  - 4322976 Procedure (invasive procedure);
  - 37204303 Insertion procedure, 4169265 Device, 4060422 Catheter, 4223622 Implant (other indwelling devices);
  - 432250 Infectious disease, 432545 Bacterial infectious disease, 132736 Bacteremia, 4331670 Infection of bloodstream (unknown site);
  - 4178904 Body temperature above reference range (its descendant 437663 Fever is the symptom concept).
- Aetiology (S4) follows rows.csv literally: the named species are exact concept matches (4011683, 4209452, 4149419, 4198675, 4321152), and Other Enterobacterales is desc(4166716 Enterobacterales) minus those species.

## G10. Links between rows (E8)
- A link graph is built from three sources:
  - FACT_RELATIONSHIP, in both directions;
  - `measurement_event_id` and `observation_event_id`, with the target table read from the name of the field concept (for example "specimen.specimen_id");
  - EPISODE_EVENT membership, with the episode as a hub.
- An isolate's MDRO flag (item 98) and phenotypes (item 99) are read from records linked directly to the isolate row, or through one hub (specimen, culture row, episode) that is linked to exactly one isolate. This guard keeps the phenotypes of one organism of a polymicrobial culture from being given to the other organism.
- Context (specimen type, culture result, visit) can also pass through a hub shared by several isolates, but never through an episode shared by several isolates.
- No link is rebuilt from dates or from the same day.

## G11. Derivations (each justified in RATIONALE)
- Age: the item-4 record (LOINC 30525-0 / 21612-7 / SNOMED Current chronological age, `value_as_number`). Otherwise, completed years between the date of birth and the index date. If only the year of birth is known, the difference between years.
- Over 65: the item-8 record (4010349 Age more than 65 years) if present. Otherwise, age >= 66 (the row definition).
- Hypothermia and hyperthermia signs: the item-36 concept. Only when a person has no record of any item-36 concept, the first ED body temperature < 36 or > 38 degrees C (item 35, using the thresholds of item 36).
- MDRO isolate: the item-98 record. A resistance phenotype linked to the isolate also implies MDRO, because item 99 describes the resistance of MDRO organisms.
- Unknown site of infection: the unknown-site concept, or (because brief/rows.csv say each patient has exactly one site) no ED-episode infection record at all. The second branch is used only when the instance holds site records for other persons.

## G12. One value per patient (charlson, sofa, qSOFA)
Preferred concept first (Charlson: 42538860 before 715970; SOFA: LOINC 96790-1, then SNOMED 36684937, then LOINC 96789-3; qSOFA: LOINC 96791-9, then SNOMED 506600). Then the earliest date, then the lowest record id.

## G13. SQL conventions
PostgreSQL, one SELECT per file, every table written as `@cdm.<table>`, only block comments, no trailing semicolon. `isolate_id` is 'M' or 'O' followed by the measurement_id or observation_id, and it is identical in isolates.sql and phenotypes.sql (same CTE text).
