# ASSUMPTIONS: global decisions

Setting: no ETL rules, no instance profile, no earlier specification. Each decision rests on one or more of these:
- the OMOP CDM v5.4 specification and conventions ("CDM"; https://ohdsi.github.io/CommonDataModel/cdm54.html and dataModelConventions.html);
- the Book of OHDSI and THEMIS;
- the expert practices E1 to E11;
- the row definitions (rows.csv, applied under E11);
- the vocabulary searches in VOCABULARY_LOG.md.

## A1. Population
Every person in PERSON is a study patient (brief, section 3). cohort.sql returns one row per PERSON row.

## A2. Index date and index episode
- **ED visit:** a VISIT_OCCURRENCE row whose visit_concept_id is a descendant of 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit.
- **index_date:** the earliest ED visit_start_date. If there is none, the earliest visit_start_date of any visit. If there is none, the earliest observation_period_start_date. The eCRF captures one ED episode per patient (brief, section 3), so the ED visit is the natural carrier of item 2 (CDM VISIT_OCCURRENCE).
- **Episode visits:** all visits of the person that start on or after index_date, that is, the ED visit and any admission that follows it.

## A3. Current versus previous records (E10, E6)
Some rows must separate the ED episode from the patient's history. These are:
- site of infection;
- blood cultures, which must be told apart from cultures of previous infections;
- previous infections;
- previous antibiotics (see A11).

For these rows:
- **Current record:** its visit_occurrence_id is one of the episode visits; or, when visit_occurrence_id is empty, its date is on or after index_date.
- **Previous record:** every other record. A condition whose condition_status_concept_id is 32906 Resolved condition is also previous.

Rows about an eCRF item that no other form can produce get no date or visit restriction (E7, E11). These are symptoms, signs, comorbidities, sepsis, scores and the yes/no risk factors. A restriction there could only remove true records.

## A4. Concepts (E1)
- Concepts are standard concepts plus all their descendants from @cdm.concept_ancestor; the ancestor itself is included.
- The ancestors are the concepts that name the eCRF item. Where the vocabulary has several plausible targets for the same label, close synonyms are added.
- Subtrees that belong to another eCRF item are subtracted explicitly; RATIONALE lists them per row. Examples:
  - Renal angle pain and Renal pain sit under Abdominal pain.
  - Pyrexia of unknown origin and Hyperpyrexia sit under Fever.
  - Haematological malignancies sit under Malignant neoplastic disease.
  - HIV and viral hepatitis sit under Infectious disease.
  - Biliary, upper urinary and liver subtrees sit under Infectious disease of abdomen.
  - Catheter-related bloodstream infections sit under Infectious disease of cardiovascular system.
  - The Septic shock subtree overlaps Sepsis.
- No query matches concept names with text patterns. The one exception is the exact name of CDM field concepts (A13).
- LOINC culture and susceptibility tests are enumerated as explicit concept_id lists taken from the vocabulary.

## A5. Source concepts (E2)
Source concept fields are used only where the natural concept is non-standard and has no valid 'Maps to':
- 4149860 Tenesmus, in condition_source_concept_id and observation_source_concept_id;
- ATC classes of item 89, in drug_source_concept_id.

## A6. Where each kind of data is looked for (CDM domains; E3, E4, E7)
- **Findings and disorders** (symptoms, signs, comorbidities, sepsis, site of infection). Three representations are read:
  1. CONDITION_OCCURRENCE, with the concept as condition_concept_id.
  2. OBSERVATION, with the concept as observation_concept_id. Observation-domain findings belong here, such as 436222 Altered mental status and 4012368 Increased frequency of urination. So do question/answer encodings.
  3. OBSERVATION whose observation_concept_id is an assertion attribute and whose value_as_concept_id is the concept (E3, E4).
- **Assertion attributes:**
  - History items: 1340204 History of event and its timed variants 1340205 to 1340226; 4214956; 4215685; 40770405; 3001062; 3002660; 4160039 Co-morbid conditions; 46234711 and 4206460 Problem.
  - Symptoms: 3019237, 37158808, 37158809, 46234707, 46234710, 3013360 and 3025141 (chief complaint, complaint, symptom, history of present illness, reason for visit), plus 4206460 and 46234711 (Problem).
  - Current-episode items (sepsis, site of infection) never use the value branch, because a history attribute states a past event.
- **Vital-sign flags:** MEASUREMENT is also read.
- **Procedures and devices:** PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE, plus OBSERVATION read as above.
- **Drugs:** DRUG_EXPOSURE, plus OBSERVATION with a history attribute and the drug as value.
- **Scores:** value_as_number in MEASUREMENT and OBSERVATION.
- **Microbiology:** MEASUREMENT (and OBSERVATION) with SPECIMEN, event fields and FACT_RELATIONSHIP (A12, A13).

## A7. Negations (E5, E3, E6)
- **No negation filter:** CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and DRUG_EXPOSURE rows are taken as assertions. The CDM has no negation field in those tables, and OMOP conventions do not store negated findings there.
- **Filtered:** an OBSERVATION or MEASUREMENT row that carries the concept as its attribute is excluded when any of these holds:
  - value_as_concept_id is in NEG;
  - qualifier_concept_id is in NEG;
  - value_as_number = 0 with no value concept (0/1 coding);
  - value_as_string is a negative or unknown word: 0, no, n, false, negative, absent, not present, not detected, none, unknown, normal.
- **Value branch:** only positive assertion attributes are accepted. Negated attributes therefore never count: 40481925 No history of clinical finding in subject, 4032324 No history of, 4030249 No past history of.
- **Unknown answers:** Unknown, Don't know, Not done and Not applicable count as not present (E6).
- **NEG list:**
  - No: 4188540, 45878245
  - Negative: 9189, 45878583
  - Not detected: 9190, 45880296
  - Absent: 4132135, 45884086
  - Not present: 45878588
  - None: 4124462, 45878582
  - False: 4272339, 45880729
  - Never: 763692, 45876662
  - No growth: 4139623
  - Unknown: 4129922, 45877986
  - Don't know: 45876636
  - Not applicable: 4294169, 45882470
  - Not done: 4301433
  - Known absent: 4253629
  - Normal: 4069590, 45884153
  - Within reference range: 4084764
  - The three negated attributes above: 4032324, 4030249, 40481925
- **POS list** (positive culture results and yes answers):
  - Positive: 9191, 45884084
  - Detected: 4126681, 45877985
  - Yes: 4188539, 45877994
  - Present: 4181412, 45879438
  - True: 4135944, 45879152
  - Reactive: 4011063

## A8. Signs that have a numeric companion item
Items 36, 38, 40, 42 and 44 each sit next to a number (items 35, 37, 39, 41 and 43).
- The flag concept is read first, from condition, observation or measurement. A vital-sign measurement with a categorical "high/low" value also counts.
- A numeric threshold is used only when the instance holds no record of the flag concept set at all. This dataset-level switch covers an ETL that derived the flags and did not load them.
- Temperature thresholds come from the definition of item 36: above 38 and below 36 °C.
- The other thresholds are conventional SIRS or clinical values, used only as the fallback: HR > 90, RR > 20, SBP < 90 or MAP < 65, SpO2 < 90 %.

## A9. Scores (charlson.sql, sofa.sql, qSOFA rows)
- One value per patient. Records of the preferred concept come first; then the record closest to index_date; ties go to the highest record id.
- Charlson: 42538860 Charlson Comorbidity Index, then 715970 Age-adjusted Charlson Comorbidity Index. Value between 0 and 40.
- SOFA: 1616852 SOFA Total Score and 36684937 Sequential Organ Failure Assessment, then 1616328. Value between 0 and 24.
- qSOFA: 1616732 and 506600. Integer value between 0 and 3.

## A10. Age
- age = the recorded age at index, if one exists (3022304 Age, 3007191 Age - Reported, 4265453 Age; value 0 to 120; record closest to index). This is item 4 itself.
- Otherwise age = completed years between the birth date and index_date. The birth date is birth_datetime, or else year, month and day of birth, with a missing or invalid month or day set to 1.
- s3_06: age >= 66, as the definition states (E11).

## A11. Previous antibiotics versus the empirical ED antibiotic
- **Previous treatment:** a DRUG_EXPOSURE record whose drug is in the ATC J hierarchy (through concept_ancestor, or through an ATC drug_source_concept_id) and which is not part of the ED episode:
  - visit_occurrence_id is empty or is not an episode visit;
  - drug_exposure_start_date is at most index_date + 365 days (definition of s3_60).
- **Instances that link no drug record to any visit:** records dated on index_date are taken as the empirical ED prescription (item 92 has no date of its own) and are not counted.
- **History branch:** OBSERVATION rows with a history attribute (A6) and an anti-infective drug as value are also counted.

## A12. Blood cultures and isolates (E8, E9, E6)
- **Blood culture record:** a current record (A3) in MEASUREMENT or OBSERVATION whose concept is one of these:
  - a culture test whose name gives blood as the specimen: the explicit LOINC list, or descendants of 4107893 Blood culture;
  - a culture test that does not name the specimen (6463-4 and the like), when a linked SPECIMEN row has a descendant of 4001225 Blood specimen.

  A generic test with no specimen link has an unknown specimen and is not a blood culture (E6, E9).
- **Isolate (item 95 = Yes):**
  - every blood culture record whose value_as_concept_id is an organism (a descendant of 4259632 Organism);
  - for patients with no such record, every blood culture record with a POS value. These are isolates with no organism, classified as "Other bacteria".
  - isolate_id = 'm' or 'o' followed by measurement_id or observation_id.
- **Aetiology:** organism equal to 4011683, 4209452, 4149419, 4198675 or 4321152 (the five named species, exact match, per the definitions); otherwise a descendant of 4166716 Enterobacterales gives "Other Enterobacterales"; anything else is "Other bacteria".
- **BC+ in cohort.sql:** the patient has at least one isolate.
- **MDRO and phenotypes:** read only from records linked to the isolate (A13). A linked SPECIMEN also anchors attributes, but only when it is linked to exactly one isolate.
  - MDRO: a linked, non-negated record whose concept or value is in the MDRO set: descendants of 37017134, 45770553, 37018321, 37018324 and 37016308, plus 36307673, 1621092 and 21491103.
  - Phenotype k: a linked LOINC "<drug> [Susceptibility]" record for the drug(s) of code k whose value is Resistant (4148441, 45878594), a POS value, or empty (presence coding). Susceptible, Intermediate and NEG values are excluded.

## A13. Links (E8)
- **Event fields:** measurement_event_id and observation_event_id are followed only through their field concept. The target table is read from the exact CDM field name `<table>.<table>_id` (vocabulary_id 'CDM', concept_class_id 'Field').
- **FACT_RELATIONSHIP:** read in both directions, with domain concepts 21, 27, 36, 19, 13, 10 and 17.
- No link is rebuilt from dates.

## A14. Time windows (E11)
- s3_60: date at most index + 365.
- s3_66: date strictly before index.
- s3_72: index - 365 <= date <= index.
- s3_61 and s3_69: no date restriction.
- "< last month" items: the timed attributes 1340216, 1340217, 1340221 and 1340223, or a dated record 1 to 31 days before index.
- "< last 12 months" items: 1340218, the generic history attributes, or a dated record 0 to 365 days before index.

## A15. Output
- PostgreSQL. Tables are written @cdm.<table>. One SELECT per file.
- Row files return person_id; UNION removes duplicates.
- Results are not filtered to the cohort, because every person is a study patient.
