# Rationale, part 1: main study files

Every entry gives the representation, the concept set (with descendants or exact), the value constraints, the time window, the alternatives covered or rejected, the basis, the main risk and the confidence. Global rules G1 to G15 are in ASSUMPTIONS.md. "desc" means the concept plus all its descendants through CONCEPT_ANCESTOR. Unless stated otherwise, every concept id was checked in concept.tsv of the instance vocabulary (v5.0 27-AUG-25).

## cohort.sql: person_id, index_date
- **Representation.** Every PERSON row is a study patient (G1). The index date is VISIT_OCCURRENCE.visit_start_date of the ED visit.
- **Concept set.** 9203 Emergency Room Visit and 262 Emergency Room and Inpatient Visit, exact. In this release neither has visit children relevant to the ED, and 8870 Emergency Room - Hospital and 581381 do not exist.
- **Value constraints.** If there are several ED visits, I take the earliest. Fallback 1 is the latest start of any visit. Fallback 2 is the earliest observation_period_start_date.
- **Alternatives.** I rejected the observation period start as the main source, because the period must cover history dated before the admission (previous infections, colonisation, antibiotics). I also rejected the earliest visit of any type, because earlier contacts are history (E10).
- **Basis.** CDM VISIT_OCCURRENCE conventions; E10.
- **Main risk.** If the ETL used a non-ED visit concept (for example only 9201 Inpatient Visit) together with history visits, fallback 1 takes the latest visit, which is still the presenting episode.
- **Confidence.** High.

## cohort.sql: sepsis
- **Representation.** CONDITION_OCCURRENCE.condition_concept_id; OBSERVATION.observation_concept_id with the negation guard (G6). No date filter, since item 46 exists only for the ED episode.
- **Concept set.** desc 132797 Sepsis, except desc 196236 Septic shock (item 47 is not used, as the brief says). In this release 196236 is not a descendant of 132797, but some "septic shock co-occurrent" concepts are, and the EXCEPT removes them.
- **Value constraints.** Observation rows must not carry No, Negative, Absent and the like, value 0, or a negative string.
- **Alternatives.** I rejected "Systemic inflammatory response syndrome" (it is not sepsis) and 2-billion local concepts (none exist).
- **Basis.** E1, E5, E11; CDM CONDITION_OCCURRENCE.
- **Main risk.** If "No" was stored as a condition row (impossible to negate in v5.4), patients would be counted wrongly. I judge this unlikely.
- **Confidence.** High.

## cohort.sql: bc_positive
- **Representation.** A blood culture in the ED episode (G3, G10) that has an organism as `value_as_concept_id`; or a non-negative culture linked (FACT_RELATIONSHIP or the event fields, one hop) to an organism row; or a culture whose value is Positive, Detected, Present, Yes or Known present (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994, 4253628).
- **Concept sets.**
  - Organisms: desc 4259632 Organism (410607006, the ECL of items 97 and 104).
  - Blood tests, desc of each:
    - Bacteria identified in Blood by Culture: 3023368 (600-7), with #2 3053320 (48727-2) and #3 3049876 (48724-9);
    - Bacteria identified in Blood by Aerobe culture: 3005745 (17928-3), with #2-#6 3027095, 3017348, 3017879, 3004730, 3007827;
    - Bacteria identified in Blood by Anaerobe culture: 3006673 (17934-1), with #2 3027759 and #3 3024543;
    - Fungus identified in Blood by Culture: 3009171 (601-5), with #2 1470017 and #3 1469621;
    - 4107893 Blood culture (SNOMED 30088009);
    - 1176227 Microorganism preliminary growth detection panel - Blood by Culture (90423-5).
  - Generic culture tests, desc of each; these count only when linked to a blood specimen:
    - Bacteria identified in Specimen by Culture: 3002619 (6463-4, the coding of items 77 and 84), with #2-#5 3045560, 3045058, 3046647, 3043578;
    - 3024461 Microorganism identified in Specimen by Culture (11475-1);
    - 3033740 Microorganism or agent identified in Specimen (41852-5);
    - 3000494 Fungus identified in Specimen by Culture (580-1);
    - 3042936 Bacteria identified in Isolate by Culture (43409-2);
    - 3036944 Bacteria identified in Isolate by Aerobe culture (32367-5);
    - 3013867 Bacteria identified in Specimen by Aerobe culture (634-6);
    - 3011298 Bacteria identified in Specimen by Anaerobe culture (635-3);
    - 4189544 Microbial culture.
  - Blood specimen: desc 4001225 Blood specimen (119297000, the coding of item 96).
