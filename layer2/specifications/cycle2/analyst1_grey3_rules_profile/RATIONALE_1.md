# RATIONALE, part 1 of 4: core files and rows s3_06 to s3_24

## Notation used in all parts

- `desc(X)` means concept X and all its descendants in `@cdm.concept_ancestor`. "X alone" means the concept without
  its descendants. "minus desc(Y)" means the descendants of Y are removed from the set.
- NEG, POS, the attribute groups (ATTR_FINDING, ATTR_DX, HIST), the episode visits, episode rule Y (site and current
  episode) and episode rule X (blood cultures) are defined in ASSUMPTIONS.md. Briefly:
  - NEG is 17 "No / Negative / Absent / Not detected / Unknown" answer concepts. POS is the
    "Yes / Positive / Detected / Present" answers.
  - ATTR_FINDING is 46234710 Symptom, 46234706 Clinical finding, 4160001 Clinical finding present and
    37158808 Chief complaint.
  - ATTR_DX is 3027027 Diagnosis (LOINC), 4234469 Diagnosis (SNOMED), 46234711 Problem, 4160001 and 46234706.
  - HIST is desc(1340204 History of event), plus the non-standard history concepts 4214956, 4215685 and 4058419,
    plus 3002660 History of Past illness Narrative.
  - Episode visits are the ER visits (desc(9203 Emergency Room Visit), desc(262 Emergency Room and Inpatient
    Visit)) plus any visit starting on or after the index date.
  - Rule Y: the visit is an episode visit or is empty, and the record date is no earlier than index - 1.
  - Rule X: the visit is an episode visit, or the visit is empty and the date is no earlier than index - 1.
- "Negation checks" on an OBSERVATION row: value_as_concept_id not in NEG, qualifier_concept_id not in NEG,
  value_as_number not 0, and value_as_string not a negative word (E3, E5).
- Every entry gives the representation, the alternatives covered or rejected, the basis, the main risk and the
  confidence that the row reproduces the source value.

## Core files

### cohort.sql
- **Representation:**
  - One row per person in PERSON (brief section 3: every person is a study patient).
  - `index_date` is the earliest visit_start_date of an ER visit (desc(9203), desc(262)). If the person has none, it
    is the earliest visit of any kind, and if there is no visit, the earliest observation_period_start_date.
  - `sepsis` = 1 when either of these exists:
    - a CONDITION_OCCURRENCE row with concept in SEP;
    - an OBSERVATION row that passes the negation checks and has concept in SEP, or an ATTR_DX attribute with value
      in SEP.
  - SEP is desc(132797 Sepsis) minus desc(196236 Septic shock), minus the catheter-associated sepsis concepts
    763164 (Septicemia associated with vascular access catheter), 763165 (Sepsis associated with internal vascular
    access), 1076394 (Sepsis caused by central venous catheter in situ) and 37395591 (Line sepsis associated with
    dialysis catheter).
  - `bc_positive` = 1 when a MEASUREMENT row meets all three conditions:
    - its value is an organism (desc(4259632 Organism)) or a POS answer;
    - its test is a blood culture (desc(4107893 Blood culture) or the LOINC blood-culture tests listed in the file),
      or a generic culture test linked to a blood specimen (desc(4001225 Blood specimen)) through FACT_RELATIONSHIP
      or the event fields;
    - it meets rule X.
- **Alternatives:**
  - Septic shock is not used for the groups (brief section 3, item 47 is separate). Septic-shock concepts are
    removed from SEP so that item 47 records do not create Sepsis+ patients.
  - Catheter "line sepsis" concepts are removed because an ETL may use them for site of infection = venous catheter
    (item 45 = 8), which is not the Sepsis-3 diagnosis of item 46.
  - For generic culture tests, the specimen is read from the linked SPECIMEN row, never from the test name (E9).
  - Rule X removes blood-culture-like records of the previous-infection and colonisation forms (items 76 to 78 and
    83 to 85), which have the same structure and may also be blood cultures with organisms.
- **Basis:** brief section 3; E1, E3, E5, E8, E9 and E10; CDM tables VISIT_OCCURRENCE, SPECIMEN and
  FACT_RELATIONSHIP.
