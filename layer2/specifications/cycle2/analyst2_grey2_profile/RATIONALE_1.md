# Rationale, part 1: shared files

Each entry follows the brief: representation, concept set, alternatives, basis, main risk and confidence. The global rules G1–G13 in ASSUMPTIONS.md are cited, not repeated. "desc(X)" means X and all its descendants in CONCEPT_ANCESTOR.

## cohort.sql

**Representation**
- Population: every PERSON row (brief §3).
- index_date: visit_start_date of the earliest VISIT_OCCURRENCE in desc(9203 *Emergency Room Visit*, 262 *Emergency Room and Inpatient Visit*). If the person has none, the earliest visit of any type. If no visit at all, the earliest observation_period_start_date (G1).
- sepsis = 1 when any of these exists, with no time window:
  - a CONDITION_OCCURRENCE in desc(132797 *Sepsis*) minus desc(196236 *Septic shock*);
  - an OBSERVATION with that concept as attribute, not negated (G6);
  - an OBSERVATION with that concept as value under a diagnosis attribute (3027027, 4234469, 46234711, 4206460, 46234706, 4160039).
- bc_positive = 1 when the person has a positive blood-culture record or a blood organism observation in the ED episode. The definition is the same as isolates.sql (G9).

**Alternatives**
- Septic shock as part of sepsis: rejected. The groups come from item 46 (brief §3); item 47 is a different item. The descendants of 132797 named "septic shock co-occurrent…" are removed for the same reason.
- Requiring sepsis to fall in the ED context: rejected. The item is a single per-patient answer, and the 132797 concepts are not used by other items.
- Sepsis from the qSOFA or SOFA value: rejected. Item 46 is a separate clinician judgement.

**Basis**
- CDM VISIT_OCCURRENCE conventions for the ED encounter.
- Vocabulary check: 196236 is not a descendant of 132797.
- E1, E3, E5.

**Main risk**
- The ED encounter may be stored as an inpatient visit (9201) while earlier visits exist, for example previous admissions created from item 60. The fallback would then pick the wrong visit and shift every windowed row.
- Sepsis may be coded with a concept outside desc(132797).

**Confidence:** index_date high; sepsis medium-high; bc_positive medium.

## age.sql

**Representation**
- A recorded age first: MEASUREMENT or OBSERVATION with 3022304 *Age* (LOINC), 4314456 *Current chronological age* or 4265453 *Age*. value_as_number, unit empty or 9448 *year*; the record closest to index_date.
- Otherwise, completed years at index_date, computed in this order:
  - from birth_datetime;
  - from year, month and day of birth;
  - from year of birth only (year difference).

**Alternatives**
- Computing age only from PERSON: rejected as the only branch. Item 4 is a stored number, and an ETL may keep it as an observation when the birth date is partial.
- Age at visit end: rejected, because item 4 is age on admission to the ED.

**Basis:** CDM PERSON birth fields; LOINC 30525-0 = 3022304; G12.

**Main risk:** an ETL that sets the birth date to 1 January or 1 July from item 4 can shift age by one year around birthdays. This changes the median only marginally.

**Confidence:** high.

## charlson.sql

**Representation**
- MEASUREMENT or OBSERVATION with 42538860 *Charlson Comorbidity Index* (SNOMED), first choice, or 715970 *Age-adjusted Charlson comorbidity Index* (OMOP Extension), second choice.
- Value: value_as_number, or a numeric string in value_source_value or value_as_string.
- One value per person: preferred concept, then date closest to index_date, then the highest record id (G12).

**Alternatives**
- Computing Charlson from the comorbidity rows: rejected. Item 28 is a recorded value (rows.csv s3_51), and the eCRF does not hold all Charlson components.
- Descendants: none exist; exact ids only.

**Basis:** vocabulary search for "Charlson" (VOCABULARY_LOG); E6, so no value is imputed.

**Main risk**
- The ETL may store the score under a non-standard or source-only concept.
- It may store the age-adjusted index while the paper reports the plain one, or the reverse. Both are accepted; the plain one is preferred.

**Confidence:** medium-high.

## sofa.sql

**Representation**
- MEASUREMENT or OBSERVATION with:
  - 1616852 *SOFA Total Score* (LOINC 96790-1) or 36684937 *Sequential Organ Failure Assessment* (SNOMED), first choice;
  - 1616328 *Sequential Organ Failure Assessment SOFA* (LOINC panel 96789-3), second choice.
- Numeric value as for Charlson. One value per person, as for Charlson.
- Patients with no value get no row (rows.csv s3_53).

**Alternatives**
- Summing SOFA components: rejected. Item 48 is a recorded total.
- Including qSOFA concepts: rejected. They are a different score (item 58).

**Basis:** LOINC 96790-1 is the total score; G12; E6.

**Main risk:** the score stored under an unexpected concept, or only as a component panel.

**Confidence:** medium-high.

## isolates.sql

**Representation**
- One isolate = one positive blood-culture record of the ED episode (G9). It is either:
  - (a) a MEASUREMENT whose value_as_concept_id is an organism, meaning desc(4259632 *Organism*) minus the generic resistance-class organisms 37017134, 45770553 and 37118023; or
  - (b) a MEASUREMENT of a microbiology test whose value is positive (Positive, Detected, Present, Yes, Growth, Isolated…; exact names), or a 46273413 *Organism isolated in blood by culture* record that is not negated; or
  - (c) an OBSERVATION of an organism, as concept or as value but not under a history or carrier attribute, linked to a blood SPECIMEN and not linked to any culture measurement.
