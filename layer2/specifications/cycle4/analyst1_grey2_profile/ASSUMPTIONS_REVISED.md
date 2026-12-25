# ASSUMPTIONS_REVISED: global decisions changed by the aggregated profile

References: A n = achilles_results.csv analysis n; D n = achilles_results_dist.csv analysis n; X1 to X6 = the extension files ext01 to ext06. Decisions G1, G2, G4, G6, G7, G8, G12 and G13 of spec_start/ASSUMPTIONS.md stand as written. G3, G5, G9, G10 and G11 are amended as below for the rows listed.

## P0 What the profile shows (basis of every change)
- **Visits.** 3,855 persons (A 1), each with one Emergency Room Visit (A 200/201; D 203). The first observation period is about 365 days long and ends at that visit (D 105; age at visit in D 206 is one year above age at period start in D 103). The `ix` CTE therefore always finds the ED visit, and index_date is its start date (G1 unchanged).
- **Symptoms, signs, sepsis, septic shock and site of infection.** All are CONDITION_OCCURRENCE linked to the ED visit (X5 with_visit TRUE). The exceptions are pollakiuria (OBSERVATION 4012368), tenesmus (condition_concept_id 0 with source 4149860; A 425, A 1900) and altered mental status (OBSERVATION 436222 with value 436222).
- **"No" answers to signs.** These are normal-finding conditions (4049362, 4065875, 4337838, 4297303) or 4189457 Clinical finding absent with the finding as value (A 822: 437390 and 436222). Every sign item sums to 3,855 persons. None of these concepts is in a sign set, so the sign rows are unchanged.
- **Comorbidities and Yes/No risk factors.** These are OBSERVATION with an attribute and the item concept as value (A 822):
  - 1340204 History of event: comorbidities, items 66 to 73, item-30 causes, item-21 cancer types and item-26 liver-disease types;
  - 1340218 History of event within 1 year: items 60, 62, 63 and 64;
  - 1340216 History of event within 1 month: items 61 and 65.
- **"No" answers to those items.** These are 40481925 No history of clinical finding in subject or 4166732 No history of procedure, with the same value. Neither attribute is accepted by any query.
- **Cultures (ED, previous infections and colonisations).** The pattern is (X1, X2, A 1822):
  - a culture test MEASUREMENT with value Positive or Negative, linked to SPECIMEN through event field 1147049;
  - the organism as OBSERVATION, linked to the culture through 1147138;
  - the MDR flag as OBSERVATION 37017134, with value 9191 or 9189, linked to the organism through 1147165;
  - resistance as LOINC "[Susceptibility]" MEASUREMENT with value 45878594 Resistant, linked to the organism through 1147165.

  The blood cultures are 3023368 and 3009171, linked to 4001225 Blood specimen. This confirms G6 and G7, so cohort.sql, isolates.sql and phenotypes.sql are unchanged. Checked risk, no change: 37017134 is a descendant of 4259632 Organism, so the MDR observation enters `orgrow`. It is two hops from the culture, though, so it never becomes an isolate, and the T3 check still sees the organism one hop away.
- **Scores.** Charlson 42538860, SOFA 1616852 and qSOFA 1616732 are MEASUREMENT value_as_number (A 1800; D 1815: qSOFA 0 to 3 for 3,855 persons, SOFA for 3,094, Charlson for 3,855). G8 is unchanged.
- **Age.** No recorded-age concept occurs (A 800/1800), so age.sql uses its birth-date branch. G9's first bullet is unchanged.

## R1 Site of infection (replaces G5 Rule E and G11 for s3_79 to s3_90)
- Item 45 is one CONDITION_OCCURRENCE per patient with condition_status_concept_id 32890 Admission diagnosis, linked to the ED visit (A 414: 3,855 records; X5: 12 concepts summing to 3,855). X4 places these records in the ED infection episode.
- A site record is a condition with the site concept that is linked to the ED visit or carries status 32890 (E10). The date condition is dropped: the visit link already identifies the episode, and the date condition could only lose sites dated at symptom onset.
- Concept sets are the concept the ETL uses for each value, with its descendants:
  - 1 Pulmonary: 4028389
  - 2 Intra-abdominal: 4028062, minus desc(3655135, 81902)
  - 3 Biliary: 3655135
  - 4 Urinary: 81902
  - 5 Cardiovascular: 4028265
  - 6 Skin and soft tissue: 4029043
  - 7 CNS: 4028070
  - 8 Venous catheter: 4181811
  - 9 ENT: 4181583
  - 10 Osteoarticular: 4193176
  - 11 Obstetrics-gynaecological: 4193182
  - 12 Unknown: 432250, exact
- The only nesting among these 12 is 3655135 under 4028062 (and all of them under 432250). The "no named site" residual for Unknown is dropped.

## R2 Previous infections (replaces G5 Rule H for s3_61 and s3_66)
- A previous infection (item 75 filled in) is a CONDITION_OCCURRENCE that is not linked to the ED visit, does not have status 32890, and has a concept in desc of the item-75 concepts in X5/X6:
  - 4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811, 4193176, 4028265, 4193988, 4028070, 4327875, 4328373.
- The date branch of Rule H is dropped, because the visit link separates history from the ED site.
- s3_66 also requires condition_start_date < index_date. The MDR flag must be linked to the infection within two hops: condition, then FACT_RELATIONSHIP Has causative agent (X3), then the organism observation, then the 37017134 observation (X2). The unlinked fallback is dropped (E8).

## R3 Time windows of items 60 to 65 (replaces G10, first two bullets)
- The window is encoded in the attribute concept (A 822):
  - items 60, 62, 63 and 64: 1340218 History of event within 1 year;
  - items 61 and 65: 1340216 History of event within 1 month.
- Each row is the attribute with its exact item value: 8715 (items 60 and 61), 4138933 (62), 4301351 (63), 37204304 (64) and 4004517 (65). Qualifiers, dates and record counts are no longer used.

## R4 Colonisation (amends G10, colonisation bullet)
- A colonisation record is OBSERVATION 4280828 Carrier of infectious organism (A 822: 344 records, no value; X5: not linked to a visit).
- s3_69 (item 85 filled in) requires a link from the carrier record to an organism record. In this instance that link is FACT_RELATIONSHIP 27<->27 Has causative agent (X3). The MDR-flag concepts 37017134 and 45770553 are not organisms for this purpose (E3).
- s3_72 still uses the carrier record date only and is unchanged.

## R5 Attribute-value branches in symptom rows (amends G3)
- In this instance, 1340204 History of event carries item-21 cancer types (A 822). 4316083 Skin lesion and 4077967 Lesion of mucosa have thousands of neoplasm descendants.
- For s3_19 and s3_23, the attribute-value branch is removed, and the symptom is read only from CONDITION_OCCURRENCE and OBSERVATION with the concept (X5/X6).
- For s3_43, desc(438112) is removed from the liver-disease set, because 4246127 Malignant neoplasm of liver occurs as a 1340204 value.
- The other symptom and comorbidity sets were checked against every value in A 822 and need no change.

## R6 Over 65 (replaces G9, second bullet)
- Item 8 is OBSERVATION 4010349 with no value and has no negated form (A 822/823). s3_06 is that record alone; the age fallback is dropped (E5, E11).
