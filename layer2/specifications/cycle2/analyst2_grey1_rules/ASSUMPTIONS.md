# Global assumptions (analyst without ETL rules, profile or earlier spec)

What I had: OMOP CDM v5.4 documentation, OHDSI conventions, the practices E1–E11, the instance vocabulary (v5.0 27-AUG-25, searched with grep), the data dictionary, rows.csv and table_shells.md. I did not have the ETL rules, the item-to-concept map or any profile. So every decision below picks the representation that the CDM and the conventions make most likely. Where they allow several, I added a justified alternative (brief rule 4, E7).

## G1. Population, index visit and index date
- Every person in PERSON is a study patient (brief §3). cohort.sql returns one row per PERSON row.
- Index visit: the earliest VISIT_OCCURRENCE whose visit_concept_id descends from 9203 *Emergency Room Visit* or 262 *Emergency Room and Inpatient Visit*. If the person has no such visit, the earliest visit of any type; if no visit at all, the earliest observation_period_start_date. index_date is the visit_start_date of that visit. Basis: item 2 (date of ED admission) is the visit start of the ED encounter (CDM VISIT_OCCURRENCE). The fallbacks only make sure every person has an index date.
- "ED-episode visits" (edv) are the index visit plus any later visit of the same person, for example an inpatient stay after the ED. Basis: E10.

## G2. ED-episode context and previous events (E10, E6, E8)
- An event belongs to the ED episode when its visit_occurrence_id is one of the edv visits. When visit_occurrence_id is empty, the only fallback is a date on or after index_date. For conditions and drugs I add a per-person rule: if the person has comparable records linked to the ED visit, then unlinked records count as not belonging to the ED episode. This applies to site-of-infection records versus previous-infection records, and to empirical versus previous antibiotics.
- An event is "previous" (previous infection, previous antibiotic) when it is linked to another visit, or is dated before index_date, or has no visit while the person's comparable ED records do have one. I never rebuild a link between two events from their dates (E8). Dates only set a time window.

## G3. Clinical groups
- sepsis = 1 when there is a non-negated record (G6) of a concept in the descendants of 132797 *Sepsis*, after removing the descendants of 196236 *Septic shock*. The record can be in CONDITION_OCCURRENCE, in OBSERVATION as the attribute, or in OBSERVATION as a value under a diagnosis-type attribute. In this vocabulary 196236 is not a descendant of 132797. Some "septic shock co-occurrent with…" concepts are, which is why I remove them: item 47 does not define the groups (brief §3).
- bc_positive = 1 when the person has at least one isolate (G9). cohort.sql uses the same blood, ED-episode and positive-result conditions as isolates.sql.

## G4. Concept selection (E1)
- I use standard concepts and all their descendants through @cdm.concept_ancestor. The ancestor ids are listed in each file and in RATIONALE.
- I remove descendants that another eCRF item can produce, so that two rows do not count the same record. Examples: haematological neoplasms are removed from solid neoplasia; renal, loin and flank pain from abdominal pain; HIV/AIDS from immunosuppression; pyrexia of unknown origin from the Fever symptom; liver disease, HIV, neoplasms, bacteraemia, sepsis and septic shock from the infection-site sets.
- When a broad ancestor gives descendants that other items can produce (skin or mucosal lesion), I remove infectious, neoplastic and sepsis descendants.

## G5. Where I look for a finding
- The CDM routes a record by the domain of its standard concept: Condition → CONDITION_OCCURRENCE, Procedure → PROCEDURE_OCCURRENCE, Device → DEVICE_EXPOSURE, Measurement → MEASUREMENT, Observation → OBSERVATION.
- Yes/No eCRF items can also be stored as a question and answer in OBSERVATION, with the finding as observation_concept_id and the answer in value_as_concept_id (E3). I therefore always add OBSERVATION with the finding as attribute, after removing negations (G6).
- Value-as-concept branch (E3): a concept in value_as_concept_id counts only when the attribute asserts it. Accepted attributes are the descendants of 1340204 *History of event* (OMOP Extension). In this vocabulary the SNOMED "History of X" concepts map to 1340204 plus a 'Maps to value' X, for example 4163874 → 1340204 + 4329847. The other accepted attributes are diagnosis, problem, complaint and symptom concepts: 3001062, 4160039, 3027027, 4234469, 46234711, 4206460, 46234706, 46234710, 4303401, 37158808, 37158809, 46234707 and 3025141. I never accept family-history concepts or "No history of" concepts.
- Vital-sign signs (tachycardia, tachypnoea, hypotension, hypoxaemia, hyperthermia, hypothermia) also accept a MEASUREMENT of the vital sign whose value_as_concept_id is High/Above/Abnormally high (4328749, 4084765, 4155142) or Low/Below/Abnormally low (4267416, 4083207, 4155143). This is the categorical-interpretation representation of items 36–44. I do not derive any sign from the numeric value.

## G6. Negations (E5)
A record of a finding is excluded when any of these holds:
- value_as_concept_id or qualifier_concept_id is a negative answer. These are the concepts whose name is exactly no, absent, negative, not detected, not present, known absent, none, false, normal, no growth, unknown, not done or not applicable, in any vocabulary (for example 4188540, 4132135, 9189, 9190, 4253629, 4139623).
- value_as_number = 0.
- value_as_string is no, n, 0, false, absent or negative.

Precoordinated negations ("No history of …", 4032324, 4030249) are never in a concept set because they are not descendants of the findings. A history row counts only when its attribute is a positive history concept (the descendants of 1340204). CONDITION_OCCURRENCE holds no rule-out diagnoses (CDM user guide), so condition records count as present.

