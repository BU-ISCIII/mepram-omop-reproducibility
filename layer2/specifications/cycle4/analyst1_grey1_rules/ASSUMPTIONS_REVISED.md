# ASSUMPTIONS_REVISED: global decisions changed by ETL_basic_rules.md

These replace the matching sections of spec_start/ASSUMPTIONS.md for every file listed in CHANGES.md. G2 (concept sets as standard concepts with descendants), G8 (score selection) and G13 (output) still hold. Rule IDs refer to inputs_rules/ETL_basic_rules.md.

R1 Index (replaces G1). Index date = visit_start_date of the person's 9203 Emergency Room Visit; the instance holds exactly one visit per person (P2, G1). The unchanged files keep the spec_start `ix` CTE, which returns the same date under P2.

R2 Findings of the ED episode (replaces G3, G4 and G12 for symptoms, signs and sepsis). A finding present in the ED is a CONDITION_OCCURRENCE of the finding concept, or an OBSERVATION whose observation_concept_id is the finding when that concept is in the Observation domain (H1, H5, S2). Rows must carry the ED visit (P5). That excludes previous infections, which have visit NULL (L1). Condition rows must not have status 32890, which excludes the site of infection (S1). No date window: symptoms are dated at onset (P6). Negations never match, because absence is written as 4189457 / 4168192 with the finding as value (H3), or as a normal finding (H5).

R3 History items (replaces G3 item 3, G4 and G10 for comorbidities and risk factors 60-73). Yes = OBSERVATION with observation_concept_id in desc(1340204 History of event) and the item concept, with descendants, in value_as_concept_id (H2, H7). desc(1340204) contains every time-qualified variant (vocabulary: 1340204 > within 10 y > 5 y > 3 y > 1 y 1340218 > 6 m > 3 m > 2 m > 1 m 1340216 > ...). The negation attributes 40481925, 4166732, 4189457 and 4168192 are outside desc(1340204), so "No" rows are never counted (H3). H4 guarantees that desc(item concept) finds every level of a multi-level item. Devices use the 'Maps to value' of the "<device> in situ" finding (H7). Checks: Venous/CVC/PICC/tunnelled in situ map to 4214115 or 4052413 and their descendants; Urinary catheter in situ maps to 36715149; Nasogastric tube in situ maps to 4227418; Prosthetic heart valve in situ maps to 4145884 or 4165384; Device in situ maps to 37204303.

R4 Standard fields only (replaces the source-concept part of G2). V1 makes every written concept standard. Matching `*_source_concept_id` against clinical sets is dropped, because a negation row may carry the item concept in its source field. The only exception is E2: concept 0 with a non-standard concept that has no valid 'Maps to' (tenesmus, s3_24).

R5 Site of infection (replaces G5 Rule E and G11). One CONDITION_OCCURRENCE per patient with condition_status_concept_id 32890 (S1). The named sets of spec_start are kept. Unknown = a site row whose concept is in none of them.

R6 Blood cultures, isolates, MDRO and phenotypes (replaces G6 and G7). A blood culture is a MEASUREMENT with meas_event_field_concept_id 1147049 whose measurement_event_id is a SPECIMEN with specimen_concept_id 4001225 (M1, M6). It is positive when value_as_concept_id = 9191 (item 95). Isolate = positive blood culture (one eCRF record, M2). The organism is the OBSERVATION with obs_event_field_concept_id 1147138 pointing to it. MDRO = an OBSERVATION with obs_event_field_concept_id 1147165 pointing to the organism, with value 9191 (M3). Phenotypes = MEASUREMENTs with meas_event_field_concept_id 1147165 pointing to the organism, with value 45878594 (M4). No link is rebuilt from dates (E8). The test concept and measurement_source_concept_id are not used (M6).

R7 Previous infections, colonisations and antibiotics (replaces G5 Rule H and the G10 bullets). Previous infection = CONDITION_OCCURRENCE with visit NULL (L1, P5). Its MDRO flag is reached through FACT_RELATIONSHIP 44818768 (domain 19 to 27), then M3. Colonisation = the observations joined by a 27-27 FACT_RELATIONSHIP 44818768/44818866 (L2). The organism side is the one linked by 1147138; 4259632 means no organism (M2). Previous antibiotic = DRUG_EXPOSURE with visit NULL (D1; D2 rows carry the ED visit).

R8 Derived and imputed values (E11). L1 gives the marker of an empty syndrome: 4327875 with condition_source_value NULL. Those rows are excluded from s3_61. For empty sites loaded as Unknown (S1) and signs derived from thresholds (H5), no marker is stated. G4 says source values hold the raw eCRF content and that empty ones are NULL, so s3_81 and the H5 sign rows require a non-null source value. Risk: if the ETL derived rows carry a non-null source value, the filter has no effect. It would only remove true answers if the ETL broke G4.

R9 Age (replaces G9). Item 4 is not loaded (P1, N1). Age = completed years from the PERSON birth date to the index date. Item 8 Yes holds exactly when that age is 66 or more (P1), so s3_06 uses it.

R10 Vocabulary checks added in this revision:
- Septic shock 196236 does not descend from 132797. Sepsis syndrome 4029281 is standard and also outside 132797.
- 4138933 ICU admission is not under 8715.
- Malignant neoplasm of liver (4246127, target of C22) sits under 194984.
- 37017134 and 45770553 are Organism-class concepts, so MDRO flags are told apart from organisms by their event field, not by concept.
- No valid non-standard SNOMED organism has two 'Maps to' targets.
- LOINC susceptibility ids: ampicillin 3009403; penicillin 3025242, 3024831, 3025125; methicillin 3009016; oxacillin 3004705; cefoxitin 3023852; vancomycin 3014271; amoxicillin+clavulanate 3035366; piperacillin+tazobactam 3022324; ceftriaxone 3025361; cefotaxime 3027141; cefepime 3006072; ceftazidime 3024521; ciprofloxacin 3023143; meropenem 3009196; ceftolozane+tazobactam 43533627; ceftazidime+avibactam 43533628.
