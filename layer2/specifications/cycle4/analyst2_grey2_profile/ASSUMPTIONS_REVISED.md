# ASSUMPTIONS_REVISED.md: changes to spec_start/ASSUMPTIONS.md after the aggregated profile

G1, G2, G4, G9 and G10 are unchanged.

## G3. Where an answer is searched (revised)
The profile fixes each representation:
- Yes/No history items: attribute 1340204 / 1340216 / 1340218 plus the item concept as the value for Yes, and 40481925 or 4166732 plus the same value for No. Each Yes/No pair sums to 3,855 (822).
- Categorical signs: condition concepts with a visit (ext05).
- Item 8: observation 4010349.

When a broader set would also capture a neighbouring field, the query reads only that representation. The neighbouring fields are item 30 (cause), item 21 (cancer type), item 26 (liver type), the 1340216 vs 1340218 time windows, and 37204303/37204304. This applies to s3_06, s3_29, s3_32, s3_35, s3_36, s3_43, s3_59, s3_64 and s3_67.

## G5. Time windows and episode vs history (revised, E10)
- **Sites of infection (item 45):** condition_status_concept_id 32890 (Admission diagnosis), with no date window. 32890 occurs exactly once per patient (414: 3,855). The same concepts recur as previous infections without a visit (ext05).
- **Previous infections (s3_61):** conditions with no visit_occurrence_id and not 32890, with no date window. The 2,346 visit-less conditions are exactly the item-75 records (ext05, 226). s3_66 keeps "strictly before index_date".
- **Previous antibiotics (s3_60):** DRUG_EXPOSURE with no visit_occurrence_id, start date ≤ index + 365. ED empirical antibiotics carry the visit.
- **Hospital admission:** s3_59 uses attribute 1340218 only. s3_62 is unchanged (1340216).
- **Blood cultures:** no date limit ("whatever its date").
- **s3_72:** unchanged.

## G6. Separating items (additions)
- 37204304 Implantation procedure occurs only under 1340218 and belongs to s3_68 (item 64). s3_64 (item 73) is 37204303 exact, because 4214115 (item 68) and 4227418 (item 70) are its descendants.
- s3_88 adds desc(4193176); s3_84 excludes it.
- Neoplasia uses desc(443392), so carcinoma in situ is not counted. Liver disease excludes desc(438112).
- Immunosuppression is desc(4242843) only.

## G7. Microbiology (revised, E8, E9)
- **Blood-culture record:** a MEASUREMENT with meas_event_field_concept_id 1147049 whose measurement_event_id is a SPECIMEN of desc(4001225). Any test concept qualifies (3023368 bacterial, 3009171 fungal).
- **Positive:** value in the positive set (the profile shows 9191).
- **BC+:** at least one positive record. **Isolate:** each positive record, isolate_id 'M' || measurement_id.
- **Organism:** observation_concept_id of the OBSERVATION with obs_event_field_concept_id 1147138 pointing to the record, in desc(4259632) minus the MDR concepts (37017134 is itself a descendant of Organism).
- **mdro:** an MDR observation with a positive value whose obs_event_field_concept_id 1147165 points to the organism observation (or 1147138 to the record).
- **Phenotypes:** susceptibility MEASUREMENTs with value Resistant whose meas_event_field_concept_id 1147165 points to the organism observation.
- Bacteraemia-condition fallbacks and value-as-organism readings are dropped.

## G8. Links (clarified)
Links are still FACT_RELATIONSHIP or event fields only. The microbiology files now follow the exact chain shown in ext02: specimen ← culture ← organism ← (MDR flag, susceptibility tests). The generic one-hop and specimen-sharing neighbourhood is no longer used. Colonisation (s3_69) uses the carrier–organism FACT_RELATIONSHIP (ext03).
