# Global assumptions and decisions (analyst 3)

## 0. Material and stance
- What I had: the OMOP CDM v5.4 specification, the OHDSI conventions (Themis, Book of OHDSI), the expert practices E1-E11, the vocabulary of the instance (v5.0 27-AUG-25), the S1 data dictionary, rows.csv and table_shells.md. I had no ETL rules, no instance profile and no item-to-concept mapping. Every representation below is inferred from the CDM, the conventions and the vocabulary.
- How I handled more than one possible representation. Where the CDM allows several representations of an item, I cover the conventional ones, but only through the item's own concept set, and I exclude negations (E5). I add no free-text, source-value or date-rebuilt branches (E7, E8).
- Concepts. I select standard concepts and their descendants through `@cdm.concept_ancestor` (E1). Source-concept fields are used only where the natural concept is non-standard and has no valid 'Maps to' (E2): tenesmus (4149860 and related) and the non-standard SOFA/qSOFA codes.
- Local vocabulary. The vocabulary list contains IMPACT-COHORTE (ids 8,000,000+). It belongs to another cohort (it has no sepsis, culture, MDRO or score content), so I do not use it.

## 1. Index date and index visit (all files)
- Index date. The index date is item 2 (ED admission). In the CDM, an ED episode is a VISIT_OCCURRENCE with `visit_concept_id` 9203 (Emergency Room Visit) or 262 (Emergency Room and Inpatient Visit). In this vocabulary, 262 is not a descendant of 9203, so both are listed, each with its descendants.
- `index_date` is the earliest start date of the person's ED visit, and `index_visit_id` is that visit. If the person has no ED visit, I fall back to the earliest visit of any type, then to the earliest observation_period_start_date. Every person in `@cdm.person` is a study patient (brief §3), so `cohort.sql` returns one row per person.
- E10: `visit_occurrence_id` is used only to tell ED-episode records from earlier ones. A missing visit is never filled from neighbouring rows (E6).

## 2. Where I look for an item (CDM domain rule plus the question/answer and history conventions)
Records of a concept go to the table of the concept's domain (CDM ETL conventions). An eCRF Yes/No item can also be stored in OBSERVATION as attribute plus answer. A past condition is stored in OBSERVATION as "History of" plus value (E4). So, for an item with concept set CS:
1. The domain table of CS: CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE or MEASUREMENT, as the item requires.
2. OBSERVATION with `observation_concept_id` in CS and a non-negative answer (§3). This covers question/answer storage and concepts of the Observation domain.
3. Comorbidities and past risk factors only: OBSERVATION with `observation_concept_id` in the history attributes HIST and `value_as_concept_id` in CS (E3, E4). HIST is 1340204 "History of event" with all its descendants (the OMOP Extension "within/longer than" family), plus 4214956 "History of clinical finding in subject" (non-standard, which maps to 1340204). Family-history and "No history of" attributes (for example 40481925, 4032324) are not in HIST, so they are never counted (E3, E5).
- Windowed history attributes:
  - W12, used for "< last 12 months": 1340204, 4214956, and "within" 1 week, 2 weeks, 3 weeks, 1 month, 2 months, 3 months, 6 months and 1 year (1340217, 1340221, 1340223, 1340216, 1340220, 1340222, 1340226, 1340218).
  - W1, used for "< last month": 1340216, 1340217, 1340221, 1340223.
- A concept found only as the value of a row whose attribute does not assert it (another question, a family history, a negation) is not counted (E3).

## 3. Negations (E5)
- NEG is the set of answers meaning no, absent or unknown. Explicit ids: 4188540 and 45878245 (No), 4132135 and 45884086 (Absent), 9189 and 45878583 (Negative), 9190 and 45880296 (Not detected), 4124462 and 45878582 (None), 4272339 and 45880729 (False), 45878588 (Not present), 4253629 (Known absent), 4032324 (No history of), 4139623 and 42530718 (No growth), 4142856 (Not isolated), 36307742 (No organisms seen), 763692 (Never), 4129922 (Unknown). NEG also includes any Answer or Qualifier Value concept named no, negative, absent, not detected, none, false, not present, no growth, not isolated, unknown, never or known absent. "Unknown" is excluded because it is not a Yes.
- An OBSERVATION or MEASUREMENT row asserts its attribute only if none of these hold: `value_as_concept_id` in NEG, `qualifier_concept_id` in NEG, `value_as_number` = 0 (a 0/1 coding), or `value_as_string` equal to 0/no/n/false/negative/absent/none.
- Negated pre-coordinated concepts (for example 4012365 "No tenesmus" and 40481925 "No history of clinical finding") are not descendants of any set I use. CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE have no negation field; the CDM says ruled-out diagnoses do not belong there, so their rows count as present.