- **Value constraints.** Results No growth, Negative, Not detected or value 0 are excluded.
- **Time window.** ED episode: measurement date on or after the index date, and no visit or a visit that started on or after the index date. The brief's "whatever its date" is honoured within the episode, with no upper limit.
- **Alternatives.**
  - Organism given only as a measurement value: covered.
  - Organism in a separate observation or measurement linked to the culture: covered.
  - Culture coded only by SNOMED 10828004 "Positive": it is a value, covered by the pos set.
  - A generic culture with an unknown specimen counts as blood only if linked to a blood SPECIMEN (E9); otherwise the specimen stays unknown (E6).
- **Basis.** E1, E5, E6, E8, E9, E10; CDM MEASUREMENT, SPECIMEN and FACT_RELATIONSHIP; v5.4 event fields.
- **Main risks.**
  - Missed: a generic 6463-4 culture with a blood specimen but no link at all.
  - Wrongly counted: a previous-infection blood culture dated on the admission day.
- **Confidence.** Medium.

## age.sql
- **Representation.** A recorded age-on-admission (item 4) in OBSERVATION or MEASUREMENT `value_as_number`; otherwise computed from PERSON.
- **Concept set.** 3022304 Age (30525-0), 3007191 Age - Reported (21612-7), 3023631 Age calculated (29553-5), 4314456 Current chronological age (424144002); exact.
- **Value constraints.** 0 to 120. I take the record closest to the index date, then the lowest id.
- **Calculation.** Completed years between birth_datetime, or make_date(year, month, day), and the index date. If only the year of birth exists, I use the year difference.
- **Alternatives.** I rejected the year difference whenever a full birth date exists, since it overestimates.
- **Basis.** CDM PERSON conventions; E6 (no imputation of day or month); E11 for s3_06 (completed age 66 or more).
- **Main risk.** A recorded age that is the age at another date (closest-to-index ordering limits this).
- **Confidence.** High.

## charlson.sql
- **Representation.** `value_as_number` in MEASUREMENT or OBSERVATION; one value per patient.
- **Concept set, in priority order.** 42538860 Charlson Comorbidity Index (SNOMED 762713009), then 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension), then 1616381 Comorbidity score (LOINC 96750-5); exact.
- **Value constraints.** 0 to 40. Then the record closest to the index date, then the lowest id. No imputation (G12). Item 28 is filled for every patient, so the mean is over the patients returned.
- **Alternatives.** I rejected recomputing the index from the comorbidity rows, because the item is a recorded number (E11).
- **Basis.** E1, E6, E11.
- **Main risk.** A Charlson value stored with a local or zero concept and only a source value.
- **Confidence.** Medium-high.

## sofa.sql
- **Representation.** As for Charlson.
- **Concept set, in priority order.** 1616852 SOFA Total Score (LOINC 96790-1), then 36684937 Sequential Organ Failure Assessment (SNOMED 459231000124102), then 1616328 Sequential Organ Failure Assessment SOFA (LOINC 96789-3); exact.
- **Exclusions.** Component scores (items 49-54, for example the respiration, cardiovascular, liver, coagulation, renal and CNS SOFA components) and Modified SOFA 1617469 are not used.
- **Value constraints.** 0 to 24. Closest to the index date; patients without a value are excluded (E6, row definition s3_53).
- **Basis.** E1, E6, E11.
- **Main risk.** The ETL stored only the components, which would leave this empty; summing components was rejected (E11).
- **Confidence.** Medium-high.

## isolates.sql
- **Representation.** One row per ED blood-culture record and organism (the brief: a polymicrobial culture has one record per organism).
  - The anchor is the blood-culture measurement (G10, G3).
  - The organism is its `value_as_concept_id`, or it comes from a linked organism row (observation concept or value, or measurement value).
  - `isolate_id = 'bc' || measurement_id || '-' || organism_concept_id`, so each culture and organism pair is unique and stable.
