# ASSUMPTIONS revised with the aggregated profile

This file amends ASSUMPTIONS.md. Global decisions not listed here are unchanged.

- **G2 (confirmed).** The instance has one 9203 ER visit and one observation period per person (achilles 200/201, 108/113). The period ends at the visit (achilles 111/112, 220), so the index is the visit start.
- **G3 / G10 (simplified).** Blood-culture isolates follow the explicit event-field chain shown by ext02:
  - organism OBSERVATION to culture MEASUREMENT (1147138);
  - culture to SPECIMEN (1147049);
  - 37017134 MDRO flag to organism (1147165);
  - susceptibility MEASUREMENT to organism (1147165).

  isolates.sql, phenotypes.sql, cohort.sql and s3_66 no longer search the link graph over several hops (E8). Item 95 is the value of the blood-culture test (achilles 1822).
- **G4 (extended).** History is 1340204 History of event, plus its window-specific descendants 1340218 (within 1 year) and 1340216 (within 1 month), which spec_start matched only by exact id. Negations are explicit:
  - 40481925 for findings and 4166732 for procedures;
  - 4189457 for signs stored as observations.

  Item 8 has no negative row, so the absence of 4010349 is "No".
- **G6 (E10).** Visit-linked records are the ED episode; EPISODE_EVENT membership is identical (ext04, ext05). Records without a visit are history: previous antibiotics, previous infections, carriers.
- **G7.** For items 60-65 the window is carried by the attribute (1340218 or 1340216). Date heuristics and visit branches are dropped, since there are no inpatient or ICU visits.
- **G11 (fallbacks removed, E7).** Dropped: the age fallback (s3_06), the body-temperature fallback (s3_29, s3_32) and the phenotype-implies-MDRO derivation (isolates.sql). Each of these items is recorded explicitly for every person or organism.
- **Site map (G9).** Exact 4193176 Musculoskeletal infective disorder is Osteoarticular (ext05: admission diagnosis 32890).
