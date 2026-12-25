# Global decisions revised with the ETL basic rules

Added material: `inputs_rules/ETL_basic_rules.md` (rule IDs below). spec_start/ASSUMPTIONS.md still describes the files that are kept unchanged. Where it conflicts with this file, this file applies to the changed files.

## R1. Index date, visit and dates
- P2: each person has exactly one VISIT_OCCURRENCE, with concept 9203, whose visit_start_date is item 2. Rewritten files use min(visit_start_date) of the 9203 visits. cohort.sql falls back to observation_period_start_date + 365 (P3); this only fills a missing date. The index logic in spec_start (earliest ER visit, then any visit, then observation period) gives the same date under P2.
- P5: every row recorded in the ED carries the ED visit. Previous infections, colonisations and antibiotics have no visit (visit_occurrence_id NULL). P6: admission items are dated on the index date, symptoms at onset, ED cultures at the culture date, and previous events at their own date. In the rewritten files these markers replace the date-proximity episode rules X and Y of spec_start (E8, E10: no link is rebuilt from dates).

## R2. Negations
- H3 puts a negation in observation_concept_id (40481925, 4166732, 4189457 or 4168192), with the finding as the value. S2: Sepsis or septic shock answered No gives no row. P1: item 8 answered No gives no row.
- Rule used in every query: a row counts only through its attribute. The attribute is either the finding concept itself (condition_concept_id, or observation_concept_id for Observation-domain findings, H1) or a History-of concept from desc(1340204) together with the value (H2). A value or a source concept on its own never asserts anything (H3, E3, E5). Checked in the vocabulary: 40481925 (a child of 4189457) and 4166732 (a child of 4168192) are not descendants of 1340204.
- The NEG value checks in the kept files never fire under H3. They cannot remove a Yes row, because the value of a Yes row is the condition or procedure itself.
- Source-concept branches were removed from the rewritten history rows (s3_62, s3_64, s3_65, s3_68, s3_70). The No row of the same item may carry the same *_source_concept_id, and the NEG checks would not stop it. V1 makes these branches unnecessary: when a concept has a valid 'Maps to', the ETL writes the standard target.

## R3. Condition rows and how to tell them apart
CONDITION_OCCURRENCE holds five kinds of rows:
- Symptoms (H1): ED visit, onset date.
- Sign categories, including the normal findings (H5): ED visit, index date.
- Sepsis and septic shock (S2): ED visit.
- Site of infection (S1): ED visit, index date, condition_status_concept_id 32890. These are the only rows with a status.
- Previous infections (L1): no visit, no status.

So: sepsis = sepsis concept + a visit + no status; site = status 32890; previous infection = no visit and no status. Symptoms, signs and sepsis share the table and the visit, so they can only be told apart by concept, and their concept sets must not overlap (s3_12).

## R4. History items (comorbidities, causes of immunosuppression, MDRO risk factors)
- H2: an OBSERVATION whose observation_concept_id is in desc(1340204), with 1340204 itself written explicitly, and whose value_as_concept_id is the condition, procedure or contact.
- The History-of hierarchy, verified one level at a time:
  - 1340204 > 1340219 (10 years) > 1340225 > 1340224 > 1340218 (1 year) > 1340226 > 1340222 > 1340220 > 1340216 (1 month) > 1340223 > 1340221 > 1340217.
  - The "longer than" variants sit under 1340206.
- Time windows are in the attribute (H2, H3). Items 60 and 61 share the admission value (H3 exception) and differ only by attribute: item 61 = desc(1340216); item 60 = desc(1340204) minus desc(1340216).
- H4: for a multi-level item (diabetes, liver disease, neoplasia), the item concept with its descendants finds every Yes level.
- H7: a device item is 1340204 plus the 'Maps to value' of "<device> in situ". DEVICE_EXPOSURE is empty (N1). Values verified, all inside the kept sets:
  - Venous catheter: 4214115, 4052413, 4322380, 40482732, 42709988.
  - Urinary catheter: 36715149, 4076762, 4250000, 4023112.
  - Nasogastric tube: 4227418.
  - Prosthetic valve: 4145884, 44783274, 4165384, 4298105, 4160418.
  - Other indwelling devices: Device in situ 4265443 maps to 37204303.
  - VP shunt (an H2 item, not an H7 device): 45763675 "Ventriculoperitoneal shunt in situ" maps to 4188466.
