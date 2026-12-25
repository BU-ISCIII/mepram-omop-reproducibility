# ASSUMPTIONS_REVISED (revision 3, after inputs_rules/ETL_basic_rules.md)

These decisions apply to the files resent in revision 3. Files not resent keep spec_start/ASSUMPTIONS.md (revision 2); R8 explains why the rules leave them as they are.

R1 Index date (replaces G1). The visit_start_date of the ED visit 9203. There is exactly one per person and it is the index date (P2), so the fallbacks are dropped. The old index block in the unchanged files returns the same date.

R2 Index episode versus previous events (replaces G2). The visit link decides, not dates. ED rows carry the ED visit. Previous infections, colonisations and previous antibiotic treatments have visit_occurrence_id NULL (P5, L1, L2, D1, D2, M5). The site of infection is the only CONDITION_OCCURRENCE with a condition status, 32890 (S1). Sepsis and septic shock are ED condition rows without a status (S2). Dates are used only where rows.csv asks for them: s3_60 (start <= index + 365), s3_66 (infection date < index) and s3_72 (index - 365 to index). Basis: E10, E11.

R3 History items (replaces G4 for comorbidities and MDRO risk factors). A Yes answer is an OBSERVATION with the item concept in value_as_concept_id (H2, P7). Its observation_concept_id is 1340204 or a time-qualified member of the same family. In this vocabulary every member of that family descends from 1340204 (within 10 y > 5 y > 3 y > 1 y 1340218 > 6 m > 3 m > 2 m > 1 m 1340216 > 3 w > 2 w > 1 w, plus the "longer than" chain), so the rows read desc 1340204.
- Devices use 1340204 with the insertion or implantation procedure given by the 'Maps to value' of "<device> in situ" (H7).
- CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE (empty, N1), the observation-attribute branches and 40770405 are no longer read for these items (E7). Dropping them removes cross-item hits from site, symptom and previous-infection rows.
- The window lives in the history concept (H3). s3_62 reads desc 1340216. s3_59 reads desc 1340204 minus desc 1340216. All other rows read the whole family.
- H4 guarantees that every level of a multi-level item (items 20, 25, 27) has a row whose value descends from the item concept.

R4 Explicit No answers (adds to G5). H3 rows (40481925, 4166732, with the item concept as value) are never counted, because their attribute is not a history concept.
- A person with a No row whose value is in the row's set is removed from that row. The item was answered No, so a positive value in the set can only come from another item (item 21 cancer type, item 26 liver type, or an H4 item-concept row).
- Checked in the vocabulary: no item concept of another Yes/No item falls inside a row's set (for example hemiplegia is not under cerebrovascular disease, AIDS is not in the immunosuppression set, and lymphoma and leukaemia are disjoint and removed from s3_36).
- Not applied to s3_62: the No rows of items 60 and 61 are identical.
- Exact for s3_59: the item 61 No row is loaded only when item 60 is not Yes (H3).

R5 Microbiology (replaces G6 to G10 for BC+, isolates, phenotypes, s3_66, s3_69 and s3_72). Only the event fields and the documented relationships are followed (E8):
- culture to specimen: 1147049 (M1);
- organism to culture: 1147138 (M2);
- MDRO flag and phenotypes to organism: 1147165 (M3, M4);
- previous-infection condition to organism: FACT_RELATIONSHIP 19 -> 27 (L1).

How each item is read:
- Blood culture = specimen_concept_id 4001225 (M6). It is never inferred from the test concept, from measurement_source_concept_id or from the date (E6, E9).
- Positive = 9191 (M1) and MDRO = 9191 (M3).
- One isolate per culture record (M2). When an organism has several 'Maps to' targets (V2), the best-ranked aetiology is kept.
- A previous colonisation chain = a culture with visit NULL whose organism is not the target of a 19 -> 27 relationship (L1, L2, M5).

R6 Placeholders (adds to G5).
- 4327875 with condition_source_value NULL = an empty previous syndrome (L1).
- 4259632 = a record without organism (M2).
- An empty site is loaded with the Unknown concept (S1) and, by G4, a NULL source value.

R7 Concept choices. The rules give no item-level mapping, so concepts still come from the vocabulary (E1).
- Inside a pool identified by structure (site rows; history values), a set is widened to standard alternatives that no other item of the pool could use: s3_39, s3_49 and the site rows.
- A set is narrowed when another item of the pool falls inside it: s3_36 and s3_43.
- Unknown site (s3_81) is the complement of the 11 other site sets.

R8 Kept. G3, G5 (negation list of the unchanged files), G9 (aetiology sets), G10 (phenotype groups, now plus the explicit tests), G11 and G12 (V1 confirms concept 0 plus source concept for Tenesmus), G13 (H6: scores are MEASUREMENT value_as_number), G14 (P1). Unchanged files and why:
- symptoms s3_09 to s3_24: H1, the finding is read as CONDITION_OCCURRENCE or as an observation attribute; the extra question-attribute branch never matches and adds nothing.
- signs s3_26 to s3_32: H1, H3, H5. The abnormal finding is read. Normal-finding rows and 4189457 rows are outside the sets. 196236 Septic shock is not under 317002, 317376 Tachypnoea is not under 312437 Dyspnoea, and 37162916 is not under 437663.
- qSOFA, charlson.sql and sofa.sql: H6.
- s3_07: P1.

Vocabulary checks for revision 3 (Grep and read-only breadth-first walks of concept_ancestor_direct.tsv):
- History-of family 1340204 to 1340226 and its hierarchy.
- 'Maps to value' (all with 'Maps to' 1340204):
  - 40491445 Intravenous catheter in situ -> 4214115
  - 40486191 Central venous catheter in situ -> 4052413
  - 4234785 Nontunneled central venous catheter in situ -> 42709988, and 4231223 Tunneled -> 40482732 (both under 4214115)
  - 4208026 Urinary catheter in situ -> 36715149
  - 42709970 Nasogastric tube in situ -> 4227418
  - 42539099 Prosthetic heart valve in situ -> 4145884 (under 4145119, 37204304 and 4301351)
  - 4265443 Device in situ -> 37204303
  - 45763675 Ventriculoperitoneal shunt in situ -> 4188466
  - 761997 History of hemodialysis -> 4120120
  - 600783 History of peritoneal dialysis -> 4324124
  - 765465 Hospital inpatient stay within past 30 days -> 1340216 + 4205408
- Sepsis: 196236 is not under 132797; 4029281 Sepsis syndrome is not under 132797.
- Neoplasms: 432851 and 439392 are under 443392; the liver cancers 201519, 4246127 and 4001171 are under 194984.
- 4267414 AIDS is under 439727 and 433740; 4186898 and 255573 are under 4063381.
- Sites:
  - 42537216 Catheter related bloodstream infection is under 4181811 and 4028265.
  - 1076394 is under 132797 only.
  - 198809 Acute cholecystitis is under 195856.
  - 4283893, 4226263, 372328, 441589, 196152 and 435785 are under no infection concept.
- Phenotypes: the 16 "[Susceptibility]" tests (3009403, 3025242, 3024831, 3004705, 3009016, 3014271, 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628) each fall under exactly one spec_start phenotype group.
- Structural concepts: 1147049, 1147138, 1147165, 32890, 45878594, 4001225, 4046280, 4048506, 4259632, 4327875, 40481925, 4166732.