- Blood: the test concept states blood, or the record is linked to a blood SPECIMEN:
  - 'Has system' Blood or a blood subtype (1029919, 1029928, 1029929, 1029931, 1029932, 1029933) or *Positive blood culture* (1012572); e.g. 3023368 *Bacteria identified in Blood by Culture*;
  - 'Has specimen' to a blood specimen;
  - desc(4107893 *Blood culture*, 46273413);
  - a link to a SPECIMEN in desc(4001225 *Blood specimen*), minus 762635 *Bloody stool specimen*, 4002219 *Menstrual blood specimen* and 764128 *Pre-partum vaginal blood specimen*.
- Microbiology tests: LOINC 'Has method' culture methods (1028950 *Culture*, 1028852 *Aerobe culture*, 1028871, 1028872, 1029180, 1029343, 1018625, 1018626, 1029097), desc(4189544 *Microbial culture*), 3002619 *Bacteria identified in Specimen by Culture* (LOINC 6463-4, item 77 and item 84 coding).
- ED episode: visit in edv, or no visit and date ≥ index_date (G2). No other date limit ("whatever its date").
- Organism of a flag record: the organism of records linked to it directly (event fields or FACT_RELATIONSHIP, G8); one isolate per (record, organism).
  - An organism record that is the child of a flag record is not counted again.
  - A flag record with no organism is one isolate with organism 0, unless the same person has an organism isolate on the same specimen or the same date.
- isolate_id: 'M' or 'O' + record id (+ '-' + organism when taken from a child record).
- Aetiology: exact ids 4011683 *Escherichia coli*, 4209452 *Klebsiella pneumoniae*, 4149419 *Staphylococcus aureus*, 4198675 *Pseudomonas aeruginosa*, 4321152 *Streptococcus pneumoniae*. Then desc(4166716 *Enterobacterales*) → Other Enterobacterales. Everything else, including 0, → Other bacteria.
  - Exact ids, not descendants, because rows.csv gives exact SNOMED codes. So 4019195 *Methicillin resistant Staphylococcus aureus* is Other bacteria, and an MRSA isolate coded that way is not S. aureus. This follows the row text (E11) and is a known risk.
- mdro = 1 when a record linked to the isolate meets all of these:
  - it sits one hop away, or two hops through a node that is not another culture or organism record, or it is linked to the isolate's blood specimen and that specimen holds only this isolate;
  - its concept name, value name or source values match `multi-drug|multiple drug|multi-resist|multirres|MDRO|BMR`;
  - it is not "non-/not/no multi…";
  - it is not negated (value not negative, value_as_number ≠ 0, string not no/0/false).

**Alternatives**
- One isolate per specimen or per culture test: rejected, because item 97 is one record per organism.
- Counting every organism record without blood evidence: rejected (E9: blood comes from the linked specimen or the test, not from assumption).
- Rebuilding culture–organism links from shared dates: rejected (E8). Dates are used only to drop an organism-less flag record that duplicates an organism isolate.
- Organism descendants for the five species: rejected (E11, exact codes).

**Basis:** E8, E9, E6, E11; LOINC 'Has system'/'Has method' relationships in this vocabulary; CDM v5.4 event fields; FACT_RELATIONSHIP is symmetrical.

**Main risks**
- The ETL may store the organism in a record that is not linked to the culture and has no specimen link. That organism is then missed and the isolate becomes Other bacteria.
- The ETL may store the culture as a generic test with neither a blood specimen link nor a blood system. That culture is missed.
- The MDRO flag may be stored on the specimen when several isolates share it. It is then not attributed.

**Confidence:** isolate count medium; aetiology medium; mdro medium-low.

## phenotypes.sql

**Representation**
- The same isolates and the same neighbour records as isolates.sql.
- A neighbour states resistance when all of these hold:
  - its value is not negative and not Susceptible, Sensitive, Intermediate or Susceptible-dose dependent;
  - value_as_number ≠ 0, and the source string is not S, I, susceptible or "sensible";
  - and either its value is Resistant, Positive, Yes, Present, Detected or True, or its source value is R or resistente, or its text contains "resist".
- The antibiotic is taken from the lower-case text (concept name + value name + source values):

| Phenotype | Matched text |
|---|---|
| 1 | ampicil (not with sulbact) or penicil |
| 2 | meticil, methicil or oxacil (covers cloxacillin) |
| 3 | vancom |
| 4 | amoxicil or clavul |
| 5 | piperacil, or tazobact not with ceftoloz |
| 6 | ceftriax or cefotax |
| 7 | cefepim |
| 8 | ceftazid not with avibact |
| 9 | ciproflox or fluoroquinol |
| 10 | meropen or carbapen |
| 11 | ceftoloz |
| 12 | avibact |

- LOINC susceptibility tests exist for every one of these: 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628, 3009403, 3025242, 3004705, 3009016, 3014271. The text test covers them through their names, and also covers a local "phenotype" observation with a source value.

**Alternatives**
- An exact list of LOINC test ids only: rejected as the only branch. Item 99 is a checkbox list of phenotypes, which an ETL may store as an observation with a resistance concept and a source value, not as a LOINC susceptibility test.
- Limiting phenotypes to MDRO isolates: rejected. The table shell takes the percentage over MDRO isolates, but the phenotype rows are defined per isolate.

**Basis:** G11 (text as a last resort, because there are no standard "phenotype" concepts); E3 (read concept, value and qualifier together).

**Main risk**
- Text matching may catch "penicillinase" or class names ("carbapenemase-producing") in the wrong phenotype.
- Phenotypes stored only at specimen level with several isolates are not attributed.

**Confidence:** medium-low.
