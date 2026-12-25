# RATIONALE, part 1 of 3: core files and rows s3_06 to s3_32

Notation:
- desc(X) means concept X and all its descendants in CONCEPT_ANCESTOR.
- NEG is the negation set of ASSUMPTIONS G5.
- E1-E11 are the rules in expert_practice.md.
- "CDM" means the OMOP CDM v5.4 documentation and conventions (ohdsi.github.io/CommonDataModel). THEMIS means the OHDSI THEMIS conventions.
- All concept_ids were checked in vocabulary/concept.tsv (release v5.0 27-AUG-25). The searches are in VOCABULARY_LOG.md.

Every entry gives the representation, the concepts, descendants, value constraints, time window, alternatives, basis, main risk and confidence.

## Shared templates

### Template S (symptom rows s3_09 to s3_24, item 33)
- **Representation:** three branches.
  - CONDITION_OCCURRENCE with the symptom concept.
  - OBSERVATION with the symptom as `observation_concept_id` and a value that is not negative. CDM OBSERVATION convention: a positive assertion is Yes (4188539) or has no value.
  - OBSERVATION whose attribute is a symptom or complaint question and whose `value_as_concept_id` is the symptom (E3). Item 33 is a repeatable coded question. The attributes are 46234710 Symptom (LOINC 75325-1), 3019237 Chief complaint - Reported (8661-1), 37158808 Chief complaint, 37158809 Complaint, 46234707 Complaint (LOINC 75322-8), 46234706 Clinical finding (LOINC 75321-0) and 4303401 Finding reported by subject or history provider.
- **Values:** OBSERVATION rows whose value or qualifier is in NEG, or whose value is 0, 'no' or 'false', are rejected (E5). CONDITION rows are positive assertions: the CDM does not store negated or rule-out diagnoses there.
- **Window:** none. Only item 33 produces these concepts, and the rows say "at least one record".
- **Basis:** E1, E3, E5, E7, G1, G4. The symptom concepts are in the Condition domain, except Pollakiuria, which is in the Observation domain.
- **Common risk:** the sign "Fever" (item 36 = 2) could be mapped by an ETL to 437663 Fever, the same concept as the symptom. s3_09 would then count sign-only patients. No representation can separate the two when the concept is identical. The sign row uses Hyperthermia instead (see s3_29).

### Template V (sign rows s3_26 to s3_31)
- **Representation:** three branches.
  - CONDITION_OCCURRENCE with the sign concept.
  - OBSERVATION with the sign concept and a value that is not negative.
  - MEASUREMENT with the sign concept as `measurement_concept_id` and a value that is neither in NEG nor 0. Some targets are in the Measurement domain, for example 40493512.
- **Window:** none. Only the ED items 38, 40, 42, 44 and 59 produce these concepts.
- **Rejected:** deriving the sign from the numeric items 37, 39, 41 and 43 (heart rate, respiratory rate, blood pressure, SpO2). The Yes/No items are explicit, and the dictionary gives no thresholds for them. Only item 36 states thresholds, so only temperature has a fallback (G11).

## cohort.sql
- **person_id:** every PERSON row. The brief says every person in the instance is a study patient.
- **index_date:** the earliest `visit_start_date` of a visit in desc(9203 Emergency Room Visit) or desc(262 Emergency Room and Inpatient Visit). Basis: the CDM records an ED contact as a VISIT_OCCURRENCE, and item 2 is the ED admission date (E10).
  - Fallbacks: the earliest visit of any type, then `observation_period_start_date`.
  - Rejected as primary: the observation period, because it can start at a dated history record (a previous infection, colonisation or antibiotic).
  - Risk: an ETL that stores no visits but sets the observation period from the earliest history date would move the index back. Confidence: high.
- **sepsis:** CONDITION_OCCURRENCE in desc(132797 Sepsis), or OBSERVATION with a concept in desc(132797) and a value that is not negative. Any date, no history branch: sepsis is a finding of the episode.
  - Septic shock 196236 is not a descendant of 132797 (its parents are Shock and Acute infectious disease), so item 47 cannot enter. This matches the brief.
  - Risk: desc(132797) contains site-specific sepsis concepts (36715430, 44805136, 4102318, 1076394). This matters only if the ETL used them for something other than item 46. Confidence: medium-high.
- **bc_positive:** the person has an isolate (the same CTE text as isolates.sql), or has a blood-culture result in the ED episode with a value in POSITIVE (9191, 45884084, 4126681, 4188539, 45877994, 4181412). A blood-culture result is either a blood-specific culture LOINC, or a generic culture LOINC linked to a Blood specimen.
  - The positive-result branch covers an ETL that stores item 95 as a qualitative result without organism rows.
  - Basis: brief section 3, E3, E8, E9.
  - Risk: an isolate whose blood context cannot be established (no blood LOINC, no link to a specimen) is lost. Confidence: medium.

