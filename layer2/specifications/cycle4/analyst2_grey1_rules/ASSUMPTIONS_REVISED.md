# ASSUMPTIONS_REVISED.md: global decisions changed by the ETL basic rules

Rule IDs (G1 to N1) refer to inputs_rules/ETL_basic_rules.md, E1 to E11 to expert_practice.md. Everything not stated here keeps spec_start/ASSUMPTIONS.md, in particular the clinical concept sets (roots, exact versus descendants, EXCEPT lists) unless CHANGES.md says otherwise. The rules give structure, not the item-to-concept map, so concept choices change only where a rule or the vocabulary forces it.

## R1. Index date (replaces G1)
index_date = visit_start_date of the person's Emergency Room Visit 9203; there is exactly one per person and its start is item 2 (P2). If it were missing: observation_period_start_date + 365 (P3). The 262 and any-visit fallbacks are dropped. episode_start_date is not used, because it can be the day before the index date (P4).

## R2. Findings in the ED: symptoms, sign categories, altered mental status, sepsis (replaces G3 P1-P5 and G4 for these rows)
- A present finding is a CONDITION_OCCURRENCE of its concept, or an OBSERVATION with the concept in observation_concept_id when the standard concept is in the Observation domain (H1, H5, S2). Both tables are searched with the same set, because a set can mix domains.
- Rows must carry a visit_occurrence_id (P5); condition rows must have no condition_status (S1: only site rows have one). This keeps out previous infections (visit NULL, L1) and the site row.
- Value-based branches are dropped: in this ETL a finding in value_as_concept_id is a negation (H3: 4189457, 40481925, 4166732, 4168192) or a history value (H2), never a present ED finding.
- Measurement branches are dropped: vital signs are numeric MEASUREMENT rows (H5), and the sign category is the condition row, already derived by the ETL from the number when the category is empty (H5). Thresholding the number again would count persons whose category was answered No.
- Verbatim and number negation filters are dropped (G4: rely on concept fields; H3 defines every negation).

## R3. History items: comorbidities, immunosuppression, risk factors 60-73 (replaces G3 P1-P4 for these rows)
- A Yes answer is an OBSERVATION with observation_concept_id in 1340204-1340226 and value_as_concept_id in the item set (H2, H4, H7). concept.tsv confirms that these 23 ids are exactly the "History of event" family (generic, "within ...", "longer than ... ago"); 1340227 is unrelated.
- CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE and attribute branches are dropped (H2; P7 for admissions; H7 and N1 for devices, DEVICE_EXPOSURE is empty). The non-family history attributes of spec_start (4214956, 4215685, 4207283, 3021806, 3027619, 40770405, 3002660, 3035885, 4160039, 4160001, 46234706) are dropped (H2).
- "No" rows (40481925, 4166732) never match, because their attribute is outside the family (H3).
- Descendants of the item concept are sufficient: a level whose concept does not descend from the item concept also gets a row with the item concept (H4).

## R4. Negation guard for comorbidities (rows s3_34 to s3_50)
A comorbidity counts only if the person has no 40481925 row whose value is in the same set. H3 loads each explicit No with the item concept as value. The guard therefore removes persons whose item was answered No but who carry a positive value of the same set from another item: the open-code companions (item 21 cancer type, item 26 liver disease type; V2) or a level concept of another item (H4, for example a diabetes complication under chronic kidney disease). Vocabulary check: no comorbidity root descends from another, except lymphoma and leukaemia under 443392 and AIDS under 433740, which the sets already exclude. So only the item's own No can trigger the guard. The H3 exception for item 20 keeps this consistent.

## R5. Time qualifiers (H2: they belong to the mapping table)
They are not used, except where they are the only possible separation:
- Items 60 and 61 both carry an admission value. The vocabulary's own maps (765465 Hospital inpatient stay within past 30 days to 1340216 + 4205408; H/O: Admission in last year to 1340218 + 8715) point to "within 1 month" for item 61. If both items used the same attribute, the H3 exception still decodes them: no item 61 No row exists when item 60 is Yes. So 2 positive admission rows, or 1 positive row plus a 4166732 admission row, can only mean item 61 = Yes. s3_59 excludes the "within 1 month or less" attributes and persons with a 4166732 admission row (item 60 = No).
- Item 65 is the only "last month" procedure item; item 61, the other "last month" item, has an Observation- or Visit-domain value (8715, 4205408, 9201). So s3_65 also accepts a "within 1 month or less" row with a Procedure-domain value.

## R6. Devices (H7)
Values are the 'Maps to value' of the SNOMED "<device> in situ" findings (concept_relationship.tsv; all of them map to 1340204):

