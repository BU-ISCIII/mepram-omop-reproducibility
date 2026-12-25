# RATIONALE, part 1: core files

The shared rules (A1 to A15) are in ASSUMPTIONS.md. Each entry below gives:

- the representation;
- the alternatives covered or rejected;
- what the choice rests on (expert practice E1 to E11, or the OMOP CDM v5.4 documentation);
- the main risk;
- a confidence level.

"desc(x)" means x and all its descendants, read from @cdm.concept_ancestor.

## Corrections made during delivery

- **Batch 2 rows s3_26 to s3_32** read `measurement.value_as_string`, a column that the CDM v5.4 MEASUREMENT table does not have. Batch 3 re-issued them using `measurement.value_source_value`.
- **Batch 1 files** were not re-checked against this rule. Any use of `value_as_string` on MEASUREMENT in isolates.sql, phenotypes.sql or age.sql will appear in the compile check and will be fixed then.
- **s3_60 extends A11.** A drug record dated strictly before the index also counts, whatever its visit. This keeps previous antibiotics that the ETL may have linked to the emergency visit; an empirical antibiotic is never dated before the index.

## cohort.sql

**Representation**
- **Population (A1):** one row per PERSON.
- **index_date (A2):**
  - the earliest visit_start_date of a visit_occurrence whose visit_concept_id is in desc(9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit);
  - if there is none, the earliest visit of any kind;
  - if there is none, the earliest observation_period_start_date.
- **sepsis:** 1 if any of these exist; there is no time window, because this is a single-item row (A3):
  - a condition_occurrence with condition_concept_id in desc(132797 Sepsis) minus desc(196236 Septic shock);
  - an observation whose concept is in that set and passes the A7 negation filter;
  - an observation whose value is in that set under an A6 attribute.
- **bc_positive:** 1 if the person has at least one isolate as defined in isolates.sql, whatever its date (brief section 3).

**Alternatives**
- Septic shock was not added to Sepsis+, because the brief says only item 46 is used.
- 196236 is not under Sepsis, but some septic-shock variants are, so desc(196236) is removed explicitly.
- Taking the index from observation_period first was rejected: the ED visit is the natural anchor of the episode.

**Basis:** E1, E3, E5, E10; CDM VISIT_OCCURRENCE conventions; brief section 3.

**Main risk:** the ETL records item 46 with a concept outside desc(132797), for example under a septic-shock concept.

**Confidence:** high for index_date and bc_positive mechanics; medium-high for sepsis.

## age.sql

**Representation**
- A recorded age is used first: measurement or observation with concept 3022304, 3007191 or 4265453 (age concepts), value_as_number between 0 and 120, taking the record closest to the index date.
- Otherwise age is computed at index_date from person.birth_datetime.
- If birth_datetime is missing, year_of_birth is used, with month_of_birth and day_of_birth set to safe defaults when absent or invalid.
- age = coalesce(recorded, computed), in whole years.
- s3_06 is age ≥ 66.

**Alternatives:** using only year_of_birth was rejected because it loses precision around birthdays.

**Basis:** E6 (a recorded value is not overwritten by an estimate); CDM PERSON conventions.

**Main risk:** a recorded age under another concept is missed. The computed age is then used, which differs only for birth dates near the boundary.

**Confidence:** high.

## charlson.sql

**Representation**
- measurement or observation with concept 42538860 Charlson Comorbidity Index (priority 1) or 715970 Age-adjusted Charlson comorbidity Index (priority 2).
- value_as_number between 0 and 40.
- One value per patient, chosen by priority, then closeness to the index, then the highest record id (A9).

**Alternatives:** recomputing Charlson from the comorbidity rows was rejected (E6, E7), because item 28 is recorded directly.

**Basis:** E1, E6; rows.csv says the item is filled in for every patient.

**Main risk:** the ETL stores the index under the age-adjusted concept, or only as a source value. The values would still be read under 715970, but they might be age-adjusted.

**Confidence:** medium-high.

## sofa.sql

