# RATIONALE_1.md: cohort, numeric files, microbiology, rows s3_06 to s3_24

RATIONALE_2.md covers s3_26 to s3_77. RATIONALE_3.md covers sites s3_79 to s3_90.
The G-numbers refer to ASSUMPTIONS.md. "desc" means the concept plus all its descendants from CONCEPT_ANCESTOR (E1). "exact" means the concept only, without descendants.

## Shared template T-SYM (symptoms, item 33)
- **P1.** A CONDITION_OCCURRENCE row whose concept is in CS.
- **P2.** An OBSERVATION row whose observation_concept_id is in CS and that is not negated (G4).
- **P3.** An OBSERVATION row whose value_as_concept_id is in CS, with a symptom-type attribute and no negating qualifier. The attributes are:
  - 3019237 Chief complaint - Reported, 37158808 Chief complaint
  - 37158809 and 46234707 Complaint, 46234710 Symptom
  - 4303401 Finding reported by subject or history provider, 3025141 Reason for visit
  - 4160001 Clinical finding present, 46234706 Clinical finding
- **Window:** none. Symptom onset dates (item 34) come before the ED date, so any date window would lose records.
- **Basis:** E1, E3, E5, E11. MEASUREMENT is not searched, because symptoms belong to the Condition and Observation domains.
- **Risk shared by all symptom rows:** the ETL may store item 33 under a custom or unmapped concept (concept_id 0). No standard representation would then exist to find.

## cohort.sql (s3_04)
- **Representation.** One row per PERSON. index_date follows G1: the earliest visit_start_date of 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit, then any visit, then the observation period. Sepsis is counted when it appears in one of three forms:
  - a condition row;
  - an OBSERVATION attribute that is not negated;
  - a value under 4160001 Clinical finding present, 46234706 Clinical finding or 3009860 Hospital admission diagnosis (LOINC 8646-2).
  bc_positive means at least one isolate under the same logic as isolates.sql.
- **Concept set.** desc(132797 Sepsis) EXCEPT desc(196236 Septic shock). Several septic-shock concepts are children of Sepsis, and 196236 itself is not under Sepsis.
- **Values and window.** G4 negations. There is no window for sepsis, because each patient has one episode. The blood-culture window follows G7.
- **Alternatives rejected.**
  - Septic shock defines no group (brief §3: item 47 is not used).
  - SIRS is a different construct.
  - Bacteremia alone is not sepsis.
  - Puerperal sepsis 4102318 is a descendant of Sepsis and is kept.
- **Basis:** brief §3; E1, E3, E5 and E10 (ED visit as the index event); CDM VISIT_OCCURRENCE.
- **Main risk.** The ED visit may be typed differently from 9203/262, in which case the fallback dates apply. An ETL that records patients with both items 46 and 47 Yes under a septic-shock concept only would lose those patients from the sepsis group.
- **Confidence:** medium-high.

## age.sql (s3_05)
- **Representation.**
  - First choice: the recorded age (item 4) in OBSERVATION or MEASUREMENT, from 3022304 Age (LOINC 30525-0), 3007191 Age - Reported or 4314456 Current chronological age. The value is value_as_number from the record closest to index_date.
  - Otherwise: completed years from birth_datetime, or from year/month/day of birth, to index_date.
  - Last resort: the year difference.
- **Alternatives.** Age is computed only when item 4 is not stored. This follows the CDM PERSON convention for birth fields.
- **Main risk.** A year-only birth date can add one year in the last fallback.
- **Confidence:** high.

## charlson.sql (s3_51)
- **Representation.** 42538860 Charlson Comorbidity Index (SNOMED 762713009, Measurement) is preferred. 715970 Age-adjusted Charlson comorbidity index (OMOP Extension) is the fallback. Either can come from MEASUREMENT or OBSERVATION. The value is value_as_number, or the numeric verbatim if that is empty. Each patient gets one value: 42538860 first, then the record closest to the index date.
- **Alternatives.** Rebuilding the score from the comorbidity rows was rejected, because item 28 is recorded and E7 asks for parsimony.
- **Main risk.** The ETL may store item 28 under an unmapped concept, or label it as age-adjusted while some patients also have 42538860 meaning something else.
- **Confidence:** medium-high.

## sofa.sql (s3_53)
- **Representation.** 36684937 Sequential Organ Failure Assessment (SNOMED), 1616852 SOFA Total Score (LOINC 96790-1) or 1616328 Sequential Organ Failure Assessment SOFA (LOINC 96789-3 panel). Values and the one-per-patient rule are as in charlson.sql. Patients without a value are absent from the output.
- **Rejected.** The component scores (items 49-56) and the Modified SOFA (1617469).
- **Main risk.** A component score stored under the panel concept, or a total stored unmapped.
- **Confidence:** medium-high.

