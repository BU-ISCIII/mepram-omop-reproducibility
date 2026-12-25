# Global assumptions (analyst without ETL rules, profile or earlier specification)

Revised in batch 5; this version replaces the one delivered in batch 1.

Sources cited:
- E1-E11 = `expert_practice.md`;
- CDM = the OMOP CDM v5.4 table pages;
- CONV = the data model conventions page;
- DD = S1 Table data dictionary;
- ROWS = `rows.csv`;
- VOC = vocabulary search (see `VOCABULARY_LOG.md`).

No ETL documentation or profile is available. Each representation below is an assumption taken from the CDM, the OHDSI conventions, the vocabulary and the data dictionary. Where several representations are plausible, a query covers each one that has a justification (BRIEF rule 4, E7).

## G1. Population and index date
- Cohort = every PERSON row (BRIEF §3: the instance holds only study patients).
- Index date = start date of the ED visit: the earliest VISIT_OCCURRENCE with `visit_concept_id` 9203 (Emergency Room Visit) or 262 (Emergency Room and Inpatient Visit). Fallback 1 is the earliest visit of any type; fallback 2 is the earliest `observation_period_start_date` (DD item 2; CDM VISIT_OCCURRENCE).
- Every file that needs the index date recomputes it with the same `idx` CTE.
- Risk: if the episode has no visit, fallback 2 may come before the ED date.

## G2. Where each kind of item is searched
| Item kind | Tables and fields |
|---|---|
| Yes/No clinical findings (symptoms, comorbidities, sepsis, site of infection) | CONDITION_OCCURRENCE.condition_concept_id; OBSERVATION with the finding as `observation_concept_id` and a non-negative answer; OBSERVATION with the finding as `value_as_concept_id` under an asserting attribute (G4) |
| Categorical signs (DD items 36, 38, 40, 42, 44) | As for findings, plus a MEASUREMENT of the matching vital sign whose `value_as_concept_id` is High (4328749, 45876384) or Low (4267416, 45881666), or is the finding concept itself. The vital signs are body temperature, heart/pulse rate, respiratory rate, systolic or generic blood pressure, and O2 saturation. Numeric values are never thresholded: the numbers are separate items (35, 37, 39, 41, 43). Mean arterial pressure is left out because DD item 51 (SOFA cardiovascular) is "MAP < 70 mmHg". |
| Past events with a time window (items 60-65) | OBSERVATION with OMOP Extension "History of event [within …]" attributes (1340204-1340226) and the event as value (the OHDSI target of "History of …" concepts, VOC); the event as `observation_concept_id`; PROCEDURE_OCCURRENCE inside the window |
| Devices and dialysis (items 66-73) | DEVICE_EXPOSURE; PROCEDURE_OCCURRENCE (insertion or dialysis procedure); OBSERVATION (the finding, or "History of event" + the insertion procedure, which is the standard target of the SNOMED "… in situ" findings); the "in situ" concepts as source concepts in any table |
| Scores (Charlson, SOFA, qSOFA) and recorded age | `value_as_number` in MEASUREMENT or OBSERVATION |
| Sex | PERSON.gender_concept_id |
| Blood cultures, organisms, MDRO flag, phenotypes | MEASUREMENT + SPECIMEN (+ OBSERVATION for organisms and flags), linked (G7-G9) |
| Previous infections and colonisations | CONDITION_OCCURRENCE/OBSERVATION dated with item 74/81, or OBSERVATION history attribute + value. The MDRO flag (item 79) is reached through links (G7) |
| Previous antibiotics | DRUG_EXPOSURE (`drug_concept_id` or `drug_source_concept_id` under ATC J 21602795), or OBSERVATION history attribute + drug |

## G3. Concepts (E1, E2, E11)
- Standard concepts plus descendants through `@cdm.concept_ancestor`, which includes the ancestor itself.
- **Breadth rule.** The eCRF is the only source of facts in this instance, and every categorical answer is mapped by the ETL to one fixed concept. An ancestor may therefore be wider than the item's literal concept, provided no plausible target concept of another eCRF item falls under it. Where one does, that subtree is subtracted. Every overlap was computed from `concept_ancestor_direct` (VOC). Subtractions applied:
  - Abdominal pain minus renal/loin/flank pain and renal colic.
  - Solid neoplasia minus haematological malignancy, lymphoma and leukaemia.
  - Hyperthermia (sign) minus Fever (symptom).
  - Fever (symptom) minus Pyrexia of unknown origin (item 75 = 14).
  - Immunosuppression minus HIV.
  - Cerebrovascular disease and collagenopathy minus infectious disease.
  - Liver disease minus neoplasms and abscess of liver.
  - Collagenopathy minus neoplasms.
  - Hypotension measurement branch minus mean arterial pressure.
  - Non-prosthetic surgery minus implantation, arthroplasty and ambulatory or outpatient procedures.
  - Both surgery rows minus the procedures that encode the device and dialysis items (DEVP: 4145884, 4003037, 40492327, 4214115, 40482732, 42709988, 36715149, 4250000, 4227418, 4120120, 4324124).
  - Previous infection (INF) minus sepsis, septic shock, bacteraemia, HIV, liver disease, viral hepatitis and carrier states, then plus abscess of liver.
  - Site sets: intra-abdominal minus every other site and viral hepatitis; venous catheter minus urinary, CNS and abdominal/peritoneal; cardiovascular minus venous catheter.