- P7: admission concepts appear only as values. 4138933 Admission to intensive care unit is under Admission to department (4137915), not under 8715 or 4205408, so the admission and ICU sets do not overlap.

## R5. Microbiology (M1-M6, V2)
- **Blood-culture record:** a MEASUREMENT with meas_event_field_concept_id 1147049 whose measurement_event_id is a SPECIMEN with specimen_concept_id 4001225 (M1, M6). The test is not constrained, because:
  - the protozoa test (3048173) and the no-organism test (3024461) do not name a specimen;
  - virus and fungus blood tests exist (3005074, 3009171);
  - only culture measurements point to a specimen (E9).
- **Item 95 Yes:** value 9191. BC+ and the isolates have no date or visit filter. The brief says "whatever its date", and previous cultures are already excluded because their specimen is 4048506 (M6).
- **Isolate:** one such measurement; isolate_id = measurement_id.
- **Organism:** the OBSERVATION with field 1147138 pointing to that measurement (M2); 4259632 if the record has no organism. V2 can give several organism rows per culture. One is chosen: a named species first, then Enterobacterales, then the lowest concept_id.
- **MDRO:** an OBSERVATION with field 1147165 pointing to an organism observation of the isolate, with value 9191 (M3). Its concept is not used.
- **Phenotypes:** a MEASUREMENT with field 1147165 pointing to an organism observation of the isolate, with value 45878594 (M4). The test-to-code mapping:

  | Code | LOINC "<antibiotic> [Susceptibility]" concepts |
  |---|---|
  | 1 | 3009403 ampicillin, 3025242 penicillin, 3024831 penicillin G |
  | 2 | 3009016 methicillin, 3004705 oxacillin, 3023852 cefoxitin |
  | 3 | 3014271 vancomycin |
  | 4 | 3035366 amoxicillin+clavulanate |
  | 5 | 3022324 piperacillin+tazobactam |
  | 6 | 3025361 ceftriaxone, 3027141 cefotaxime |
  | 7 | 3006072 cefepime |
  | 8 | 3024521 ceftazidime |
  | 9 | 3023143 ciprofloxacin |
  | 10 | 3009196 meropenem |
  | 11 | 43533627 ceftolozane+tazobactam |
  | 12 | 43533628 ceftazidime+avibactam |

## R6. Previous infections, colonisations and antibiotics (L1, L2, D1)
- **Previous infection record:** a CONDITION_OCCURRENCE with no visit and no status. Its syndrome counts as filled in unless the row is 4327875 with condition_source_value NULL (L1, G4). Its organism observation is reached through FACT_RELATIONSHIP (domains 19 and 27), and from there the MDRO flag through field 1147165. The record's date is condition_start_date (L1, M5).
- **Previous colonisation record:** the carrier OBSERVATION on the other side of a 27-27 FACT_RELATIONSHIP whose other side is an organism observation (field 1147138) (L2). The organism counts as filled in when its concept is not 4259632 (M2). The record's date is the carrier observation date. Neither the carrier concept nor the MDRO concept is needed.
- **Previous antibiotics (s3_60, kept):** a DRUG_EXPOSURE with no visit (D1). The empirical ED treatment has the ED visit and is dated on the index date (D2). spec_start's logic gives the same result.

## R7. Site of infection (S1)
- One row per person, CONDITION_OCCURRENCE with status 32890. An empty site gets the Unknown concept.
- Because only site rows compete, each category set may include a plausible generic concept: the worst it can do is move a patient between site rows (E7).
- Overlap exclusions between categories are kept: biliary, urinary and genital out of intra-abdominal; catheter infections out of skin and cardiovascular; soft tissue out of osteoarticular; urinary out of gynaecological.
- Unknown = persons with no site row in the union of the other 11 sets.

## R8. Files kept, and why they stay valid under the rules
- **age.sql, s3_06:**
  - Item 4 is not loaded (P1, N1), so the recorded-age branch returns nothing and the fallback computes the age exactly as P1 describes.
  - P1 says item 8 is Yes exactly when this age is 66 or more, so the union in s3_06 is that set.
