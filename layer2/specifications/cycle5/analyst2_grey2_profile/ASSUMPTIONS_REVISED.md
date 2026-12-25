# Revised global assumptions (profile revision)

These refine or replace assumptions A1, A3, A4, A7, A8 and A9 of spec_start/ASSUMPTIONS.md for the files listed in CHANGES.md. Every other spec_start assumption is unchanged. Profile references: AR = inputs_profile/achilles_results.csv with analysis_id; ext01 to ext06 = extension files.

## R1. ED visit and index date (A1/K4 confirmed, not changed)
AR 200/201: 3855 persons and 3855 visit records, all 9203 Emergency Room Visit. AR 226: clinical records are linked to 9203 or to no visit. K4 therefore gives one visit per person and its fallbacks never apply. cohort.sql keeps it, and the revised queries use the same ordering rule.

## R2. ED episode versus previous forms (replaces the date arm of A1 for conditions and drugs)
ext05 shows a clean split. The 12 ED-site concepts (item 45) are visit-linked with condition_status 32890 Admission diagnosis, and they sum to 3855, one per person (AR 414: 32890 = 3855 records). Previous-infection conditions (item 75) have no visit and no status. Empirical antibiotics (item 92) are visit-linked, and previous antibiotics (item 89) are not (ext05 drug_exposure TRUE/FALSE; the ext04 episode drug counts equal the TRUE counts). Under E10, the presenting episode is read from visit_occurrence_id and condition_status_concept_id, not from dates. This applies to s3_60, s3_61, s3_66 and s3_79 to s3_90. Each site row now uses the site's exact concept with status 32890: with that status no other concept occurs, and exact matching avoids the cross-site overlaps that the descendant sets needed subtractions for.

## R3. Negation attributes (extends A3.4, A4, K2, K3)
AR 822 shows two negation attributes that spec_start did not list:
- 4189457 Clinical finding absent, with values 436222 (3158) and 437390 (2417);
- 4166732 No history of procedure, with 13 procedure values (e.g. 4214115 3340, 36715149 3527, 8715 3858).

Vocabulary: 4189457 is the parent of 40481925, and its own parent is 4187630. 4166732's parent is 4168192 Procedure not done (AR 822: 4168192 + 3655896 3308). Neither is under 1340204, 40481925, 4030249 or 4032324. Rows that spec_start accepted "under any attribute except the negations" therefore counted "No" answers. Revised rule: the descendants of 4189457, 4168192, 4030249 and 4032324 are negation attributes. In the rewritten history items, a value is read as asserted only under a positive history attribute (descendants of 1340204, which include the 1-year and 1-month windows 1340218 and 1340216) (E3, E5).

## R4. History items (refines A3.3 for items 20, 25, 29 and 62 to 73)
AR 822: each Yes/No item is one attribute + value pair. Yes is 1340204 (or 1340218 for items 60, 62, 63 and 64; 1340216 for items 61 and 65). No is 40481925 (findings) or 4166732 (procedures) with the same value. Yes + No = 3855 for every item checked (for example 4214115: 515 + 3340; 37204304: 278 + 3577; 4242843: 948 + 2907).

Other items share the History-of-event attribute with values that fall inside broader sets:
- item 21 cancer types sit under 443392;
- item 26 liver disease types sit under 194984;
- item 30 causes: 4239314 sits under 433740, and 4208341 and 4120445 sit under 37204304.

Where a spec_start set absorbed these, it is narrowed to the item's own value (s3_35, s3_36, s3_43, s3_68). s3_36 and s3_43 also drop persons with an explicit "No history" of the item's own value. For 194984, the profile shows 3893 Yes+No rows for 3855 persons, so conflicting pairs are possible (E5). Descendants are kept for the other items, because no other value in the profile sits under 4214115, 36715149, 4145884, 4120120, 4324124, 4227418, 4188466 or 4242843 (vocabulary check). 4227418 and 4214115 do sit under 37204303 (item 73), which is why s3_64 keeps spec_start's exact 37204303.