## age.sql
- **Representation:** the item-4 record if one exists: `value_as_number` of 3022304 Age (LOINC 30525-0), 3007191 Age - Reported (21612-7) or 4314456 Current chronological age, in OBSERVATION or MEASUREMENT, earliest first.
  - Otherwise, completed years between PERSON `birth_datetime` (or year, month and day of birth) and index_date.
  - If only `year_of_birth` exists, year(index_date) - year_of_birth.
- **Alternatives:** the computed age covers ETLs that store item 3 (date of birth) in PERSON, which is the CDM rule, and do not store item 4.
- **Risk:** year-only birth data can add up to one year. Confidence: high.

## charlson.sql
- **Concepts:** 42538860 Charlson Comorbidity Index (SNOMED 762713009, Measurement) first, then 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension). These are the only standard Charlson concepts in the release; LOINC has none.
- **Representation:** `value_as_number` in MEASUREMENT or OBSERVATION. A numeric `value_source_value` or `value_as_string` is used when the number is empty (THEMIS: numeric results belong in `value_as_number`).
- **One per patient (G12):** preferred concept, then earliest date, then lowest id.
- **Risk:** the item stored under a non-standard concept (concept_id 0) is not found. Confidence: medium.

## sofa.sql
- **Concepts:** 1616852 SOFA Total Score (LOINC 96790-1), then 36684937 Sequential Organ Failure Assessment (SNOMED), then 1616328 Sequential Organ Failure Assessment SOFA (LOINC 96789-3, a panel term).
- **Representation:** numeric `value_as_number` (numeric source text accepted), one per patient (G12). Patients without a value are absent from the output, as rows.csv requires.
- **Rejected:** summing the component items 51-57. The row is item 48, and E6 says missing values stay unknown.
- **Risk:** the component scores stored under the panel concept 1616328 would be read as totals. Confidence: medium.

## isolates.sql
- **Candidate:** an organism result.
  - Either a MEASUREMENT whose `value_as_concept_id` is in desc(4259632 Organism), with the test as attribute and the organism as value (E3, THEMIS), or an OBSERVATION whose concept is in desc(4259632) (organisms are in the Observation domain) with a value that is not negative.
  - 37017134 Multidrug-resistant bacteria and 4249826 Resistant bacteria are excluded as organisms: they are MDRO flags, not item 97 answers.
- **Blood culture (items 95, 96):**
  - The test is a blood-specific culture LOINC: 3023368 (600-7), 3053320 (48727-2), 3049876 (48724-9), the aerobe series 3005745 (17928-3), 3027095, 3017348, 3017879, 3004730, 3007827, the anaerobe series 3006673 (17934-1), 3027759, 3024543, or the fungus series 3009171 (601-5), 1470017, 1469621.
  - Or a context neighbour is a SPECIMEN in desc(4001225 Blood specimen) (item 96 = SNOMED 119297000; E9), or a blood-culture measurement.
- **Links (G10, E8):** FACT_RELATIONSHIP in both directions, `measurement_event_id` / `observation_event_id` (target table taken from the field concept name), and EPISODE_EVENT.
  - Context passes through one hub, except through an episode shared by several isolates.
  - Attributes (MDRO, phenotypes) pass only through hubs that are linked to exactly one isolate. This protects polymicrobial cultures, which are recorded as one record per organism.
- **Excluded candidates:**
  - linked to a culture result with a NEG value (item 95 No);
  - linked to a condition dated before the index, a history observation or a carrier record (previous-infection or colonisation organisms, items 78 and 85);
  - outside the ED episode (G6), i.e. not linked to a visit starting on or after the index, and either dated before the index or not a blood-culture test.
  - Blood-culture tests linked to an ED visit are kept "whatever its date" (brief).
  - Same-organism duplicates linked to each other are collapsed to the lowest id.
- **aetiology:** exact matches 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae (rows.csv names the codes). Then desc(4166716 Enterobacterales; SNOMED 417937002) gives Other Enterobacterales. Anything else, of any kingdom, is Other bacteria.
- **mdro:** 1 when any of these holds:
  - an attribute neighbour is a positive MDRO flag: 37017134 Multidrug-resistant bacteria, 4249826 Resistant bacteria, 37016308 Infection caused by multi drug resistant bacteria, 4249827 Infection caused by antimicrobial resistant bacteria, or LOINC 1988251 (99780-9), 21491103 (78702-8), 3032808, 3034634, 3035240;
  - an attribute neighbour has a value in desc(37017134) or in 36307673 MDRO (LA27848-3) or 1621092 Multi-resistant;
  - the organism itself is in desc(37017134);
  - a resistance phenotype is linked (G11; item 99 is filled for MDRO isolates).
