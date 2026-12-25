# RATIONALE: core files

## cohort.sql
**Representation.**
- **person_id:** all PERSON rows (G1).
- **index_date:** VISIT_OCCURRENCE.visit_start_date of the ED visit (G2). The first visit with visit_concept_id 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit, else the first visit, else the earliest OBSERVATION_PERIOD start.
- **sepsis:** item 46 = Yes. Read from:
  - CONDITION_OCCURRENCE.condition_concept_id in 132797 Sepsis (91302008) and descendants;
  - or OBSERVATION with observation_concept_id in that set (event shape);
  - or OBSERVATION with a current-episode attribute (G6) and value_as_concept_id in that set.

  Negations are excluded (G7). There is no date restriction.
- **bc_positive:** at least one blood-culture MEASUREMENT (G11, type A or B) that is positive: an organism in value_as_concept_id, a positive answer, or a positive string. Type A has no date restriction; type B has the guard described in G11.

**Alternatives.**
- Covered:
  - sepsis stored as an observation;
  - blood culture recorded either with a blood-specific test or with a generic test plus a blood SPECIMEN, linked by event field, FACT_RELATIONSHIP or episode (E8, E9);
  - positivity given either as the organism or as a positive answer.
- Rejected:
  - Septic shock 196236. It is not a descendant of Sepsis, and item 47 is not used for the groups (BRIEF).
  - Text matching on source values.
  - A date window for sepsis: there is no competing source of sepsis records.

**Basis.** BRIEF section 3; E1, E3, E5, E8, E9, E10.

**Main risk.** Missed records in three cases:
- sepsis stored under a question concept not in the current-episode attribute list;
- a blood-culture test concept outside both lists;
- a generic test whose specimen link uses a mechanism not read here.

**Confidence.** index_date high; sepsis medium-high; bc_positive medium.

## age.sql
**Representation.**
- First choice: OBSERVATION or MEASUREMENT value_as_number of 3022304 Age (30525-0), 4314456 Current chronological age, 3007191 Age - Reported (21612-7) or 3023631 Age calculated (29553-5). The value must be between 0 and 120; the one closest to index_date wins.
- Otherwise: completed years from PERSON.birth_datetime, then from year/month/day of birth, then index year minus year_of_birth.

**Alternatives.** The recorded age is preferred because item 4 is the reference (E11). A date of birth reconstructed from age would give a different result.

**Basis.** CDM PERSON conventions; E11.

**Main risk.**
- An ETL that stores only year_of_birth produces a ±1 error near birthdays.
- An age stored under another concept is missed, and age is computed instead.

**Confidence.** high.

## charlson.sql
**Representation.**
- Concepts, by priority: 42538860 Charlson Comorbidity Index (SNOMED 762713009), then 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension), then 1616381 Comorbidity score (LOINC 96750-5).
- MEASUREMENT first, then OBSERVATION; value_as_number not null; no descendants.
- One value per person: the first concept in that order, then the latest date, then the highest id.

**Alternatives.**
- The age-adjusted index is a fallback only, because item 28 is the plain index.
- Computing the score from the comorbidity rows is rejected: the reference is the recorded item 28.

**Basis.** E1, E11; G13.

**Main risk.** The score is stored under a concept not in the list, which would leave patients without a value. The brief says item 28 is filled for every patient, so a gap there will be visible in the results.

**Confidence.** medium.

## sofa.sql
**Representation.**
- Concepts, by priority: 36684937 Sequential Organ Failure Assessment (SNOMED 459231000124102, the standard target of the other SNOMED SOFA concepts), then 1616852 SOFA Total Score (96790-1), then 1616328 Sequential Organ Failure Assessment SOFA (96789-3).
- The same selection rule as charlson.sql. Patients without a value are absent, as the row requires.

**Alternatives.** The SOFA components (items 49-54) are not summed: the row uses item 48.

**Basis.** E11; G13.

**Main risk.** Another score concept, or the total stored in OBSERVATION with a string value.

**Confidence.** medium.

## isolates.sql
**Representation.**
- **Blood-culture rows (G11):**
  - Blood-specific tests and their descendants: 3023368, 3005745, 3006673, 1091433, 4107893, 4016944.
  - Generic tests and their descendants: 3002619, 3024461, 3013867, 3033740, 3042936, 3000494, 4189544, 4016945. These must be linked to a SPECIMEN under 4001225 Blood specimen, and pass the date or visit guard.