| Finding | Maps to value |
|---|---|
| 40491445 Intravenous catheter in situ | 4214115 Catheterization of vein |
| 40486191 Central venous catheter in situ | 4052413 Central venous cannula insertion |
| 42872380 PICC in situ / 4231223 / 4234785 | 4322380 / 40482732 / 42709988 |
| 4208026 Urinary catheter in situ | 36715149 Introduction of urinary catheter |
| 42709970 Nasogastric tube in situ | 4227418 Insertion of nasogastric tube |
| 42539099 Prosthetic heart valve in situ | 4145884 Prosthetic replacement of heart valve |
| 4265443 Device in situ | 37204303 Insertion procedure |

37204303 is an ancestor of 4214115, 4052413, 4322380, 4227418 and 4076762, so s3_64 uses it without descendants. 37204304 Implantation procedure is no device value, so s3_68 accepts it under any history attribute. No "venous catheter in situ" finding exists, so s3_63 keeps every venous candidate. Item 71 (VP shunt) is not an H7 device: it is a plain H2 item (Ventricular shunt in situ maps to value 4287375, Cerebrospinal fluid drainage device in situ to 40492327).

## R7. Site of infection (replaces T-SITE and G5 first bullet)
A CONDITION_OCCURRENCE with condition_status_concept_id 32890 and the concept in the site set (S1). No date window, no observation branch, no "resolved" test. The EXCEPTs that make sites mutually exclusive are kept. The exclusion that only protected comorbidities (194984 in s3_82) is dropped, because comorbidities are observations (H2). Unknown (12) adds 4327875 Infection of uncertain etiology (the concept L1 uses for an empty syndrome; the vocabulary has no "unknown site" concept), plus 132797 and 132736 exact, at no cost because status 32890 isolates site rows. Only persons without another site row count.

## R8. Blood cultures, isolates, MDRO, phenotypes (replaces G7, G8 for bc_positive, S4, S5)
- Blood culture record = culture MEASUREMENT whose measurement_event_id is a SPECIMEN with specimen_concept_id 4001225, meas_event_field_concept_id 1147049 (M1, M6; E9). The test concept is not used (M6).
- Item 95 Yes = value_as_concept_id 9191 (M1). No date window (brief section 3; P6: ED cultures are sometimes dated before the day preceding admission).
- One isolate per culture measurement (M2: one organism per record). Several organism rows of one measurement (V2) stay one isolate. The organism reported is a named species if any, else an Enterobacterales descendant, else the lowest id.
- Organism = OBSERVATION with obs_event_field_concept_id 1147138 and observation_event_id = measurement_id (M2); 4259632 when the record has no organism, which gives "Other bacteria".
- MDRO = an OBSERVATION with obs_event_field_concept_id 1147165, observation_event_id = the organism observation, value 9191 (M3). Its concept is not constrained: the structure identifies the flag, and the concept belongs to the mapping table.
- Phenotype = MEASUREMENT with meas_event_field_concept_id 1147165 linked to the organism, value Resistant (M4). The test-to-phenotype table is spec_start's (17 tests verified in concept.tsv).
- All fallbacks are dropped (E7). isolate_id = 'M' followed by the measurement_id, in both files.

## R9. Previous forms (replaces G5 bullets 2, 3, 6 and G8 for these rows)
- Previous infection = CONDITION_OCCURRENCE with visit NULL and condition_status NULL (L1, P5); no concept set needed. "Syndrome filled in" excludes 4327875 rows with condition_source_value NULL (L1).
- MDRO previous infection: condition, FACT_RELATIONSHIP 44818768 (or the reverse 44818866), organism observation, MDRO flag 9191 (L1, M3); condition dated before the index date (P6, rows.csv).
- Colonisation record = OBSERVATION with visit NULL on the carrier side of FACT_RELATIONSHIP 44818768 or 44818866 between two observations, whose partner is an organism observation (field 1147138) (L2, M2). "Organism filled in" = organism concept other than 4259632.
- Previous antibiotic = DRUG_EXPOSURE with visit NULL (D1, P5); the empirical ED antibiotic carries the ED visit (D2).
- Both FACT_RELATIONSHIP directions are accepted (E8).

## R10. Scores and age (replaces G9 and the age representation)
Scores = MEASUREMENT value_as_number (H6), same concepts, one per person (closest to the index date). Age = completed years from the PERSON birth date to the index date; item 4 is not loaded (P1, N1). Over 65 = age >= 66 (P1 states this equals item 8).

## R11. Derived or imputed values that cannot be separated (G2)
Sign categories derived from numbers when empty (H5) and empty sites loaded as Unknown (S1) look like recorded answers. The queries follow the ETL; CHANGES.md states the risk.

## R12. Superseded
The NEG list and verbatim filters (old G4); the HIST, SYM and SIGN attribute lists (old G3); the -7-day culture window (old G7); date windows for sites, admissions and previous infections (old G5); the generic link graph and shared-specimen rule (old G8).