- **Main risks:**
  - Sepsis: if the ETL coded item 46 = Yes with a concept outside desc(132797).
  - BC+: the brief counts blood cultures "whatever its date". Rule X loses an ED blood culture that is linked to a
    non-episode visit, or that has no visit and is dated more than one day before the index date.
  - Index date: if the ED visit is not typed as an ER visit, the earliest visit is used, which is still correct when
    the ED visit is the only or the first visit.
- **Confidence:** medium for both columns. The index date is high.

### age.sql
- **Representation:**
  - First choice: the recorded age (item 4), taken from OBSERVATION or MEASUREMENT rows with concept 3022304 Age,
    3007191 Age - Reported, 3023631 Age calculated, 4314456 Current chronological age, 4265453 Age or
    40766621 Current age or age at death, with a value from 0 to 130. The record nearest to the index date is used.
  - Otherwise, completed years from birth_datetime to the index date. If there is no birth_datetime,
    year/month/day_of_birth are used, and as a last resort the index year minus year_of_birth.
- **Alternatives:** computing the age from the date of birth first was rejected, because item 4 is the eCRF value that
  the table uses (E11). The computation is kept as the fallback because item 3 (date of birth) is loaded into PERSON.
- **Basis:** rows.csv s3_05; CDM PERSON conventions; E11.
- **Main risk:** if the ETL stores no age record and imputes the month and day of birth, the computed age can be off
  by one year for some patients. The median and IQR are barely affected.
- **Confidence:** high.

### charlson.sql
- **Representation:**
  - MEASUREMENT or OBSERVATION rows with concept desc(42538860 Charlson Comorbidity Index) (priority 1) or
    715970 Age-adjusted Charlson comorbidity Index (priority 2).
  - The value is value_as_number, or else a purely numeric value string.
  - One value per person, chosen by priority, then nearest to the index date, then lowest record id.
- **Alternatives:**
  - Recomputing the index from the comorbidity rows was rejected: item 28 is recorded for every patient (s3_51).
  - The age-adjusted concept is kept only as a fallback, because the eCRF does not say whether age is included.
- **Basis:** E1 and E11; rows.csv s3_51.
- **Main risk:** the index is stored under another concept, or only as a source concept.
- **Confidence:** medium-high.

### sofa.sql
- **Representation:** 1616852 SOFA Total Score and 36684937 Sequential Organ Failure Assessment (priority 1), and
  1616328 Sequential Organ Failure Assessment SOFA (LOINC, priority 2). The value is chosen and selected in the same
  way as in charlson.sql.
- **Alternatives:** summing the components (items 49 to 54) was rejected. Item 48 is recorded, and patients without a
  value must be excluded (s3_53), which a sum of partial components would contradict.
- **Basis:** E1 and E11.
- **Main risk:** the total is not loaded but the components are. Those patients would then be missing.
- **Confidence:** medium-high.

### isolates.sql
- **Representation:**
  - One isolate per organism-valued blood-culture result, using the same blood-culture logic and rule X as cohort.sql.
  - A positive-flag row (POS answer with no organism) becomes an isolate only for persons who have no organism-valued
    row. Its organism comes from a linked row, else from a row on the same specimen, else it is 0.
  - Aetiology is decided by the organism concept, in this order: 4011683 Escherichia coli, 4209452 Klebsiella
    pneumoniae, 4149419 Staphylococcus aureus, 4198675 Pseudomonas aeruginosa and 4321152 Streptococcus pneumoniae
    (matched as written in the file); then desc(4166716 Enterobacterales) = Other Enterobacterales; anything else is
    Other bacteria.
  - `mdro` = 1 when an MDRO marker row is linked to the isolate through FACT_RELATIONSHIP or the event fields. The
    marker set is desc(37017134 Multidrug-resistant bacteria), desc(45770553 Multidrug resistant organism),
    desc(37018321 Extensively drug resistant bacteria) and the LOINC concepts 36307673, 1621092, 1988251 and
    21491103.