- **Isolates:**
  - Each row whose value_as_concept_id is under 4259632 Organism is one isolate, and that value is its organism.
  - A positive row without an organism is one isolate unless the G10 de-duplication guard applies. Its organism comes from a linked record that carries an organism, otherwise it is 0.
- **Aetiology:**
  - Exact concepts: 4011683 Escherichia coli (112283007), 4209452 Klebsiella pneumoniae (56415008), 4149419 Staphylococcus aureus (3092008), 4198675 Pseudomonas aeruginosa (52499004), 4321152 Streptococcus pneumoniae (9861002).
  - Then any descendant of 4166716 Enterobacterales gives 'Other Enterobacterales'.
  - Everything else, including 0, gives 'Other bacteria'.
- **MDRO = 1 when either:**
  - the isolate row itself has a concept or value in the MDR set; or
  - a non-negated linked record (one hop, or through a shared specimen) has a concept or value in the MDR set.

  The MDR set is these concepts with their descendants:
  - 37017134 Multidrug-resistant bacteria; 45770553 Multidrug resistant organism; 37016308 Infection caused by multi drug resistant bacteria;
  - 36307673 MDRO (LA27848-3); 1621092 Multi-resistant (LA31908-9);
  - 21491103 (78702-8); 1988251 (99780-9); 3032808, 3034634, 3035240 (MDRO identified in urine, wound, sputum).

**Alternatives.**
- Links are read from event fields, FACT_RELATIONSHIP and episodes (with the ambiguity guard); a shared specimen counts as a link.
- Rejected:
  - Matching an MDRO flag by date to an isolate (E8).
  - Using descendants for the named species: rows.csv gives exact codes (E11), and subspecies or MDR variants fall to 'Other Enterobacterales' or 'Other bacteria'.

**Basis.** BRIEF section 3 (one record per organism); E6, E8, E9, E11.

**Main risk.**
- Item 98 stored with no link to its culture row, which gives MDRO = 0.
- A culture test outside the lists.
- Polymicrobial cultures grouped in one episode, which leaves their links unknown.

**Confidence.** isolates medium; aetiology medium-high; MDRO low-medium.

## phenotypes.sql
**Representation.** For each isolate, the records linked to it (one hop, through a shared specimen, or two hops through a non-isolate record) are read. Two kinds of record give a phenotype:
- **(a) LOINC "[Susceptibility]" tests** (MEASUREMENT or OBSERVATION) whose value is Resistant (4148441 or 45878594) or whose string is R/Resistant/Resistente. The drug comes from the LOINC component name. Codes:
  - 1: ampicillin, amoxicillin, penicillin, penicillin G, penicillin V
  - 2: methicillin, oxacillin, cefoxitin
  - 3: vancomycin
  - 4: amoxicillin+clavulanate
  - 5: piperacillin+tazobactam
  - 6: ceftriaxone, cefotaxime
  - 7: cefepime
  - 8: ceftazidime
  - 9: ciprofloxacin
  - 10: meropenem
  - 11: ceftolozane+tazobactam
  - 12: ceftazidime+avibactam
- **(b) Non-negated resistant-organism or resistant-infection concepts,** with descendants, as concept or value:
  - Code 1: 4253018 Penicillin resistant Streptococcus pneumoniae; 37118023 Ampicillin resistant bacteria.
  - Code 2: 4019195 MRSA; 36716392 MR coagulase-negative staphylococcus; 37017617 MRSE; 605510 BORSA; 1674146 (LOINC MRSA answer); 44806672 Infection resistant to methicillin; 440940 MRSA infection.
  - Code 3: 4034133 VRE; 4225532 VRSA; 4249133 VISA/VRSA; 3654770; 44806675 Infection resistant to vancomycin; 4228938 VRE infection; 4229404.

**Alternatives.** Rejected:
- Inferring phenotypes from the MDRO flag or from the species.
- Using carbapenem-resistant or ESBL concepts for codes 6 and 10: they are not the same as resistance to the single drug.

**Basis.** E1 (the name match is the last resort; see G5), E3, E8.

**Main risk.**
- The name match can catch unwanted LOINC concepts. It keeps only exact component names, so the risk is low.
- The main risk is an ETL that stores the item 99 checkbox as a custom or unlinked observation, which would give empty phenotypes.

**Confidence.** low.
