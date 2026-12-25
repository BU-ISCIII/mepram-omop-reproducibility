# Global decisions revised after ETL_basic_rules.md

These items replace the corresponding parts of spec_start/ASSUMPTIONS.md. Every other global decision there still applies.

1. **Index date.** The index date is the visit_start_date of the single VISIT_OCCURRENCE with visit_concept_id 9203 (P2). The ED-visit candidates, the "first visit" fallback and the observation-period fallback are dropped. As a safety net only, a person without that visit gets observation_period_start_date + 365 (P3). Age is never read from a recorded value; it is the completed years from the PERSON birth fields to the index date (P1, N1). Over 65 is age >= 66 (P1).
2. **ED rows and previous events.** Data recorded in the ED is identified by a non-null visit_occurrence_id (P2, P5: one visit per person). Previous infections, colonisations and antibiotic treatments are identified by a NULL visit (P5, L1, L2, D1). Their date windows follow rows.csv only (s3_60, s3_66, s3_72). The EPISODE table is not used to define any row (P4).
3. **Negations.** H3 encodes every "No" as its own observation concept: 40481925, 4166732, 4189457 or 4168192, with the finding in value_as_concept_id. S2 and M3 give no row or an explicit 9189. So the generic negative-value filter (neg CTE) is removed (E7). A finding in value_as_concept_id is counted only under a "History of" concept (H2, H3).
   - A person is excluded because of an explicit 40481925 row only where a code item could otherwise count them (s3_43, s3_45, s3_46).
4. **History items.**
   - Comorbidities, causes and MDRO risk factors are found only as OBSERVATION rows with a "History of" concept (1340204 and its OMOP Extension descendants) in observation_concept_id and the clinical concept in value_as_concept_id (H2).
   - CONDITION_OCCURRENCE, PROCEDURE_OCCURRENCE, dated-observation and Observation-concept branches are dropped, as are the non-standard 4214956 and 4160039 (V1).
   - Items with a window use the time-qualified concept: exactly 1340218 "within 1 year" for 12-month items, and 1340216 plus its descendants (1340223, 1340221, 1340217) for 1-month items. Where it cannot collide with other items, 1340204 is also accepted.
   - Exact 1340218 is required for the surgery items (s3_68, s3_70) because H7 device rows use 1340204 with procedure values.
5. **Devices.** Each device is an OBSERVATION with observation_concept_id 1340204 and, as value, the procedure that the vocabulary gives as "Maps to value" of "<device> in situ" (H7). DEVICE_EXPOSURE is not used (N1).
6. **Symptoms and signs.**
   - Symptoms are CONDITION_OCCURRENCE rows, or OBSERVATION rows for Observation-domain concepts, with the ED visit and at any date, since they are dated at onset (H1, P5, P6).
   - The categorical signs are CONDITION_OCCURRENCE rows with the ED visit (H5). Absent signs are normal findings or 4189457 rows, never matched.
   - Altered mental status is an OBSERVATION (H1).
   - Every non-site condition query excludes condition_status_concept_id 32890 (S1).
7. **Sepsis.** A CONDITION_OCCURRENCE in Sepsis (132797) plus descendants, with the ED visit and no site status (S2, S1). The OBSERVATION branch is dropped.
8. **Site of infection.** A CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1). This replaces the visit, date and resolved-status window. The concept sets are kept, with the s3_81, s3_88 and s3_90 adjustments for H4 and obstetric coverage.
9. **Scores.** MEASUREMENT only, using value_as_number (H6). Source-concept fallbacks are dropped because concepts are standard (V1).
10. **Microbiology.**
    - A blood culture is a MEASUREMENT with meas_event_field_concept_id 1147049 whose SPECIMEN (measurement_event_id = specimen_id) has specimen_concept_id 4001225 (M1, M6). It is positive when value_as_concept_id is 9191. Test concepts, dates and measurement_source_concept_id are not used.
    - The organism is the OBSERVATION with obs_event_field_concept_id 1147138 pointing to the culture. Its concept is observation_concept_id, or the source concept when that is 0 (M2, V1, E2).
    - The MDRO flag is the OBSERVATION with obs_event_field_concept_id 1147165 pointing to the organism, value 9191 (M3).
    - Phenotypes are MEASUREMENT rows of the exact LOINC "<antibiotic> [Susceptibility]" tests, with meas_event_field_concept_id 1147165 pointing to the organism and value 45878594 (M4).
    - Previous infections link the condition to the organism by FACT_RELATIONSHIP 19 to 27 with 44818768 (L1). Colonisations link the carrier and the organism by FACT_RELATIONSHIP 27-27 with 44818768/44818866 (L2).
    - The old generic link graph is removed.
11. **Previous antibiotics.** DRUG_EXPOSURE rows with a NULL visit, with no concept restriction, so concept 0 is allowed (D1, V3, V1).
12. **Standard versus source concepts.** Source concepts are read only where V1 leaves concept_id 0: organisms (isolates) and tenesmus (s3_24).