- **Alternatives:**
  - Resistant organism concepts (MRSA, ESBL and so on) are not treated as MDRO by themselves, because item 98 is a
    separate flag.
  - Linking the MDRO flag by date or by person was rejected (E8).
  - Polymicrobial cultures give one isolate per organism (brief section 3).
- **Basis:** brief section 3; E1, E6, E8 and E9.
- **Main risks:**
  - mdro: if the flag is not linked (for example, stored as an unlinked observation), every isolate gets mdro = 0 and
    the S5 total of MDRO isolates is undercounted.
  - Aetiology: if organisms are stored as non-standard concepts.
- **Confidence:** medium for the isolates and aetiology; low-medium for mdro.

### phenotypes.sql
- **Representation:** susceptibility MEASUREMENT rows that are linked to an isolate anchor and have value Resistant
  (4148441 SNOMED, 45878594 LOINC). The test is chosen from LOINC names that start with the drug name followed by
  "[Susceptibility]". The drug is converted to the item 99 code as follows:

  | Code | Drugs |
  |---|---|
  | 1 | ampicillin, penicillin, penicillin G |
  | 2 | methicillin, oxacillin, cefoxitin |
  | 3 | vancomycin |
  | 4 | amoxicillin+clavulanate |
  | 5 | piperacillin+tazobactam |
  | 6 | ceftriaxone, cefotaxime |
  | 7 | cefepime |
  | 8 | ceftazidime |
  | 9 | ciprofloxacin |
  | 10 | meropenem |
  | 11 | ceftolozane+tazobactam |
  | 12 | ceftazidime+avibactam |

- **Alternatives:**
  - Name matching is used as the last resort (E1). No LOINC hierarchy groups susceptibility tests by drug across
    methods. The pattern requires the bracket right after the drug name, so combinations such as
    ampicillin+sulbactam are not caught. It can still catch method variants of the same drug, which is wanted.
  - Pre-coordinated resistance findings (for example, "ESBL producing") are not mapped to item 99 codes, because the
    codes name resistance to specific drugs.
- **Basis:** E1, E8 and E9; brief section 3 (item 99).
- **Main risk:** if the ETL stores phenotypes as observation values or as findings, nothing is captured.
- **Confidence:** low-medium.

## Rows s3_06 and s3_07

### s3_06 Over 65
- **Representation:** an OBSERVATION of 4010349 Age more than 65 years that passes the negation checks (item 8), or a
  computed age of at least 66 (same logic as age.sql). A person with an explicitly negated 4010349 record is not
  counted through the computed branch.
- **Alternatives:** relying on computed age alone was rejected, because item 8 is recorded and the definition depends
  on it. The computed branch covers ETLs that do not load item 8.
- **Basis:** E5 and E11 (66 or more completed years).
- **Main risk:** item 8 and the age disagree in the source.
- **Confidence:** high.

### s3_07 Men
- **Representation:** person.gender_concept_id = 8507 MALE. When the concept is 0, gender_source_value is used
  (0, m, male, h, hombre, varon, varón).
- **Basis:** CDM PERSON; E2.
- **Main risk:** none significant.
- **Confidence:** high.

## Symptom rows s3_09 to s3_24 (template S)

Template S covers rows s3_09 to s3_24:
- **Representation:**
  - CONDITION_OCCURRENCE rows with the concept in the set.
  - OBSERVATION rows with the concept in the set, or with an ATTR_FINDING attribute whose value is in the set. These
    rows must pass the negation checks.
  - No time window: symptoms are recorded only for the ED episode, and the definitions do not use the onset dates.
  - History attributes are not accepted: a history of a symptom is not a current symptom (E4).
  - MEASUREMENT is not searched, because symptoms are findings.
  - Unless stated otherwise, infection descendants (desc(432250 Infectious disease)) are removed, so that
    site-of-infection or previous-infection records are not counted as symptoms.
- **Basis:** E1, E3, E4, E5 and E7.
- **Common risk:** the ETL coded a symptom with a concept outside the chosen hierarchy.

### s3_09 Fever (symptom)
- **Set:** desc(437663 Fever) minus desc(4328373 Pyrexia of unknown origin), desc(4141062 Fever greater than
  100.4 Fahrenheit) and desc(432250).