- **Organism set.** desc 4259632 Organism, kingdom not restricted (E11: Other bacteria is "the rest, whatever the kingdom").
- **Aetiology.**
  - Exact concepts: 4011683 Escherichia coli, 4209452 Klebsiella pneumoniae, 4149419 Staphylococcus aureus, 4198675 Pseudomonas aeruginosa, 4321152 Streptococcus pneumoniae. The row definitions give exact SNOMED codes, so subspecies and serotypes go to the other categories.
  - Other Enterobacterales: desc 4166716 Enterobacterales (417937002), minus the two exact species.
  - Other bacteria: everything else.
  - The CASE order gives a partition.
- **MDRO (item 98).** The isolate is MDRO if a non-negated row is linked (one hop) to the culture or the organism row, or is one of them:
  - its concept is in the MDRO set and it carries no negative value: desc 45770553 Multidrug resistant organism, 37017134 Multidrug-resistant bacteria, 37018321 Extensively drug resistant bacteria, 37018324 Pandrug-resistant bacteria, 37016308 Infection caused by multi drug resistant bacteria, 44806682 Infection resistant to multiple antibiotics, 37394537 Infection resistant to multiple antimicrobial drugs; plus 36307673 MDRO (LA27848-3), 1621092 Multi-resistant (LA31908-9), 1988251 MDR gram-negative classification (99780-9), 21491103 MDR gram-negative organism identifier (78702-8); or
  - its value is in that set.

  The isolate is also MDRO if the organism concept itself is in the set. As a last resort (E1), a linked row with concept 0 counts if its source text names MDRO or multiresistance and its value is not negative.
- **Alternatives.** I rejected 4249827 Infection caused by antimicrobial resistant bacteria, since one resistance is not MDRO. I rejected episode co-membership at isolate level (G9).
- **Basis.** E1, E3, E5, E8, E9, E10, E11.
- **Main risk.** An MDRO flag (item 98) linked to nothing (only same person and date) stays unlinked, so mdro = 0 (E8 forbids date matching).
- **Confidence.** Medium for isolates and aetiology; low-medium for mdro.

## phenotypes.sql
- **Representation.** Item 99 is a set of checkboxes with no standard concept. A phenotype comes from:
  - a susceptibility result linked (one hop) to the isolate's culture or organism row, or linked through its MDRO flag row (two hops), whose test descends from the LOINC Hierarchy "<antibiotic> | Isolate | Antibiotic susceptibilities" and whose value is Resistant: 4148441 (SNOMED 30714006), 45878594 (LOINC LA6676-6) or 1075633 R EUCAST 2019;
  - or, as a last resort, a linked row with concept 0 whose source text names the antibiotic, or the phenotype checkbox with its number (for example `___6`), with a non-negative, non-unchecked value.
- **Mapping** (LOINC Hierarchy parents, desc):

  | Phenotype | LOINC Hierarchy parent(s) |
  |---|---|
  | 1 | 37042456 Ampicillin, 37074113 Penicillin, 37052798 Penicillin G |
  | 2 | 37025855 Oxacillin, 37060998 Methicillin, 37037161 Cefoxitin |
  | 3 | 37042923 Vancomycin |
  | 4 | 37038447 Amoxicillin+Clavulanate |
  | 5 | 37055082 Piperacillin+Tazobactam |
  | 6 | 37050543 Ceftriaxone, 37030670 Cefotaxime |
  | 7 | 37022081 Cefepime |
  | 8 | 37061061 Ceftazidime |
  | 9 | 37048138 Ciprofloxacin |
  | 10 | 37070099 Meropenem |
  | 11 | 37071989 Ceftolozane+Tazobactam |
  | 12 | 37075895 Ceftazidime+Avibactam |

  I checked the children; for example 37042456 covers Ampicillin [Susceptibility] 3009403 and its MIC, disk and gradient variants.
- **Value constraints.** Resistant only. Intermediate and Susceptible are not counted.
- **Alternatives.**
  - I did not restrict by Gram group (the phenotype labels say Gram-positive coccus or Gram-negative bacillus), because the eCRF value is a checkbox the evaluator reads as recorded.
  - I rejected text matching on rows that are not linked.
- **Basis.** E1, E3, E8, E11.
- **Main risks.** If the ETL stored the checkboxes as unlinked observations, or with local concepts that have no source text, S5 comes back empty. If ampicillin resistance exists only through the penicillin text match for a Gram-negative isolate, phenotype 1 is over-assigned.
- **Confidence.** Low-medium.