- **Exact codes for the five named species** (E11): rows s4_02-s4_06 name a code, while s4_07 says "descendant".
- **Source concepts (E2)** are queried only where the natural concept is non-standard and has no valid 'Maps to':
  - Tenesmus 4149860 (SNOMED 267053000, deprecated, only 'poss_eq' links);
  - the attribute "Source of infection" 4084383.
- **Non-standard concepts with a 'Maps to'** are queried through their standard targets, for example "History of hemodialysis" 761997 → 1340204 + 4120120, and "Hospital inpatient stay within past 30 days" 765465 → 1340216 + 4205408. Their source concept is also accepted when it is explicit, because that adds no risk.
- **Organisms.** The organism set is the descendants of 4259632 Organism. "Flag organisms" are the descendants of 4249826 Resistant bacteria, which include Multidrug-resistant bacteria 37017134, MRSA and VRE. A flag organism is never accepted as the organism of an isolate's organism record, because it encodes a resistance flag or phenotype.

## G4. Reading OBSERVATION rows (E3, E4)
- **HIST attributes:**
  - 1340204-1340226 (OMOP Extension "History of event", without or with time windows);
  - 4214956 History of clinical finding in subject;
  - 4215685 History of procedure;
  - 3001062 History of Past illness;
  - 40770405 History of Procedure.
- **PRESENT attributes:**
  - 4160001 Clinical finding present;
  - 4160039 Co-morbid conditions;
  - 46234706 Clinical finding;
  - 46234708 Condition;
  - 46234710 Symptom;
  - 46234711 Problem;
  - 37158808 Chief complaint;
  - 3027027 and 4234469 Diagnosis;
  - 3025141 Reason for visit.
- A concept in `value_as_concept_id` counts only under one of these attributes (E3). "No history of …" (40481925) and family-history attributes are never accepted.
- Which attributes each kind of row accepts:
  - **Symptoms, signs, comorbidities, devices and dialysis:** HIST ∪ PRESENT. The device rows use the clinical subset of PRESENT, without Symptom, Chief complaint, Diagnosis or Reason for visit.
  - **Sepsis and site of infection:** PRESENT only, without Co-morbid conditions and Symptom, plus "Source of infection" 4084383 for sites. Under a history attribute the same concepts mean a previous infection.
  - **Windowed risk factors:** HIST subsets chosen by window (G6).

## G5. Negations (E5)
- CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and DRUG_EXPOSURE have no negation field (CDM). A row there is read as an assertion; "No" answers are assumed absent from those tables.
- An OBSERVATION or MEASUREMENT row is excluded when any of these holds:
  - `value_as_concept_id` or `qualifier_concept_id` is in NEG;
  - `value_as_number` = 0 (0/1 coding);
  - `value_as_string` is one of 0, no, n, false, negative, absent, unknown.
- NEG = 4188540/45878245 No; 9189/45878583 Negative; 9190/45880296 Not detected; 4132135/45884086 Absent; 4272339/45880729/35818789 False; 4139623/42530718 No growth; 4142856/42531041 Not isolated; 4069590/45884153 Normal; 4124462/45878582 None; 45878588 Not present; 4129922/45877986/45884595 Unknown/Not known; 4294169/45882470 Not applicable.
- Precoordinated negated situations (for example 4012365 No tenesmus, 40481925 No history of clinical finding) are never descendants of the selected findings, so they are never selected.
- Phenotypes also exclude Susceptible/Sensitive/Intermediate/S/I values.
- A missing answer means no row, and is not counted (E6).

## G6. Time windows and episode (E10, E11)
- **Symptoms, signs, comorbidities and sepsis:** no date window. The only facts with these concepts come from the ED sections of the eCRF; overlapping concepts of other items are subtracted (G3).
- **Site of infection:** facts must be dated on or after the index date. Item 75 (previous infections) uses the same infection concepts with its own earlier date (item 74).
- **Previous infection (s3_61) and previous MDRO infection (s3_66):** anchors are dated strictly before the index date.
- **Colonisation (s3_69):** any date. **MDRO colonisation (s3_72):** the index date minus 365 days to the index date, both limits included, as ROWS defines it.
- **Blood-culture facts:** dated on or after index − 1 day, with no upper limit (BRIEF §3: "whatever its date"). The lower limit separates previous-infection and colonisation cultures, which can also have blood specimens.
- **Antibiotics (s3_60):** records dated after index + 365 are excluded (ROWS). ED empirical antibiotics (item 92, which has no date of its own) carry the ED date, so DRUG_EXPOSURE rows dated exactly on the index date are not counted as previous antibiotics.
- **Windowed items** use the window of the History-of-event attribute:
  - 12-month items: generic history plus windows up to 1 year;
  - s3_59 (hospital admission < 12 months) excludes windows of 1 month or less, which belong to item 61 (row s3_62);
  - 1-month items: windows of 1 month or less only.
