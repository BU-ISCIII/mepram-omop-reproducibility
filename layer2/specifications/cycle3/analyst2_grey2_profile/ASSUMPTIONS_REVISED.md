# Revised global assumptions (these replace the parts of ASSUMPTIONS.md they mention; the rest is unchanged)

R1. Links (replaces the EPISODE part of the linking assumptions and the related compile caveat). Links between records are read only from event fields (`measurement_event_id` + `meas_event_field_concept_id`, `observation_event_id` + `obs_event_field_concept_id`) and from FACT_RELATIONSHIP. EPISODE and EPISODE_EVENT are not used. In ext04 there is one Disease Episode (32533, object 432250) per person, and it groups the whole ED episode, so it cannot say which culture an organism belongs to (E8).

R2. Microbiology chain (from ext02 and ext03):
- SPECIMEN 4001225 Blood ← culture MEASUREMENT (field 1147049; 3023368 bacteria, 3009171 fungus).
- Culture MEASUREMENT ← organism OBSERVATION (field 1147138; the organism is the observation_concept_id and has no value).
- Organism OBSERVATION ← MDRO flag OBSERVATION 37017134 with value 9191/9189 (field 1147165).
- Organism OBSERVATION ← susceptibility MEASUREMENTs (field 1147165; value 45878594 Resistant).
- Previous-infection conditions and colonisation observations reach their organism observation through FACT_RELATIONSHIP 44818768/44818866.
- A blood-culture isolate is a positive blood-culture measurement; isolate_id = measurement_id.
- Fungal isolates (3009171) are kept as isolates because item 95 = Yes. Their aetiology falls into "Other bacteria", the only residual category.

R3. Origin form by visit linkage (ext05; E10):
- ED-episode records carry the ED visit.
- Previous-infection conditions, previous-antibiotic drug exposures and colonisation observations carry no visit.
- The ED site of infection is the only condition with status 32890 Admission diagnosis (analysis 414: 3855, one per person).

R4. Risk-factor and comorbidity items are OBSERVATION 1340204 History of event with the item as value (E3).
- The device items 66–73 are procedure values: 4120120, 4324124, 4214115, 36715149, 4227418, 4188466, 4145884 and 37204303.
- The windowed items 60–65 use 1340218 (within 1 year) or 1340216 (within 1 month).
- Windowed rows read only window attributes no wider than the row's window, because the unwindowed attribute also carries item-30 transplants and the item-72 valve.
- Item 8 is stored as the finding 4010349.

R5. Negations use separate attributes, 40481925, 4166732 and 4189457 (Clinical finding absent). These are never matched, and the existing negation list still guards value and qualifier (E5).