- **s3_07:** P1 (gender_concept_id 8507).
- **Symptoms other than s3_12, and the signs s3_26 to s3_32:**
  - The branches match the finding concept, so H3 negation rows (4189457 + value) are not matched.
  - Site and previous-infection rows are removed by the infection exclusions. No generic site concept falls in a symptom or sign set (checked).
  - The symptom fever set excludes 4141062 "Fever greater than 38 Celsius", which sits under Fever and is the most likely concept for item 36 = 2 (s3_29).
  - The MEASUREMENT branch covers Measurement-domain sign concepts (H1 only names the Observation-domain exception).
- **Comorbidities other than s3_36:**
  - The attribute set contains desc(1340204), and 40481925 is outside it.
  - The condition branch finds no rows from other items: generic site concepts are not under comorbidity ancestors (checked), and the comorbidity sets that could overlap with infections exclude them.
- **s3_59, s3_63, s3_67, s3_71, s3_73 to s3_77:**
  - They are attribute-based and have no source branch.
  - The values are checked against R4.
  - PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE do not hold these items (N1, H7), so those branches are empty.
- **s3_60:** D1 and D2, as in R6.
- **qSOFA rows, charlson.sql, sofa.sql:**
  - H6: MEASUREMENT with value_as_number, which is the first value these queries read.
  - Concepts verified: 506600 and 1616732; 42538860 and 715970; 1616852, 36684937 and 1616328.
  - The SOFA component concepts (1616907, 1616439, 1617534, 1617043, 1616896, 1616355) are not in the total set.

## R9. Residual risks
- **Derived signs (H5):** when a categorical sign item is empty and the measured value is recorded, the ETL derives the category, and type concepts do not flag it (G2).
  - Derived Yes rows cannot be told apart from recorded ones, so s3_26, s3_27, s3_28, s3_29, s3_30 and s3_32 may count more patients than the source items.
  - No reliable marker exists (G4 does not document source values for derived rows), so no query was changed (E6, E7).
- **Concepts chosen in the mapping table:**
  - If 437663 Fever was used for both the symptom and the sign, s3_29 misses patients and s3_09 gains some.
  - The value concepts of items 64 and 65 are not documented.
  - So are the concepts for each site category.

## R10. Vocabulary checks for this revision
- **Structural concepts:** all structural concepts quoted in the rules exist with the stated names (32890, 4001225, 4046280, 4048506, 3024461, 4259632, 1147049, 1147138, 1147165, 45878594, 9191, 9189, 44818768, 44818866, 4327875, 44777566).
- **Culture tests:**

  | Specimen | Bacteria | Fungus | Virus |
  |---|---|---|---|
  | Blood | 3023368 (600-7) | 3009171 (601-5) | 3005074 (5883-4) |
  | Urine | 3026008 (630-4) | 3041748 (40435-0) | 3016439 (14457-6) |
  | Unspecified specimen | 3002619 (6463-4) | 3000494 (580-1) | 3028433 (6584-7) |

  Other tests: protozoa 3048173 (38401-6); microorganism, no organism recorded, 3024461 (11475-1).
- **Organisms:** the SNOMED codes 112283007, 56415008, 3092008, 52499004, 9861002 and 417937002 are standard concepts 4011683, 4209452, 4149419, 4198675, 4321152 and 4166716.
- **Malignancy:**
  - 4147164 covers 432571 (lymphoma), 317510 (leukaemia), 437233 (myeloma) and 438383 (essential thrombocythemia).
  - 433435 Carcinoma in situ is under 438112 only.
  - 439392 and 432851 are under 443392.
- **Pain hierarchy:** 4167250 Renal pain and 4012551 Renal angle pain are under 200219 Abdominal pain. Loin pain and flank pain are not.
- **Sepsis:** 4029281 Sepsis syndrome (under 4080011 Organ dysfunction syndrome) is not under 132797. 37394658 Severe sepsis is under 132797. The septic-shock concepts that sit under 132797 are also under 196236.
- **Site additions:**
  - 4170143, 4134887, 4028069, 4258835, 43021283 and 4193988 are under 432250 only, apart from the parent-child links already in the sets.
  - 4179072 is under 132736 only.
  - 4193182 is a child of 4193988.
- **Invasive procedure:** 40573496 (upgraded) has 'Maps to' 4322976 Procedure.