## 4. Time anchors
- Symptoms, signs, comorbidities, device and dialysis items, sepsis, scores. No date restriction: no other eCRF item produces these concepts.
- Site of infection (item 45, ED episode). Records dated on or after the index date. This separates them from the same concepts used for previous infections, which are dated at item 74 before the ED admission.
- Previous-form records (previous infections, item 74; previous antibiotics, item 88). A record counts as "previous" if it is dated before the index date, or dated after it and not linked to the index visit. Records dated on the index date are ambiguous with the ED episode and are not counted.
- The row definitions decide borderline cases (E11): s3_60 has an upper limit of index+365 days; s3_66 requires strictly before; s3_72 requires 0-365 days before; s3_61 and s3_69 have no restriction.

## 5. Microbiology model (cohort BC+, isolates, phenotypes, s3_66, s3_69, s3_72)
- Links (E8). LNK is the symmetric union of three sources:
  - FACT_RELATIONSHIP, any relationship concept. Domains 21 Measurement, 27 Observation, 36 Specimen, 19 Condition and 10 Procedure.
  - `measurement_event_id` with `meas_event_field_concept_id`.
  - `observation_event_id` with `obs_event_field_concept_id`.
  - Field concepts are taken from both CDM field sets: measurement_id 1147138/1147729, observation_id 1147165/1147762, specimen_id 1147049/1147822, condition_occurrence_id 1147127/1147663, procedure_occurrence_id 1147082/1147810.
  - No link is ever rebuilt from dates or from shared person and day.
- ORG = Organism 4259632 and its descendants (item 97 has ECL << 410607006).
- Blood-culture tests (BCTEST): 3023368 (600-7), 3005745, 3006673, 3045060 and 3045264 (blood aerobic/anaerobic cultures), and 4107893 SNOMED Blood culture, each with descendants.
- Generic culture tests (CULT): BCTEST plus 3002619 (6463-4), 3024461, 3013867, 3011298, 3042936, 3000494, 4189544 Microbial culture and 4016945 Bacterial culture, with descendants.
- Blood specimen: 4001225 (119297000, item 96) and its descendants.
- Blood-culture-form record (BCR). A MEASUREMENT row is a BCR if either:
  - its concept is in BCTEST; or
  - it is linked to a blood SPECIMEN (E9: a generic test does not tell the specimen) and its concept is in CULT, or its value is an organism and its concept is not an MDRO concept.
  - In both cases the row is excluded if it is dated before the index date and not linked to the index visit. This removes previous-infection cultures taken from blood. There is no other date restriction, because BC+ is "whatever its date".
- Isolates (one per source record with item 95 = Yes):
  - I1: a BCR whose `value_as_concept_id` is an organism.
  - I2: an organism-carrying row linked to a BCR that carries no organism itself. Such a row is a MEASUREMENT with an organism value, or an OBSERVATION with an organism as value or as attribute, not negated.
  - I2b: an organism OBSERVATION linked directly to a blood specimen in the ED episode, not already counted.
  - I3: a BCR with a positive value (POS: 9191, 45884084, 4126681, 45877985, 36032835, 4188539, 45877994, 4181412, 45879438, or value_as_number 1). It counts only for persons with no I1, I2 or I2b isolate, and its organism is unknown, so its aetiology is "Other bacteria".
  - `isolate_id` = table letter + row id.
- BC+ (`cohort.bc_positive`) = the person has an isolate as defined above. Consistency: only BC+ persons have isolates.
- Aetiology follows the reference definition, by exact concept: 4011683 E. coli (112283007), 4209452 K. pneumoniae, 4149419 S. aureus, 4198675 P. aeruginosa, 4321152 S. pneumoniae. Next, descendants of 4166716 Enterobacterales (417937002) other than those two. Everything else, including a null organism, is "Other bacteria". Descendant codes such as 4019195 MRSA are therefore not merged into their species (E11).
- Context of an isolate: its own row, its parent BCR, the specimens linked to either, and every MEASUREMENT, OBSERVATION or CONDITION row linked to any of these.
- MDRO (item 98) = a context row that asserts multidrug resistance. Either its value is in MDROC, or its attribute is in MDROC and it is not negated. MDROC is:
  - 37017134 Multidrug-resistant bacteria, 37018321 Extensively drug resistant bacteria and 37016308 Infection caused by multi drug resistant bacteria, each with descendants;
  - 36307673, 1621092, 1988251, 21491103, 3032808, 3034634, 3035240, 36311052 and 4201099.
  - An isolate whose own organism descends from 37017134 is also MDRO.
- Phenotypes (item 99) = a context MEASUREMENT or OBSERVATION whose concept is a LOINC "<antibiotic> [Susceptibility]" test of the phenotype's antibiotic(s) and whose value is Resistant (4148441 or 45878594). The antibiotics per phenotype:
  - 1: ampicillin, penicillin or penicillin G
  - 2: methicillin or oxacillin
  - 3: vancomycin
  - 4: amoxicillin+clavulanate
  - 5: piperacillin+tazobactam
  - 6: ceftriaxone or cefotaxime
  - 7: cefepime
  - 8: ceftazidime
  - 9: ciprofloxacin
  - 10: meropenem
  - 11: ceftolozane+tazobactam
  - 12: ceftazidime+avibactam
  - These LOINC tests are matched by case-insensitive name prefix, restricted to LOINC. This is a text match (E1, last resort): LOINC uses tall-man case (cefTAZidime) and has many method variants per drug, and there is no per-drug hierarchy. The prefix stops at "[susceptibility]", so "ceftazidime [..." cannot match "ceftazidime+avibactam [...".