- **Procedure windows:** surgery rows take PROCEDURE_OCCURRENCE between index − 365 and the index date; the ambulatory-procedure row takes index − 31 to the index date.
- **Deviation from E10, stated openly.** The ED episode is told from history by dates, not by `visit_occurrence_id`. Visit linkage cannot separate history recorded at the ED visit and stored under that visit. Dates can, because previous-form items carry their own dates (DD items 74, 81, 88) while ED items carry the ED date. The cost: previous-form records dated exactly on the index date are lost.

## G7. Links (E8)
- `lnk` = FACT_RELATIONSHIP in both directions with any relationship concept, ∪ `measurement_event_id`/`meas_event_field_concept_id`, ∪ `observation_event_id`/`obs_event_field_concept_id`, both directions.
- The target table of a field concept is read from the CDM vocabulary (concept_class 'Field'), using the table prefix of `concept_name`. This covers both concept ids per field.
- Domain ids: 21 Measurement, 27 Observation, 36 Specimen, 19 Condition, 10 Procedure, 17 Device, 13 Drug.
- How far links are followed:
  - isolates: 1 hop from an anchor, or 2 hops via an MDRO record for phenotypes;
  - previous MDRO infection: up to 3 hops from the previous-infection anchor (flag → organism → culture → syndrome).
- No link is ever rebuilt from person, date or visit.

## G8. Specimen (E9)
- A culture counts as a blood culture if either holds:
  - its test concept names blood: descendants of 1092812 (Bacteria | Blood | Microbiology), 1092738 (Fungus | Blood | Microbiology) or 4107893 Blood culture;
  - it is linked to a SPECIMEN row whose `specimen_concept_id` is a descendant of 4001225 Blood specimen (DD item 96 = SNOMED 119297000).
- Tests that do not name the specimen need the linked blood specimen. Examples: 3002619 Bacteria identified in Specimen by Culture (LOINC 6463-4, which DD gives for cultures) and 4189544 Microbial culture.

## G9. Isolates, MDRO, phenotypes
- **Isolates.** An isolate is one of:
  - (A) a blood-culture measurement whose value is an organism;
  - (B) an organism record linked to a blood-culture measurement whose value is positive;
  - (C) a positive blood-culture measurement with no organism linked directly or through its specimen, with organism 0;
  - (D) an organism observation linked directly to a blood specimen.
- **isolate_id** = 'M'||measurement_id or 'O'||observation_id.
- **Positive** = an organism value, or a value in POS: 9191/45884084 Positive, 4126681/45877985 Detected, 4181412/45879438 Present, 4188539/45877994 Yes, 4135944/45879152 True, 4186921/42530751 Isolated, 36032835 Growth.
- **Anchors of an isolate** = its organism record, the positive culture it hangs from, and their linked specimens when a specimen belongs to only one isolate.
- **MDRO** = 1 if the organism is a descendant of 37017134, or if a non-negated record (the anchor itself or one linked to an anchor) has concept, value or qualifier in MDRSET. MDRSET = descendants of 37017134 Multidrug-resistant bacteria and of 37016308 Infection caused by multi drug resistant bacteria, plus 36307673 Multidrug-resistant organism (MDRO), 1621092 Multi-resistant and 36304673 Known bacterial drug resistant infection.
- **Phenotype k** = a record linked to an anchor, or to an MDRO record linked to an anchor, that is not the organism record of any isolate. Its concept or value must be one of:
  - a susceptibility test of the phenotype's antibiotic, by any method (LOINC Hierarchy "<drug> | Isolate | Antibiotic susceptibilities" and LOINC Group "<drug>Susc|Isolate"), with a value that is not susceptible, intermediate or negative;
  - for phenotypes 1-3, a SNOMED resistant-organism concept (penicillin- or ampicillin-resistant, MRSA or methicillin-resistant staphylococci, VRE or VRSA).
- **Aetiology:** the exact code for each of the five species; descendants of 4166716 Enterobacterales (itself included) → Other Enterobacterales; everything else, including organism 0 → Other bacteria.

## G10. One value per patient
For Charlson, SOFA, qSOFA and recorded age the order is: preferred concept, then the record closest to the index date, then the lowest record id. Age falls back to the PERSON birth fields when no recorded age exists.

## G11. Consistency between files
- `cohort.bc_positive` = 1 if and only if `isolates.sql` returns at least one isolate for the person; both use the same logic.
- The 11 site rows and s3_81 use the same concept sets. Unknown = cohort persons with no ED-episode record in the union of the 11 sets, so each patient falls in exactly one site.
- qSOFA rows s3_54-s3_57 share one selection rule, so each patient falls in at most one.

## G12. Alternatives considered and rejected (globally)
- Vital-sign numeric thresholds for the signs: the numbers are other items (G2).
- Visit linkage to tell episode from history: deviation explained in G6.
- Route or end date to tell previous from empirical antibiotics: an ETL default on the empirical antibiotic would make every ED patient positive.
- Anatomical-site concepts as values of "site of infection": DD gives only category names. The natural OMOP target is the infection concept, which is covered.
- Rebuilding microbiology links from person and date: forbidden by E8.