- **Risks:**
  - An ETL that links nothing and uses only the generic culture LOINC 6463-4 with no specimen gives no blood context, so the isolate is lost.
  - If *_event_id points to visit rows, the visit becomes a context hub.
  - FACT_RELATIONSHIP domains other than the seven mapped tables collapse into the node type 'other'.
- **Confidence:** medium (low for mdro).

## phenotypes.sql
- **Representation:** a LOINC "[Susceptibility]" MEASUREMENT (or OBSERVATION) that is an attribute neighbour of the isolate, with value Resistant or Non-susceptible (4148441, 45878594, 1472120), Positive/Yes/Present/Detected, or no value.
  - Rows with value Susceptible, Sensitive, Intermediate or Susceptible-dose dependent (4038110, 36210475, 4307105, 45884178, 4043352, 45881795, 1472220), or a NEG value, are rejected.
- **Map:**

| Phenotype | Concepts |
|---|---|
| 1 | Ampicillin 3009403 (18864-9), Penicillin 3025242 (18964-7), Penicillin G 3024831 (18965-4) |
| 2 | Methicillin 3009016, Oxacillin 3004705, cefOXitin 3023852 (the screening surrogate for methicillin resistance) |
| 3 | Vancomycin 3014271 |
| 4 | Amoxicillin+Clavulanate 3035366 |
| 5 | Piperacillin+Tazobactam 3022324 |
| 6 | cefTRIAXone 3025361, Cefotaxime 3027141 |
| 7 | Cefepime 3006072 |
| 8 | cefTAZidime 3024521 |
| 9 | Ciprofloxacin 3023143 |
| 10 | Meropenem 3009196 |
| 11 | Ceftolozane+Tazobactam 43533627 |
| 12 | cefTAZidime+Avibactam 43533628 |

- **Rejected:** the method-specific LOINC codes (MIC, disk diffusion, gradient strip). The checkbox item records an interpretation, not a method, and the method-less [Susceptibility] codes are the natural target (E7).
- **Not linked to the Gram stain:** the checkbox meaning already carries it (E11).
- **Risks:**
  - Phenotypes recorded as organism concepts (for example MRSA) or as observations with custom attributes are not found.
  - Method-specific codes are missed.
- **Confidence:** low.

## s3_06 Over 65 (item 8)
- **Representation:** OBSERVATION 4010349 Age more than 65 years (SNOMED 102528008). A positive value gives 1 and a NEG value gives 0. Otherwise the person counts when the age from age.sql is >= 66 completed years (the rows.csv definition).
- **Alternatives:** an ETL may not store item 8 at all, since it is derived from item 4, so the age fallback is needed.
- **Risk:** item 8 coded with another concept, for example a generic "Age" question. Confidence: high.

## s3_07 Men (item 5)
- **Representation:** PERSON.gender_concept_id = 8507 MALE (CDM PERSON). Confidence: high.

## s3_09 Fever (symptom)
- **Template S.** desc(437663 Fever) minus desc(4328373 Pyrexia of unknown origin). PUO is item 75 = 14 (previous infection) and site value 12, so it is not the symptom.
- **Risk:** the sign hyperthermia mapped to Fever (see Template S). Confidence: medium.

## s3_10 Shortness of breath
- **Template S.** desc(312437 Dyspnea; 60 concepts; does not contain Tachypnea or Hypoxemia). Confidence: high.

## s3_11 Cough
- **Template S.** desc(254761 Cough). Confidence: high.

## s3_12 Abdominal pain
- **Template S.** desc(200219 Abdominal pain) minus desc(4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness). Renal pain is a descendant of Abdominal pain and belongs to item 33 = 8.
- **Risk:** an ETL mapping renal-fossa pain to plain Abdominal pain. Confidence: medium-high.

## s3_13 Vomiting
- **Template S.** desc(441408 Vomiting). "Nausea and vomiting" counts for both s3_13 and s3_18, which is correct. Confidence: high.

## s3_14 Dysuria
- **Template S.** desc(197684 Dysuria). Confidence: high.

## s3_15 Diarrhoea
- **Template S.** desc(196523 Diarrhea). Confidence: high.

## s3_16 Pain in the renal fossa
- **Template S.** desc(4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain, 4010657 Renal angle tenderness).
- **Alternatives:** four equally natural translations of "dolor en fosa renal", and no other item maps there (E7).
- **Risk:** mapped to Abdominal pain or Back pain. Confidence: medium.

## s3_17 Joint pain
- **Template S.** desc(77074 Pain of joint; 113 concepts; does not contain Rib pain). Confidence: high.