## isolates.sql (S4, s5_16 to s5_18)
- **Blood culture record (G7).** A MEASUREMENT or OBSERVATION row with either:
  - a blood-specific culture test: desc(4107893 Blood culture), 3023368 Bacteria identified in Blood by Culture (600-7), 3005745 (17928-3) or 3006673 (17934-1); or
  - a generic culture test linked to a SPECIMEN of desc(4001225 Blood specimen). The link can be FACT_RELATIONSHIP in either direction or the measurement and observation event fields (E9). The generic tests are desc of 4189544 Microbial culture, 4016945 Bacterial culture, 3002619 (6463-4, the code given for items 77/84), 3024461 (11475-1), 3033740 (41852-5), 3013867 (634-6), 3042936 (43409-2) and 46235829 (76346-6).

  The record must be dated on or after index_date - 7.
- **Isolate.** A blood culture record whose value_as_concept_id is an organism, desc(4259632 Organism) (item 97). There are two person-level fallbacks:
  1. A blood culture record with a positive value (Positive, Detected, Present, Yes, Growth or True), or with an empty value and a linked organism. This applies only to patients with no organism-valued record, so a patient whose ETL wrote both a flag row and an organism row is not counted twice.
  2. Bacteremia or fungemia conditions, desc(132736 Bacteremia, 4202922 Fungemia), dated on or after index - 7. This applies only to patients with no culture isolate at all. The organism comes from a linked row, or else from the most specific 'Has causative agent' relationship.
- **isolate_id.** 'M', 'O' or 'C' followed by the source record id.
- **Aetiology.** Exact concept ids of the SNOMED codes in rows.csv (E11): 4011683 E. coli, 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa and 4321152 S. pneumoniae. "Other Enterobacterales" is desc(4166716 Enterobacterales) minus those species. Everything else is "Other bacteria", including organism 0 from the fallbacks.
- **MDRO flag.** Item 98 is read only through explicit links (E8): rows linked directly to the isolate, plus rows linked to a specimen that is linked to this isolate alone. The flag is set when a linked row:
  - has an MDR concept as its value; or
  - has an MDR concept as its attribute and is not negated; or
  - is an MDR condition.

  The MDR concepts are desc of 37017134 Multidrug-resistant bacteria, 37018321 Extensively drug resistant bacteria, 37018324 Pandrug-resistant bacteria, 37016308 Infection caused by multi drug resistant bacteria and 40761210 MDRO (MDSv3). The flag is also set when the organism itself is in that set.
- **Rejected.**
  - Linking rows by same date or same person (E8).
  - The organism hierarchy for the named species (the definitions give exact codes).
  - Non-blood cultures (items 100-106).
- **Main risk.**
  - Organism and test stored in separate unlinked rows with a generic test concept: those isolates would be missed.
  - An MDRO flag stored without any link: mdro would be 0.
- **Confidence:** medium.

## phenotypes.sql (S5)
- **Representation.** Rows linked to the isolate, as for the MDRO flag, of two kinds:
  - LOINC susceptibility tests whose value is Resistant (4148441, 45878594), a ticked checkbox (Positive, Yes, Present or True), or the verbatim R / Resistant / Resistente. Mapping of test to phenotype:

    | Phenotype | Tests (concept_id) |
    |---|---|
    | 1 | ampicillin 3009403, penicillin 3025242, penicillin G 3024831 |
    | 2 | methicillin 3009016, oxacillin 3004705, cefoxitin 3023852 |
    | 3 | vancomycin 3014271 |
    | 4 | amoxicillin/clavulanate 3035366 |
    | 5 | piperacillin/tazobactam 3022324 |
    | 6 | ceftriaxone 3025361, cefotaxime 3027141 |
    | 7 | cefepime 3006072 |
    | 8 | ceftazidime 3024521 |
    | 9 | ciprofloxacin 3023143 |
    | 10 | meropenem 3009196 |
    | 11 | ceftolozane/tazobactam 43533627 |
    | 12 | ceftazidime/avibactam 43533628 |

  - Organism-level phenotype concepts, used as a value or as an attribute that is not negated:

    | Phenotype | Concepts (all with descendants) |
    |---|---|
    | 1 | 37118023 Ampicillin resistant bacteria, 4253018 Penicillin resistant S. pneumoniae |
    | 2 | 4019195 MRSA, 36716392 Methicillin resistant coagulase negative staphylococcus |
    | 3 | 4034133 VRE, 4225532 VRSA, 4232582 GRSA |
- **Rejected.**
  - "Intermediate" results.
  - Interpreting numeric MICs, because no breakpoints are given (E7).
  - Linking by date (E8).