## 6. Previous infections, colonisations, antibiotics
- INF (syndromes of item 75) = descendants of these concepts:
  - 432250 Infectious disease;
  - 4328373 Pyrexia of unknown origin;
  - the site-of-infection ancestors of §7;
  - 4181583 Upper respiratory infection.
  - Minus the descendants of 439727 HIV and 4291005 viral hepatitis (comorbidities), 132797 Sepsis and 196236 Septic shock (item 46/47), 132736 Bacteremia, and 4280828 Carrier of infectious organism (colonisation).
- CARRIER (colonisation records) = 4280828 Carrier of infectious organism and its descendants, for example 1243997 asymptomatic carrier, 4160859 MRSA carrier and 4160574 VRE carrier.
- Previous antibiotics: DRUG_EXPOSURE whose drug or drug_source concept descends from ATC J 21602795 (item 89, ATC J; the ATC classes are in concept_ancestor). It uses the §4 "previous" rule, which separates it from the ED empirical antibiotics of item 92, dated at the index date and linked to the ED visit.

## 7. Site-of-infection concept sets (item 45, one concept per value; ancestors with descendants)
- Pulmonary: 4028389, 4175297, 255848, 4173813.
- Intra-abdominal: 4028062, 196152, minus the biliary, urinary and gynaecological sets and minus 194984 liver disease.
- Biliary: 3655135, 195856, 192956.
- Urinary: 81902, 192964, 198199, 195588, 4311853.
- Cardiovascular: 4028265, 4134889, 4119460, minus the catheter set.
- Skin and soft tissue: 201093, 4320030, 435613, 4029043, 4028864, minus the catheter set.
- CNS: 4028070, 4029499, 435785.
- Venous catheter: 4181811, 4149606, 4326841, plus 4258835 exactly.
- ENT: 4181583, 4044878, 4283893, 372328, 4226263, 4234533.
- Osteoarticular: 72410, 4180167, 4262590, 141663.
- Obstetric-gynaecological: 4193988, 4129391, 199067, 4200518.
- Every set excludes the descendants of 439727, 4291005, 132797, 196236, 132736, 4280828 and 4328373.
- "Unknown" (value 12) has no standard concept. It is taken as the complement: a cohort person with no ED-episode record in any of the 11 site sets.

## 8. Single values (scores, age)
- One value per person. I take the record closest to the index date; ties are broken by concept priority, then by row id.
  - Charlson: 42538860 first, then 715970 (age-adjusted).
  - SOFA: total score 36684937, 1616852 and the non-standard 37156961, 37394662, 37394663, then 1616328. Component scores are never used.
  - qSOFA: 506600, 1616732, and 506601 (non-standard).
  - Values come from MEASUREMENT, or else OBSERVATION, `value_as_number`.
- Age (item 4) = a recorded age value (3022304, 4314456, 3007191, 3023631, 4265453) if one exists. Otherwise it is computed in completed years from the birth date (or year of birth) at the index date. "Over 65" = age >= 66, per its definition (E11).

## 9. Concept overlaps resolved between rows
- Abdominal pain excludes 4167250 Renal pain and its descendants, which belong to pain in the renal fossa.
- Symptom fever excludes 4328373 PUO (previous-infection value 14) and 4141062 "Fever > 100.4 F", which belongs to the sign.
- The hyperthermia sign uses 4178904 (exact), 4141062 (exact) and 37162916 with descendants. It does not use 437663 Fever, which belongs to the symptom.
- Solid neoplasia excludes 432571 lymphoma and 317510 leukaemia.
- Immunosuppression excludes HIV (AIDS descends from 433740).
- Chronic lung disease excludes infections.
- Liver disease excludes neoplasms.
- Non-prosthetic surgery uses 4301351 exactly, because ambulatory surgery, VP shunt and heart valve replacement descend from it.
- Hospital admission uses 8715 exactly, so the current emergency admission concepts (its descendants) are not counted.
- Sepsis excludes 196236 Septic shock (item 47 is not used, brief §3).

## 10. Known limits
- No mapping table. Items with no natural standard concept are guessed from the vocabulary and have low confidence: other indwelling devices, ambulatory invasive procedures, prosthetic and non-prosthetic surgery, mucous membrane lesions, and the "last month" variant of hospital admission.
- If the ETL did not link MDRO, phenotype or specimen rows to isolates, those attributes cannot be attributed (E8), and the corresponding cells will be under-counted.
