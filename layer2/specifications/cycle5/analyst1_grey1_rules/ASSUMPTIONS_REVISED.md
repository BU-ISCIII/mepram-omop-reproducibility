# ASSUMPTIONS_REVISED (revision with inputs_rules/ETL_basic_rules.md)

These decisions replace the named sections of spec_start/ASSUMPTIONS.md for the files listed in CHANGES.md. Rule IDs are those of ETL_basic_rules.md. Vocabulary checks were made with Grep and direct-parent walks in vocabulary/.

R1 Index date (replaces G2). visit_start_date of the single 9203 visit (P2). Fallback, not expected: observation_period_start_date + 365 (P3). Unchanged files keep the spec_start idx CTE, which returns the same date under P2.

R2 Groups and microbiology (replaces G3, and G10 for microbiology).
- Sepsis: CONDITION_OCCURRENCE in desc(132797) with the ED visit and without status 32890 (S2, P5). S1 removes site rows such as Sepsis due to UTI, and the visit removes previous infections (L1). No row means No (S2). 196236 Septic shock is not under 132797 (checked).
- Blood culture: culture MEASUREMENT linked by meas_event_field_concept_id 1147049 / measurement_event_id to a SPECIMEN 4001225 (M1, M6). Positive = value 9191 (item 95). No date or visit condition ("whatever its date").
- Isolate = that measurement, one per eCRF record (M2, G3). Organism = OBSERVATION linked by 1147138 (M2). Several organism rows from one code (V2) still give one isolate; the organism kept is the one with the highest aetiology rank. MDRO = OBSERVATION linked to an organism row by 1147165 with value 9191 (M3). Phenotype = MEASUREMENT linked to an organism row by 1147165 with value 45878594 (M4).

R3 History items (replaces G4 for comorbidities and MDRO risk factors). Yes = OBSERVATION with observation_concept_id in desc(1340204) and the clinical concept as value_as_concept_id (H2, H7, P7).
- desc(1340204) is the whole family (23 concepts, checked in concept_ancestor_direct): 1340204 > within 10 y > 5 y > 3 y > 1 y (1340218) > 6 m > 3 m > 2 m > 1 m (1340216) > 3 w > 2 w > 1 w, plus the "longer than" chain.
- CONDITION, PROCEDURE, DEVICE and attribute-concept branches are dropped (H2, N1; E7).
- Items 60 and 61 share the admission value (the H3 exception says the item-61 No row would deny item 60), so the window tells them apart: item 61 = attribute in desc(1340216); item 60 = the rest of the family.
- Device in-situ values were checked: CVC 4052413; IV, PICC and tunnelled catheters are in desc(4214115); urinary values are in desc(36715149); NG tube 4227418; prosthetic heart valve 4145884 or 4165384; Device in situ 37204303.

R4 Negations (replaces G5 where rewritten). No answers use the attributes 40481925, 4166732, 4189457 or 4168192 with the finding as value (H3), and none of these is in desc(1340204). Sepsis and septic shock No give no row (S2). A sign answered No is a normal finding (H5); 4337838, 4297303, 4026687, 4049362, 4065875 and 40488910 are outside every sign and symptom set (checked). Rewritten queries need no NEG list.

R5 Previous events (replaces G6 and G7 for s3_60, s3_61, s3_66, s3_69, s3_72).
- Previous infections = CONDITION_OCCURRENCE without visit (L1, P5).
- Colonisations = carrier OBSERVATION linked by FACT_RELATIONSHIP 27-27 to an organism OBSERVATION (L2).
- Previous antibiotics = DRUG_EXPOSURE without visit (D1, D2).
- Each row is dated at its own eCRF date (P6), and the row definitions apply to those dates (E11).
- The only source field read is condition_source_value: NULL with 4327875 marks an empty syndrome (stated by L1). Otherwise G4 is followed.

R6 Site of infection (replaces Template T selection). Site rows = CONDITION_OCCURRENCE with status 32890 (S1). The map of RATIONALE_3 is kept for sites 1-11, plus desc(4028069 Infectious disease of nervous system) in CNS. Any other concept, and a person without a site row, is Unknown. One site per person, chosen by map priority.

R7 Derivations (replaces G11).
- Age comes from the date of birth (P1, N1); over 65 = age >= 66 (P1).
- The temperature fallback is removed: the ETL derives item 36 itself and stores No as a normal finding (H5), so the fallback could only add item 36 = 0 patients.
- Signs the ETL derived from measured values (H5) carry the same concepts and type concept (G2) as recorded ones and cannot be removed. s3_26 to s3_32 may therefore exceed the eCRF counts for patients whose categorical item was empty (risk accepted).
- The phenotype -> MDRO inference is removed (M4: phenotypes exist only when the flag is Yes).

R8 Not changed, confirmed by the rules:
- symptoms (H1, P5, P6);
- signs other than temperature (H5);
- Charlson, SOFA and qSOFA (H6; the SOFA components have their own LOINC concepts 1616355, 1616439, 1616896, 1616907, 1617043, 1617534, so no total is read from them);
- sex (P1).

Remaining risk: if the mapping table used 437663 Fever for the sign (item 36 = 2), s3_09 and s3_29 cannot be told apart.