**Representation**
- measurement or observation with concept 1616852 SOFA Total Score or 36684937 Sequential Organ Failure Assessment (priority 1), or 1616328 Sequential Organ Failure Assessment SOFA (priority 2).
- Value between 0 and 24.
- One value per patient, chosen as in A9.
- Patients with no value are absent from the output, which rows.csv requires.

**Alternatives:** computing SOFA from item 49 (PaO2/FiO2) and its sibling items was rejected (E6).

**Basis:** E1, E6.

**Main risk:** the score is stored under another scale concept.

**Confidence:** medium-high.

## isolates.sql

**Representation**
- **Blood culture record:** a measurement or observation that is current (A3) and is either:
  - a blood-named culture test: 3023368, 3005745, 3006673, 3027095, 3027759, 3017348, 3024543, 3017879, 3004730, 3007827, 3049876, 3053320, 3045060, 3045264, 3009171, 1470017, 1469621, 1175303, 1175306, 1175374, 1175589, or desc(4107893); or
  - a generic culture test (3002619, 3013867, 3011298, 3024461, 3042936, 3036944, 3007312, 3045560, 3045058, 3046647, 3043578, 3044420, 3046136, 3043867, 3053009, 3049818, 3048895, 3044387, 3046547, 3043307, 3046504, 3043007, 3043573, 3000494, 3000372, 4016945, 4189544) linked to a SPECIMEN whose specimen_concept_id is in desc(4001225 Blood specimen) (E9).
  - Links use event fields resolved by CDM field name, or fact_relationship read in both directions (A13, E8).
- **Isolate:**
  - a blood culture record whose value_as_concept_id is in desc(4259632 Organism);
  - for persons with no such record, a blood culture record with a positive value (A7 POS list) counts as an isolate. Its organism is taken from a linked record when one exists.
  - isolate_id is the first letter of the table name followed by the record id.
- **mdro = 1** if the isolate, or a record linked to it, carries an MDR concept or value that is not negated. "Linked" means directly, or through a specimen that is linked to exactly one isolate. The MDR set is desc(37017134, 45770553, 37018321, 37018324, 37016308) plus 36307673, 1621092 and 21491103.
- **aetiology** is assigned by organism_concept_id:

| Organism concept | Aetiology |
|---|---|
| 4011683 | Escherichia coli |
| 4209452 | Klebsiella pneumoniae |
| 4149419 | Staphylococcus aureus |
| 4198675 | Pseudomonas aeruginosa |
| 4321152 | Streptococcus pneumoniae |
| any other concept in desc(4166716 Enterobacterales) | Other Enterobacterales |
| anything else | Other bacteria |

**Alternatives**
- Matching species with descendants was rejected, because rows.csv defines exact species. Descendant strains fall into Other Enterobacterales or Other bacteria.
- Inferring blood specimens from dates was rejected (E8).

**Basis:** E1, E3, E8, E9, E10, E11; brief section 3.

**Main risks**
- The ETL uses a culture concept outside both lists.
- The specimen link is missing for generic tests.

**Confidence:** medium.

## phenotypes.sql

**Representation**
- For each isolate, linked susceptibility results (A13) whose concept is a LOINC antibiotic susceptibility test are mapped to codes 1 to 12:

| Code | Antibiotic tests |
|---|---|
| 1 | ampicillin, penicillin, penicillin G or penicillin V |
| 2 | methicillin or oxacillin |
| 3 | vancomycin |
| 4 | amoxicillin/clavulanate |
| 5 | piperacillin/tazobactam |
| 6 | ceftriaxone or cefotaxime |
| 7 | cefepime |
| 8 | ceftazidime |
| 9 | ciprofloxacin |
| 10 | meropenem |
| 11 | ceftolozane/tazobactam |
| 12 | ceftazidime/avibactam |

- A phenotype is marked when the value is:
  - Resistant (4148441, 45878594) or a positive value (A7 POS); or
  - null or 0 with no number, and no negative or susceptible text. Item 99 is a checkbox, so recorded presence means marked.

**Alternatives:** reading MIC numbers against breakpoints was rejected, because item 99 records the phenotype and not the MIC (E6).

**Basis:** E3, E8, E11.

**Main risk:** the ETL records phenotypes as observations with non-LOINC concepts, which would be missed.

**Confidence:** medium-low.