## R5. Microbiology structure (replaces the representation in A7 and A8)
ext02, ext04, AR 822 and AR 1822 show this structure:
- **Culture:** a MEASUREMENT valued 9191 Positive or 9189 Negative, linked by measurement_event_id to a SPECIMEN (field 1147049). Blood cultures are 3023368, and 3009171 for fungi, on specimen 4001225 (ext01: 4008 = [masked] + <10). Urine cultures are 3026008. Previous forms and other ED cultures use 3002619, 3028433, 3000494 and 3024461 on specimen 4048506.
- **Organism:** an OBSERVATION whose observation_concept_id is the organism, with no value. Its observation_event_id points to the culture measurement (field 1147138).
- **MDRO flag (items 79, 86, 98, 105):** an OBSERVATION 37017134 valued 9191/9189, pointing to the organism observation (field 1147165). Every organism has one (e.g. E. coli 1032 + 1098 = 2130).
- **Resistance phenotype (items 80, 87, 99, 106):** a susceptibility MEASUREMENT valued 45878594 Resistant, pointing to the organism observation (field 1147165).

Isolates and phenotypes follow from this:
- An isolate is an organism observation (descendants of 4259632 without the MDRO concepts, or concept 0) linked to a positive blood culture: isolate_id = 'O' || observation_id. A positive culture with no linked organism is an isolate with organism 0: isolate_id = 'M' || measurement_id.
- mdro is the item-98 flag only. The spec_start phenotype fallback is dropped (E11).
- No date or episode guard is used: ext05 shows all 4008 blood-culture measurements are visit-linked, and BC+ counts a culture "whatever its date". cohort.sql's BC+ logic (positive blood-context measurement, visit-linked) selects the same measurements, so it is kept.

## R6. Previous infection and colonisation forms (A7/A8 for s3_61, s3_66, s3_69 and s3_72)
ext03: FACT_RELATIONSHIP rows with 44818768 Has causative agent / 44818866 Causative agent of link two kinds of record to organism observations (domain 27):
- previous-infection conditions (domain 19);
- carrier observations 4280828 (domain 27), which have no value and no visit (AR 822, ext05).

The MDRO flag of a previous record is read as in R5. Record dates are taken as condition_start_date (item 74) and the carrier observation_date (item 81). No link is rebuilt from dates (E8).

## R7. Item 8
Read directly as OBSERVATION 4010349 Age more than 65 years (AR 800: 2457 persons). The instance holds no recorded age concept (AR 801/1801), so age.sql still computes age from PERSON.

## R8. CDM field concepts
The rewritten queries use field concept ids instead of names: specimen.specimen_id 1147049/1147822, measurement.measurement_id 1147138/1147729, observation.observation_id 1147165/1147762. ext02 uses the first id of each pair, and concept.tsv lists two ids for each field.

## R9. Checked against the profile and kept
- **cohort.sql:** sepsis = condition 132797 (1899 persons). The "No" answer leaves no row, and septic shock 196236 (377) is separate.
- **age.sql, charlson.sql (42538860, 3855), sofa.sql (1616852, 3094) and qSOFA s3_54 to s3_57 (1616732, 3855, values 0 to 3, AR 1815).**
- **Symptoms:** one visit-linked condition concept each, plus observation 4012368 and the Tenesmus source concept 4149860 (65).
- **Signs s3_26, s3_28, s3_29, s3_30 and s3_32:** the "No" answers are separate normal-finding concepts (4297303, 4065875, 4337838, 4049362). The vocabulary check confirms none of them sits under the sign sets. Flag rows exist, so the numeric fallback never fires. 437663 Fever, the symptom, is a child of 4178904 and is not in the s3_29 set.
- **Comorbidities other than s3_35, s3_36 and s3_43:** Yes + No = 3855 each, with no foreign values under their sets. CVA 381316 is under 381591.
- **s3_59, s3_62, s3_64, s3_65, s3_70 and s3_71:** their accepted attribute + value pairs are exactly 1340218+8715, 1340216+8715, 1340204+37204303, 1340216+4004517, 1340218+4301351 and 1340218+4138933. In s3_70, 4208341 and 4145884 are removed through 4027403, and 4188466 explicitly. The only procedure in the instance, 3655896, is not in the s3_65 or s3_70 sets.