## s3_18 Nausea
- **Template S.** desc(31967 Nausea). Confidence: high.

## s3_19 Skin lesions
- **Template S.** desc(4316083 Skin lesion; 7,086 concepts) minus infections: desc(432250 Infectious disease, 201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection, 435613 Cellulitis, 133566 Necrotizing fasciitis).
- The skin-lesion hierarchy contains abscesses and carbuncles, which are the skin and soft tissue site (item 45 = 6) and previous infection (item 75 = 7).
- **Rejected:** desc(Disorder of skin), which is too broad.
- **Risk:** the symptom coded as a specific rash concept outside 4316083. Confidence: medium.

## s3_20 Cephalalgia
- **Template S.** desc(378253 Headache). Confidence: high.

## s3_21 Rib pain
- **Template S.** desc(4182327 Rib pain). Rejected: Chest wall pain, too broad. Confidence: medium-high.

## s3_22 Pollakiuria
- **Template S.** desc(4012368 Increased frequency of urination; synonym "Pollakiuria"; Observation domain). Confidence: high.

## s3_23 Mucous membranes lesions
- **Template S.** desc(4318379 Disorder of mucous membrane, 4239322 Mucous membrane eruption, 442121 Mucosal ulcer, 37016130 Lesion of oral mucosa) minus desc(4316083 Skin lesion) and desc(432250 Infectious disease).
- None of the four roots is a descendant of Skin lesion (checked). Peptic ulcer, COPD, cystitis and ENT infections are not in the set (checked).
- **Risk:** the broad mucosal hierarchy contains conjunctival and gastrointestinal mucosal disorders, harmless here (G1). Confidence: medium.

## s3_24 Tenesmus
- **Template S.** desc(4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder).
- **E2:** the natural SNOMED concept 4149860 Tenesmus (267053000) is deprecated and has no valid 'Maps to'. CIEL 45908185 Tenesmus is also non-standard. Both are matched in `condition_source_concept_id` / `observation_source_concept_id`.
- **Risk:** concept_id 0 without a source concept. Confidence: medium.

## s3_26 Tachycardia (item 38)
- **Template V.** desc(444070 Tachycardia). Confidence: high.

## s3_27 Hypoxaemia (item 44)
- **Template V.** desc(437390 Hypoxemia, 4306572 Hypoxia, 40493512 Oxygen saturation below reference range) plus 4031959 Desaturation of blood.
- **Alternatives:** four natural targets for "hipoxemia"; no other item maps there (E7, G1). Confidence: medium-high.

## s3_28 Hypotension (item 42)
- **Template V.** desc(317002 Low blood pressure = SNOMED 45007003 Hypotension; 27 concepts, no shock concept). Septic shock (item 47) is outside the set. Confidence: high.

## s3_29 Sign Fever = hyperthermia (item 36 = 2)
- **Representation:** CONDITION, OBSERVATION (not negated) or MEASUREMENT in desc(37162916 Hyperthermia) plus exact 4178904 Body temperature above reference range. It is exact because its descendants include 437663 Fever, the symptom.
- **Fallback (G11):** only for persons with no record of any item-36 concept, positive or negated, the first ED-episode body temperature > 38 C. The temperature concepts are 3020891, 3006322, 3022060, 3025085, 3025163, 3025926, 4302666, 4143731, 4174894, 4188706 and 4218834. The fallback needs `measurement_date` >= index and a visit that is absent or starts on or after the index. Fahrenheit (unit 9289) is converted.
- The thresholds are those of item 36.
- **Risk:** item 36 mapped to 437663 Fever. Then the patient has no item-36 record of these concepts, and the fallback applies, which recovers the patients whose temperature is > 38. Confidence: medium.

## s3_30 Tachypnoea (item 40)
- **Template V.** desc(317376 Tachypnea). Confidence: high.

## s3_31 Altered mental status (item 59)
- **Template V.** desc(436222 Altered mental status, 381273 Confusional state, 4038794 Acute confusion, 40481424 Decreased level of consciousness, 4164633 Clouded consciousness, 4268911 Disorientated) minus desc(4182210 Dementia) (item 14) and desc(432250).
- **Alternatives:** the Spanish source term ("alteración del nivel de conciencia") maps naturally to Decreased level of consciousness or Confusion, and no other item maps there (E7).
- **Risk:** Glasgow score coded as a number only. Confidence: medium-high.

## s3_32 Hypothermia (item 36 = 1)
- **Representation:** as s3_29, with desc(435371 Hypothermia) plus 3661548 Body temperature below reference range (its only child is Hypothermia) and fallback temperature < 36 C. Confidence: medium-high.
