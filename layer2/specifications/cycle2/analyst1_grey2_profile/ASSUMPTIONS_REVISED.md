# Revised assumptions (cycle 2)

Only the assumptions the profile touches are restated here. Everything else in spec_start/ASSUMPTIONS.md and RATIONALE_1-4.md stands.

R1 - Site of infection (item 45). This replaces rule Y for the site rows. The ED site is the CONDITION_OCCURRENCE with condition_status_concept_id 32890 Admission diagnosis. It is also the only condition that EPISODE_EVENT (field 1147127) attaches to the Disease Episode (32533, object 432250, type 32809). There is exactly one per person (3855).
Site concepts and their rows:
- 81902 → s3_79
- 4028389 → s3_80
- 432250 → s3_81
- 4028062 → s3_82
- 3655135 → s3_83
- 4029043 → s3_84
- 4181811 → s3_85
- 4181583 → s3_86
- 4028265 → s3_87
- 4193176 → s3_88
- 4028070 → s3_89
- 4193182 → s3_90

The spec_start concept sets are kept. Checked in CONCEPT_ANCESTOR, they are mutually exclusive on these 12 concepts.

R2 - Previous infections (items 74-79) are infection conditions that are not the episode site. In this instance they have no visit and no status, and FACT_RELATIONSHIP links them to the organism OBSERVATION (44818768 / 44818866). Item 79 MDRO is OBSERVATION 37017134 (value 9191 Positive / 9189 Negative), which points to that organism through observation_event_id (field 1147165). s3_66 is unchanged because its two-hop branch follows exactly this chain (MDRO, then organism, then condition dated before index).

R3 - Colonisations (items 81-86). Each is an OBSERVATION 4280828 (no visit, no value). The colonising organism is a separate OBSERVATION linked by FACT_RELATIONSHIP 44818768, and the item 86 MDRO is attached to that organism. Item 81 is the carrier observation_date. s3_72 is unchanged.

R4 - Item 8 is OBSERVATION 4010349, recorded only for Yes.

R5 - Comorbidities and risk factors are recorded as answers:
- Yes answers are OBSERVATION 1340204 History of event, or 1340218 / 1340216 for the windowed risk factors, with the item concept as value.
- No answers are 40481925 (clinical findings) or 4166732 (procedures) with the item concept as value. No row query matches them.
- Item 21 cancer types and item 26 liver-disease types are separate 1340204 values. They must not be confused with item 20 or item 25 (s3_36, s3_43).

R6 - The microbiology chain is confirmed:
- Blood culture MEASUREMENT 3023368 or 3009171 links to SPECIMEN 4001225 through measurement_event_id (field 1147049).
- The organism OBSERVATION links to the culture through observation_event_id (field 1147138).
- MDRO and susceptibility measurements (value 45878594 Resistant) link to the organism through field 1147165.

cohort.sql, isolates.sql and phenotypes.sql are unchanged.

R7 - Antibiotics. ED empirical antibiotics carry the ED visit and are episode events. Previous antibiotics have no visit. drug_concept_id holds the RxNorm ingredient and drug_source_concept_id the ATC 5th-level concept. s3_60 is unchanged.

R8 - Scores are numeric MEASUREMENT values: Charlson 42538860 (3855 persons), qSOFA 1616732 (3855) and SOFA total 1616852 (3094). The SOFA component scores sit only under panel 1616328, which no query expands. charlson.sql, sofa.sql and s3_55 are unchanged.
