# ASSUMPTIONS_REVISED: global decisions changed by the ETL rules and the profile

The spec_start ASSUMPTIONS.md and RATIONALE*.md still apply to every unchanged file. The decisions below replace G1, G3, G4, G5, G6, G7 and G10 of spec_start wherever a revised file uses them. Profile references: `A<n>` = achilles_results.csv analysis_id n; `ext0k` = extension file.

## R1 Index visit and date
There is exactly one VISIT_OCCURRENCE per person, visit_concept_id 9203, and its start date is item 2 (P2; A200/A201: 3855 visits for 3855 persons). Revised files take index_date = that visit's start. Unchanged files keep spec_start's `ix` CTE, which picks the same visit.

## R2 ED episode versus history
Revised files decide this with the visit link (P5), not with date-based Rules E/H:
- everything recorded in the ED carries the ED visit;
- previous infections, colonisations and antibiotics have visit_occurrence_id NULL (L1, L2, D1).
- The only conditions with a condition status are the site-of-infection rows, status 32890 (S1; A414).

For unchanged files, Rule H in s3_60 already reduces to "drug rows with visit NULL", which is D1.

## R3 History items and negations
- Yes = an OBSERVATION whose observation_concept_id is in desc(1340204 History of event), with the item concept as value (H2). In this vocabulary, 1340216 (within 1 month) and 1340218 (within 1 year) both descend from 1340204, and 1340216 also descends from 1340218.
- "No" rows use the negation attributes: 40481925 and 4166732 for history, 4189457 for absent findings, 4168192 for procedures not done (H3; A822). None of them descends from 1340204, so a revised row never matches a negation row. No revised row matches on value_as_concept_id alone (H3).
- Items 60 and 61 share the value 8715 and differ only by attribute, so they use the exact concepts: 1340218 for item 60 and 1340216 for item 61 (P7; A822). Item 61 Yes is a subset of item 60 Yes: the No count 3858 = 1929 + 1929 fits only that case.
- A822 shows the item concept of every Yes/No comorbidity (value of the 40481925 rows); each item's Yes and No rows sum to 3855.
- Multi-level items (20, 25, 27) are found through H4: either a level concept that descends from the item concept, or an extra row with the item concept.

## R4 Microbiology chains
These replace G6 and G7.
- A blood culture is a culture MEASUREMENT whose measurement_event_id (field 1147049) points to a SPECIMEN in desc(4001225) (M1, M6; ext01, ext02).
- Item 95 = Yes is value 9191 (M1). Its organism is the OBSERVATION linked through 1147138 (M2). The MDRO flag is an OBSERVATION 37017134 with value 9191, linked through 1147165 to the organism row (M3). Phenotypes are LOINC susceptibility MEASUREMENTs with value 45878594, linked through 1147165 to the organism row (M4).
- One isolate per culture measurement, so V2 multi-target organisms cannot duplicate isolates.
- Previous infections link condition and organism through FACT_RELATIONSHIP 44818768; colonisations link carrier observation and organism the same way (L1, L2; ext03).
- 4259632 Organism is the placeholder for a record without organism (M2).
- An item 75 left empty is 4327875 with condition_source_value NULL (L1).

## R5 Site of infection
These replace G11. Item 45 is one CONDITION_OCCURRENCE per person with status 32890 (S1). ext05 shows 12 concepts with status 32890 whose counts sum to 3855:
- 4028389 lung (1);
- 4028062 abdomen (2);
- 3655135 biliary (3);
- 81902 urinary (4);
- 4028265 cardiovascular (5);
- 4029043 skin (6);
- 4028070 CNS (7);
- 4181811 vascular catheter (8);
- 4181583 upper respiratory (9);
- 4193176 musculoskeletal (10);
- 4193182 female genital (11);
- 432250 infectious disease (12, which also holds an empty site, per S1).

The unchanged site rows (s3_79, s3_80, s3_82 to s3_87, s3_89) already capture their concept: each lies inside their sets, and Rule E keeps only ED rows. I checked this against concept_ancestor_direct.

## R6 Vocabulary checks behind the revised files
I computed ancestor closures from vocabulary/concept_ancestor_direct.tsv.
- **Fever and temperature:** 437663 Fever descends from 4178904 Body temperature above reference range. spec_start s3_29 takes 4178904 exactly, so the symptom row is not absorbed.
- **Neoplasm concepts:**
  - 432851 descends from 443392.
  - 4246127 Malignant neoplasm of liver descends from 194984 and from 443392.
  - 138996, 139750 and 141232 descend from 4316083 Skin lesion.
- **Diabetes:** 442793 does not descend from 201820. Under H4 it carries an extra 201820 row, which A822 confirms: 1041 + 2814 = 3855.
- **Item 21 cancer codes:** ICD10CM C80 maps to 443392, C22 to 4246127, C79 to 36769180 and C78 to 35225597. So 432851 comes only from item 20 level 3.
- **Site concepts:**
  - 4193176 does not descend from 72410, 4262590 or 141663.
  - 4193182 descends from 4193988 but not from 4129391.
- **History-of family:** the chain is 1340216 → 1340220 → 1340222 → 1340226 → 1340218 → 1340224 → 1340225 → 1340219 → 1340204.
- **Organisms:**
  - 37017134 Multidrug-resistant bacteria descends from 4259632 Organism.
  - All Enterobacterales in the profile descend from 4166716: Enterobacter, Citrobacter, Proteus, Serratia, Morganella, Providencia, Salmonella and K. oxytoca. Klebsiella aerogenes 4267438 is also under it.
  - Aeromonas caviae 4018795 is not under 4166716.
- **LOINC tests (concept_id, code):**
  - 3009403 Ampicillin (18864-9);
  - 3004705 Oxacillin (18961-3);
  - 3027141 Cefotaxime (18886-2);
  - 3014271 Vancomycin (19000-9).

## R7 Residual risks
- **Signs:** H5 derives a missing categorical sign from fixed thresholds, so the instance may hold Yes values that are empty in the source. These rows cannot be told apart (G2).
- **Site Unknown:** an empty site is loaded as Unknown (S1), so s3_81 may exceed a source count that treats it as missing.
- **Neoplasia:** an item 21 code C80 maps to 443392 and would count as neoplasia in a patient whose item 20 is No. That would be inconsistent data, and it is rare.
- **Age:** item 4 is not loaded, so age is computed from the date of birth (P1). Unchanged.