## G7. History and time windows (E4, E11)
- Items with a window use the time-qualified OMOP Extension concepts. "< last 12 months" accepts 1340204, 1340219, 1340225, 1340224 and 1340218 (*History of event within 1 year*). "< last month" accepts the descendants of 1340216 (*within 1 month*). The "longer than …" chain (descendants of 1340206) never counts for windowed items.
- Comorbidities accept any history attribute and have no time window; the item has none.
- Row definitions decide the date rules (E11). s3_60 counts previous antibiotics dated up to index_date + 365 days. s3_61 and s3_69 have no date limit. s3_66 needs a date strictly before index_date. s3_72 needs a date from index_date − 365 to index_date. These dates are the event date fields of the records (drug_exposure_start_date, observation_date, condition_start_date, measurement_date).

## G8. Links between rows (E8)
I build one undirected link graph over MEASUREMENT (M), OBSERVATION (O), CONDITION_OCCURRENCE (C) and SPECIMEN (S) from two sources:
- the event fields measurement_event_id / meas_event_field_concept_id and observation_event_id / obs_event_field_concept_id. The target table is read from the CDM Field concept name, for example 1147049 or 1147822 *specimen.specimen_id* and 1147138 or 1147729 *measurement.measurement_id*;
- FACT_RELATIONSHIP, with domain concepts 19 Condition, 21 Measurement, 27 Observation and 36 Specimen, read in both directions and with any relationship concept.

EPISODE_EVENT co-membership counts as a link only in the previous-infection MDRO row. In the isolate files, records are not attributed to an isolate through a specimen or episode shared by several isolates.

## G9. Blood cultures and isolates (E9, E6, brief §3)
- A culture record is blood when either (a) the test concept states blood, or (b) it is linked to a SPECIMEN whose specimen_concept_id descends from 4001225 *Blood specimen* (excluding bloody stool, menstrual and vaginal blood specimens).
  - (a) covers LOINC tests with 'Has system' Blood or a blood subtype or *Positive blood culture* (1029919, 1012572, 1029928, 1029929, 1029931, 1029932, 1029933; e.g. 3023368, LOINC 600-7), SNOMED tests with 'Has specimen' blood, and the descendants of 4107893 *Blood culture* and 46273413 *Organism isolated in blood by culture*.
  - A generic test such as 3002619 (LOINC 6463-4) with no linked specimen is not blood (E6, E9).
- A record is positive when its value_as_concept_id is an organism (descendants of 4259632 *Organism*). The generic resistance-class organism concepts 37017134 *Multidrug-resistant bacteria*, 45770553 *Multidrug resistant organism* and 37118023 *Ampicillin resistant bacteria* are excluded, because they flag resistance and do not identify an organism. It is also positive when it is a microbiology test (LOINC culture methods, descendants of 4189544 *Microbial culture*, 3002619) and its value is Positive, Detected, Present, Yes or Growth.
- The record must be in the ED-episode context (G2). Its date is otherwise free ("whatever its date").
- One isolate = one positive blood-culture record (one eCRF record per organism):
  - The organism is the record's own organism value, or an organism held by a record linked to it directly (an organism measurement or observation child).
  - A record that carries an organism and is the child of a linked positive-flag record is not counted twice.
  - An organism observation linked only to a blood specimen is an isolate.
  - A positive record with no organism counts as one isolate (aetiology Other bacteria). It is dropped when the same person has an organism isolate on the same specimen or the same date, because then it is the item-95 flag of an isolate already counted.
- Aetiology matches the exact concept ids of the SNOMED codes in rows.csv: 4011683, 4209452, 4149419, 4198675, 4321152. Other Enterobacterales = descendants of 4166716. Everything else, including organism 0, is Other bacteria.
- MDRO and resistance phenotypes are read from the records linked to the isolate (G8): at most two hops, without passing through another culture or organism record, or records linked to its blood specimen when that specimen holds only that isolate.

## G10. Source concepts (E2)
Standard fields come first. I use source fields only where the vocabulary has no standard concept for the item:
- Tenesmus: 4149860 is deprecated and has no 'Maps to'; I also accept 4279274, 35211337, 45602017 and 45914541 in *_source_concept_id.
- Antibiotics: the ATC J classes in drug_source_concept_id.
- MDRO flags and resistance phenotypes: the source values are part of the text test (G11).

## G11. Text matching (E1, last resort)
I use text only where no standard concept represents the item:
- negative/positive answers (exact names, G6, G9);
- the MDRO flag: regular expression on the concept and value names and source values (multidrug, multi-resist, multirres…, MDRO, BMR);
- resistance phenotypes: antibiotic stems in English and Spanish, together with a resistance statement;
- prosthetic surgery: Procedure concepts named '%prosthe%'.

Each use lists in RATIONALE what it can catch by mistake.

## G12. Missing attributes and single values (E6)
- A record without the attribute a definition needs does not qualify: no specimen means not blood; no organism means Other bacteria; no visit means the date fallback of G2.
- charlson.sql, sofa.sql, age.sql and the qSOFA rows keep one value per person. The order is: preferred concept, then date closest to index_date, then the most recent record id.

## G13. Parsimony (E7)
Every extra branch (OBSERVATION question/answer, history value, vital-sign interpretation, device/procedure tables, source concepts) is justified in RATIONALE by a CDM convention or a vocabulary fact. No branch matches free text of clinical concepts, except those listed in G11.