- **Main risk.** The phenotype checkbox (item 99) may be stored under a custom or unmapped concept, or without links.
- **Confidence:** medium-low.

## s3_06 Over 65
- **Representation.** The age logic of age.sql, with floor(age) >= 66. Item 8 is derived from item 4.
- **Alternatives.** No standard concept exists for an "over 65" flag, so none was searched.
- **Basis:** E11.
- **Risk.** A birth date stored as year only.
- **Confidence:** high.

## s3_07 Men
- **Representation.** PERSON.gender_concept_id = 8507 MALE, following the CDM convention (item 5 = 0).
- **Confidence:** high.

## s3_09 Fever (symptom), T-SYM
- **Concept set.** desc(437663 Fever) EXCEPT desc(4328373 Pyrexia of unknown origin) and desc(4141062 Fever greater than 100.4 Fahrenheit).
- **Why the exclusions.** Pyrexia of unknown origin is the unknown site and previous-infection value 14. 4141062 is a Measurement-domain sign that belongs to s3_29.
- **Basis:** G6.
- **Risk.** If the ETL maps both the symptom and the hyperthermia sign to 437663, this row overcounts and s3_29 undercounts.
- **Confidence:** medium.

## s3_10 Shortness of breath, T-SYM
- **Concept set.** desc(312437 Dyspnea). "Shortness of breath" synonyms map to it.
- **Confidence:** high.

## s3_11 Cough, T-SYM
- **Concept set.** desc(254761 Cough).
- **Confidence:** high.

## s3_12 Abdominal pain, T-SYM
- **Concept set.** desc(200219 Abdominal pain) EXCEPT desc(4167250 Renal pain, 4164371 Ureteric pain).
- **Why the exclusion.** Those two belong to the renal fossa item (G6).
- **Confidence:** medium-high.

## s3_13 Vomiting, T-SYM
- **Concept set.** desc(441408 Vomiting).
- **Confidence:** high.

## s3_14 Dysuria, T-SYM
- **Concept set.** desc(197684 Dysuria).
- **Confidence:** high.

## s3_15 Diarrhoea, T-SYM
- **Concept set.** desc(196523 Diarrhea).
- **Confidence:** high.

## s3_16 Pain in the renal fossa, T-SYM
- **Concept set.** desc of 4152353 Loin pain, 4090433 Flank pain, 4167250 Renal pain and 4010657 Renal angle tenderness.
- **Why these four.** SNOMED has no exact "renal fossa pain", so all four plausible targets are covered. Loin and flank pain are not under Abdominal pain.
- **Risk.** Flank pain from non-renal causes.
- **Confidence:** medium.

## s3_17 Joint pain, T-SYM
- **Concept set.** desc(77074 Pain of joint).
- **Confidence:** high.

## s3_18 Nausea, T-SYM
- **Concept set.** desc(31967 Nausea).
- **Confidence:** high.

## s3_19 Skin lesions, T-SYM
- **Concept set.** 4316083 Skin lesion, exact.
- **Why exact.** Its 216 descendants include cellulitis, carbuncle and skin neoplasms, which are other items or sites (G2).
- **Risk.** The ETL may choose rash or eruption concepts instead.
- **Confidence:** medium-low.

## s3_20 Cephalalgia, T-SYM
- **Concept set.** desc(378253 Headache).
- **Confidence:** high.

## s3_21 Rib pain, T-SYM
- **Concept set.** desc(4182327 Rib pain).
- **Rejected.** Chest wall pain and pleuritic pain, which are different findings.
- **Confidence:** medium-high.

## s3_22 Pollakiuria, T-SYM
- **Concept set.** desc(4012368 Increased frequency of urination). It is in the Observation domain, so P2 is the main branch.
- **Rejected.** Polyuria, which is a different finding.
- **Confidence:** medium-high.

## s3_23 Mucous membranes lesions, T-SYM
- **Concept set.**
  - 4077967 Lesion of mucosa, exact: its descendants include mucosal carcinomas.
  - 4318379 Disorder of mucous membrane, exact.
  - desc(37016130 Lesion of oral mucosa).
- **Risk.** The ETL may choose mucositis or stomatitis.
- **Confidence:** medium-low.

## s3_24 Tenesmus, T-SYM plus source concepts
- **Concept set.** desc of 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder. Item 7 does not say whether the tenesmus is rectal or vesical, so both are included.
- **Source concepts (E2).** condition_source_concept_id or observation_source_concept_id in the deprecated SNOMED concepts that have no valid 'Maps to': 4149860 Tenesmus, 4012228 and 40304491 Tenesmus present, and 4118585, 40319943 and 44813617 [D]Tenesmus.
- **Rejected.** 4012365 No tenesmus, which is a negation.
- **Confidence:** medium.