- **Alternatives:**
  - The measured-temperature concepts are kept for the sign "Fever" (s3_29), so that the symptom and the sign stay
    apart.
  - Pyrexia of unknown origin is removed because it is a previous-infection value (item 75 = 14).
- **Main risk:** if the ETL used the same concept for the symptom and the sign, both rows draw on the same records,
  and one of the two may be inflated.
- **Confidence:** medium.

### s3_10 Shortness of breath
- **Set:** desc(312437 Dyspnea) minus infection descendants.
- **Confidence:** high.

### s3_11 Cough
- **Set:** desc(254761 Cough) minus infection descendants.
- **Confidence:** high.

### s3_12 Abdominal pain
- **Set:** desc(200219 Abdominal pain) minus infection descendants.
- **Main risk:** none beyond the template.
- **Confidence:** high.

### s3_13 Vomiting
- **Set:** desc(441408 Vomiting) minus infection descendants.
- **Confidence:** high.

### s3_14 Dysuria
- **Set:** desc(197684 Dysuria) minus infection descendants.
- **Confidence:** high.

### s3_15 Diarrhoea
- **Set:** desc(196523 Diarrhea) minus infection descendants. Infectious diarrhoeal disease is a diagnosis, not the
  symptom.
- **Confidence:** high.

### s3_16 Pain in the renal fossa
- **Set:** desc(4012551 Renal angle pain), desc(4152353 Loin pain), desc(4090433 Flank pain) and
  desc(4167250 Renal pain), minus infection descendants.
- **Alternatives:** no single SNOMED concept means "renal fossa pain". The four concepts are the ones a Spanish
  "dolor en fosa renal" can be coded to.
- **Main risk:** the ETL chose a different concept, such as costovertebral angle tenderness.
- **Confidence:** medium.

### s3_17 Joint pain
- **Set:** desc(77074 Pain of joint) minus infection descendants.
- **Confidence:** high.

### s3_18 Nausea
- **Set:** desc(31967 Nausea) minus infection descendants.
- **Confidence:** high.

### s3_19 Skin lesions
- **Set:** desc(4316083 Skin lesion) minus desc(432250) and desc(438112 Neoplastic disease).
- **Alternatives:** desc(4316083) has more than 7,000 descendants, including burns and injuries. Infections are
  removed so that skin and soft-tissue site records are not counted, and neoplasms are removed so that tumour
  comorbidities are not counted.
- **Main risk:** wound or injury comorbidities recorded in the ED episode.
- **Confidence:** medium.

### s3_20 Cephalalgia
- **Set:** desc(378253 Headache) minus infection descendants.
- **Confidence:** high.

### s3_21 Rib pain
- **Set:** desc(4182327 Rib pain) minus infection descendants.
- **Confidence:** high.

### s3_22 Pollakiuria
- **Set:** desc(4012368 Increased frequency of urination) minus infection descendants. The vocabulary lists
  "Pollakiuria" as a synonym of this concept.
- **Confidence:** high.

### s3_23 Mucous membrane lesions
- **Set:** desc(4077967 Lesion of mucosa), plus 4318379 Disorder of mucous membrane alone, minus desc(432250) and
  desc(438112).
- **Alternatives:** desc(4318379) was rejected as too broad (it includes diseases of every mucosa). Only the
  concept itself is kept, because it is a plausible target for "mucous membrane lesion".
- **Main risk:** the ETL used an oral-mucosa concept outside 4077967.
- **Confidence:** medium.

### s3_24 Tenesmus
- **Set:** desc(4120294 Anorectal tenesmus) and desc(37205044 Tenesmus of urinary bladder). There is also a source
  fallback: condition_source_concept_id or observation_source_concept_id in 4149860 Tenesmus (SNOMED 267053000) and
  13 related non-standard tenesmus codes.
- **Alternatives:** 4149860 is deprecated and has no 'Maps to'. Its possible equivalents are the two standard
  concepts above. An ETL may therefore have stored concept 0 with the source concept, and E2 requires checking
  that case.
- **Main risk:** the source codes are not loaded and the target is neither of the two standard concepts.
- **Confidence:** medium-low.
