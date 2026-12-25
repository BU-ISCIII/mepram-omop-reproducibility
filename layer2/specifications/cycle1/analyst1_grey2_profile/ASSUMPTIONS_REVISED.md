# ASSUMPTIONS, revision 3 (supersedes only the parts listed here of spec_start/ASSUMPTIONS.md, revision 2)

New material: inputs_profile/ (Achilles results and extension files ext01 to ext06). G1, G3, G6, G9, G10 (mapping), G12, G13 and G15 are unchanged and were checked against the profile.

## P. What the profile establishes
- P1 Population and time: 3855 persons (achilles 1); one 9203 Emergency Room Visit each (achilles 200, 201); one observation period of 365-366 days ending in the month of the ED visit (achilles 105, 111, 112 against 202). G1 returns the ED visit date for every person.
- P2 Site of infection (item 45): 3855 condition records carry condition_status_concept_id 32890 Admission diagnosis, one per person (achilles 414, 416). In ext05 each site concept recorded with the visit carries 32890. The same infection concepts without visit and without status, plus 4220328, 4311853, 4175297, 4327875, 4328373 and 4193988, are the previous infections (item 75). Site concepts in use: 81902 (s3_79), 4028389 (s3_80), 432250 (s3_81), 4028062 (s3_82), 3655135 (s3_83), 4029043 (s3_84), 4181811 (s3_85), 4181583 (s3_86), 4028265 (s3_87), 4193176 (s3_88), 4028070 (s3_89), 4193182 (s3_90). Their counts with 32890 add up to 3855, and each falls in exactly one site concept set (vocabulary check below).
- P3 EPISODE: one Disease Episode (32533, object 432250) per patient groups only index-episode records: ED specimens and cultures, their organisms, MDRO flags and susceptibilities, the site condition and the empirical drugs (ext04). Previous infections, colonisations and previous antibiotics are outside it.
- P4 Comorbidities (items 10 to 27, 29, 30): OBSERVATION 1340204 History of event with the condition as value. "No" is 40481925 No history of clinical finding in subject with the same value, and each Yes + No pair adds up to 3855 (achilles 822). Item 20 = 443392 (non-metastatic) or 432851 (metastatic). The other neoplasm values are item 21 cancer types, and the item 30 causes are separate values (4208341, 4120445, 320073, 45768802, 4180039, 4273629, 1242725, 4239314).
- P5 Risk factors (items 60 to 73): 1340218 History of event within 1 year with value 8715 (item 60), 4138933 (62), 4301351 (63) or 37204304 (64); 1340216 History of event within 1 month with value 8715 (item 61) or 4004517 (65); 1340204 with value 4120120 (66), 4324124 (67), 4214115 (68), 36715149 (69), 4227418 (70), 4188466 (71), 4145884 (72) or 37204303 (73). "No" is 4166732 No history of procedure with the same value (achilles 822). PROCEDURE_OCCURRENCE holds only 3655896 Vasopressor therapy (achilles 600, 601) and DEVICE_EXPOSURE has no profiled records.
- P6 Microbiology: culture MEASUREMENT (value 9191/9189) -> SPECIMEN by 1147049 (ext01, ext02); organism OBSERVATION (concept = organism) -> culture by 1147138; MDRO OBSERVATION 37017134 (value 9191/9189) -> organism by 1147165; susceptibility MEASUREMENT (value 45878594 Resistant) -> organism by 1147165 (ext02). Previous infection condition <-> organism and carrier observation 4280828 <-> organism are linked through FACT_RELATIONSHIP, "Has causative agent" (ext03). Blood cultures are 3023368 ([masked] records) and 3009171 (<10 records), all with the ED visit (ext05).
- P7 Drugs: anti-infective ingredients (ATC J as source); empirical drugs (item 92) carry the ED visit and are in the episode, previous antibiotics (item 89) have no visit (ext05, ext04, achilles 226).
- P8 Symptoms and signs: CONDITION_OCCURRENCE with the ED visit; 4012368 (pollakiuria) and 436222 (altered mental status) in OBSERVATION; tenesmus is condition_concept_id 0 with source 4149860 (achilles 425). The negative forms are "normal" findings (4297303, 4049362, 4065875, 4337838) or 4189457 Clinical finding absent with the finding as value. The unchanged sign and symptom queries read them correctly. Item 8 is OBSERVATION 4010349.

## Revised global decisions
- G2 (revised). The site of infection of the ED episode is the condition with status 32890 (P2). A previous infection is an infection-set condition without status 32890 (P2). An empirical antibiotic is a drug record with a visit, and a previous antibiotic is one without a visit (P7). The date rule of revision 2 is kept only for blood cultures, where every record carries the ED visit (P6).
- G4 (revised). Risk-factor rows read the history attribute that carries their time window (P5). The procedure and device branches kept in the unchanged device rows return nothing and add no false positive (P5). Item 8 is read from 4010349 (P8).
- G5 (addition). 4166732 No history of procedure and 4168192 Procedure not done are negated attributes (achilles 822). They are never part of a concept set or attribute list, and isolates.sql ignores them when it reads an MDRO value.
- G7 (revised). The blood-specific culture concepts also include 3009171 Fungus identified in Blood by Culture (P6).
- G8 (revised). The organism set is desc 4259632 minus desc 37017134, 45770553 and 37018321, because the MDRO flag is a separate observation whose concept is itself under 4259632 (P6).
- G11 (revised). The windows of items 60 to 65 are carried by the attribute (1340218 within 1 year, 1340216 within 1 month), and their dates are not re-checked. The date conditions of s3_60, s3_66 and s3_72 are unchanged.
- G14 (revised for s3_06 only). Over 65 is the item 8 record (4010349); age.sql is unchanged.

## Vocabulary checks added (concept_ancestor_direct.tsv walked upwards, read-only)
- 3009171 is under none of 4107893, 3023368, 3005745, 3006673, 3002619, 3024461, 3013867, 3042936, 4189544, 4016945.
- 37017134 Multidrug-resistant bacteria is under 4259632 Organism.
- 4246127 Malignant neoplasm of liver is under 194984 and 438112. 443392 and 432851 are under 438112 and not under the haematological ancestors. 437233 Multiple myeloma is under them.
- 4208341 and 4120445 are under 37204304. 4145884 is under 37204304, 4301351 and 4145119. 4004517 is under 4301351. 37204304, 8715 and 4138933 are not under 4301351.
- Unchanged rows confirmed:
  - 4077967 Lesion of mucosa is under 4318379 (s3_23).
  - 381316 Cerebrovascular accident is under 381591 (s3_40).
  - 319835 is under 316139 (s3_38).
  - 4029043 is under 4320030 and 201093, and not under 4316083 (s3_84, s3_19).
  - 4193176 is not under 4320030 or 201093 (s3_88).
  - Every previous-infection concept is under 432250, or is 4328373 itself (s3_61).
  - 196236 is not under 132797.
  - 442793 is not under 201820, but 201820 is recorded for every diabetic: 1041 + 2814 = 3855 (s3_34).
  - The Enterobacterales organisms in use are under 4166716.
  - Each of the 12 susceptibility tests is a direct child of its G10 hierarchy concept.
  - 4297303, 4049362, 4065875 and 4337838 are outside the sign concept sets.
