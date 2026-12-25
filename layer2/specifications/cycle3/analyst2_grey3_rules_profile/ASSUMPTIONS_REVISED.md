# Revised global assumptions (revision with the ETL basic rules and the instance profile)

This file amends spec_start/ASSUMPTIONS.md (G1-G16). Sections not mentioned keep their text and still govern the unchanged files. Rule IDs refer to inputs_rules/ETL_basic_rules.md; AR n = achilles_results.csv analysis n; ext01-ext06 = extension files of inputs_profile/.

## R1 Index date and ED visit (amends G2)
P2: one VISIT_OCCURRENCE 9203 per person, visit_start_date = item 2. AR 200/201: 3855 persons and 3855 records of 9203. The spec_start index logic selects exactly this visit; the observation-period fallback is never reached (P3 would make it wrong, index - 365, but every person has the visit).

## R2 Episode membership (replaces G3)
The ED episode is no longer rebuilt from dates or from EPISODE_EVENT:
- previous infections, colonisations and antibiotic treatments are the rows with visit_occurrence_id NULL (P5, L1, L2, D1; ext05 shows every no-visit condition is an item-75 syndrome and every ED finding carries the visit);
- the site of infection is the only condition with a status, 32890 Admission diagnosis (S1; AR 414);
- the ED microbiology chains are followed through their event fields (M1-M6).
No changed file reads EPISODE_EVENT any longer (G16 no longer applies).

## R3 History items and negations (amends G6, G7)
H2: Yes = OBSERVATION with 1340204 History of event or a time-qualified child in observation_concept_id and the item concept in value_as_concept_id. H3: No = 40481925, 4166732, 4189457 or 4168192 in observation_concept_id with the item concept as value; none of them descends from 1340204 (direct parents: 4189457 and 4168192), so a query that requires a History-of attribute never counts a negation.
AR 822 gives Yes + No = 3855 for every Yes/No item, which identifies each item's concept and attribute:
- comorbidities, all under 1340204: 4329847 (item 10), 319835 (11), 321052 (12), 381316 (13), 4182210 (14), 255573 (15), 4027663 (16), 255334 (17), 374022 (18), 46271022 (19), 432571 (22), 317510 (23), 4267414 (24), 201820 (27; level 2 also 442793, which does not descend from 201820, so H4 adds the 201820 row), 4242843 (29);
- item 20: 443392 (level 2) and 432851 (level 3); item 25: 194984 (its 307 rows include item-26 codes that map to 194984; 3586 No rows);
- items 60/61: 1340218 x 8715 (1926) and 1340216 x 8715 (869); 3858 No rows = 1929 (item 60) + 1929 (item 61), consistent with the H3 exception;
- items 62-65: 1340218 x 4138933, 1340218 x 4301351, 1340218 x 37204304, 1340216 x 4004517;
- items 66-73 (H7): 1340204 x 4120120, 4324124, 4214115, 36715149, 4227418, 4188466, 4145884, 37204303.

The same attribute 1340204 also carries item 21 (cancer type), item 26 (liver disease type) and item 30 (cause of immunosuppression: 4273629, 45768802, 4208341, 4120445, 320073, 4180039, 1242725, 4239314). Where descendants of an item concept include answers of another item, the row keeps only its own item's concepts (s3_35, s3_36, s3_45, s3_46) or restricts the attribute to the item's window (s3_65, s3_68, s3_70). The device rows require 1340204 exactly (H7).

## R4 ED findings (amends G5, G14)
H1, H5, S2: symptoms, sign categories, sepsis and the site are CONDITION_OCCURRENCE rows; the Observation-domain findings are OBSERVATION rows (436222 altered mental status, 4012368 increased frequency of urination). Measured vital signs carry only value_as_number (AR 1822: no value_as_concept_id), so the sign rows no longer read MEASUREMENT.

## R5 Derived and imputed values (new)
G2: type concepts do not flag derived values. G4: source values hold the raw eCRF content (the answer code) or the variable name, and empty ones are NULL. L1 states this explicitly for an imputed item (empty syndrome -> 4327875 with condition_source_value NULL). AR 1900 shows answer codes are stored (condition_source_value '7' for tenesmus).

Rows defined on a recorded item therefore exclude records with a NULL source value where the rules say the ETL fills the item:
- H5: sign categories derived from the measured value (s3_26 to s3_30, s3_32);
- S1: empty site loaded as Unknown (s3_81);
- L1: empty syndrome (s3_61, restricted to 4327875 as L1 states).

Under G4 a recorded answer always has a non-null source value, so the filter cannot remove a recorded Yes. Residual risk: if the ETL writes a non-null value (for example the variable name) in derived rows, the filter has no effect and those rows stay counted (E11).

## R6 Microbiology (replaces G10, G11)
**Blood culture.** M1, M6: a MEASUREMENT with meas_event_field_concept_id 1147049 whose measurement_event_id is a SPECIMEN with specimen_concept_id 4001225. ext01: 4008 blood specimens; ext02: tests 3023368 ([masked]) and 3009171 (<10), 4008 in total. Positive (item 95 Yes) = value_as_concept_id 9191.

**Isolate.** A positive blood-culture measurement (M2: one organism per record; polymicrobial cultures arrive as several records). isolate_id = measurement_id.

**Organism.** The OBSERVATION with obs_event_field_concept_id 1147138 and observation_event_id = the culture (M2; 4259632 when the record has no organism). V2 may give several rows; one is chosen deterministically, preferring a named species, then Enterobacterales, then any other concept, and taking 4259632 or 0 last.

**MDRO.** An OBSERVATION 37017134 with value 9191, linked by 1147165 to the organism observation (M3; AR 822).

**Phenotypes.** A MEASUREMENT "[Susceptibility]" with value 45878594, linked by 1147165 to the organism observation, mapped by explicit concept_id (M4; AR 1800/1822 show exactly 12 such tests).

No date guards, no shared-specimen hops and no episode links are used (E8, E9).

## R7 Previous infections, colonisations and antibiotics (replaces G15 and the repeatable-form part of G8)
D1, D2, P5: previous antibiotics are the DRUG_EXPOSURE rows with visit NULL; empirical ED antibiotics carry the ED visit (ext05 splits every ingredient by visit). L1: previous infection = CONDITION_OCCURRENCE with visit NULL, FACT_RELATIONSHIP 19 -> 27 (44818768) to its organism observation. L2: previous colonisation = OBSERVATION desc(4280828) with visit NULL, FACT_RELATIONSHIP 27 -> 27 (44818768) to its organism observation. Item 85 "filled in" = an organism concept other than the placeholder 4259632 (M2). The rows.csv windows are kept: s3_60 start <= index + 365; s3_61 and s3_69 none; s3_66 date < index; s3_72 [index - 365, index].

## R8 Site of infection (replaces the site parts of G3 and G4)
S1: one CONDITION_OCCURRENCE per person with condition_status_concept_id 32890. Item 45 -> concept (ext05, 32890 rows, 3855 in total):
- 1 4028389; 2 4028062; 3 3655135; 4 81902; 5 4028265; 6 4029043;
- 7 4028070; 8 4181811; 9 4181583; 10 4193176; 11 4193182; 12 432250.

Rows 1-11 take the descendants of their concept, assigned to the nearest root (3655135 lies under 4028062 and stays Biliary). Unknown is 432250 itself, because every site concept descends from it.

## R9 Unchanged files, checked against the new material
- **age.sql:** P1 and N1 (item 4 not loaded; age from the date of birth); AR 800/1800 hold no age concept, so the query computes completed years from birth_datetime.
- **s3_06:** P1 (item 8 Yes exactly when age >= 66; AR 800 4010349: 2457 persons). **s3_07:** P1, AR 2.
- **Scores:** charlson.sql (42538860, 3855 persons, first priority); sofa.sql (1616852, 3094 persons, second priority, no 36684937 present); s3_54 to s3_57 (1616732, 3855 persons).
- **Symptoms s3_09 to s3_24 (H1):** AR 400 concepts 437663, 312437, 254761, 200219, 441408, 197684, 196523, 4012551, 77074, 31967, 4316083, 378253, 4182327 and 4077967 (under root 4318379), each nearest to its own root. 4012368 is in OBSERVATION (AR 800). Tenesmus is concept 0 with source concept 4149860 (AR 425, 1900), read by s3_24. PUO 4328373 (previous infections) is excluded from s3_09.
- **s3_31:** 436222 in OBSERVATION; absence is 4189457.
- **Comorbidities s3_34, s3_37 to s3_44, s3_47 to s3_50:** the AR 822 values are their roots or descendants (319835 under 316139, 381316 under 381591). The 438112 exclusion keeps item-21 liver cancer 4246127 out of s3_43.
- **Admissions and colonisation:** s3_59, s3_62 and s3_71 accept 1340218 or 1340216 with 8715 or 4138933; s3_72 uses the L2 carrier date.
- **Dialysis and VP shunt:** s3_74, s3_75 and s3_77 accept the H7 values 4120120, 4324124 and 4188466 under 1340204.

## Vocabulary checks for this revision
Ancestor walks over concept_ancestor_direct.tsv and lookups in concept_relationship.tsv:
- **Sepsis and shock.** 196236 Septic shock has parents 201965 Shock and 4271450 Acute infectious disease. It is under neither 132797 Sepsis nor 317002 Low blood pressure.
- **Neoplasm and diabetes.** 432851 is a direct child of 443392. 442793's only parent is 4274025 Disease. ICD10CM C80 'Maps to' 443392.
- **Site concepts.** 4193176 has parents 432250 and 4244662. 4028389 lies under 4175297, 4029043 under 201093, and 3655135 under 4028062.
- **Procedure values:**
  - 4145884 and 4208341 lie under both 37204304 and 4301351;
  - 4120445 lies under 37204304; 4188466 and 4004517 under 4301351;
  - 4214115 and 4227418 lie under 37204303;
  - 37204304 is not under 4301351.
- **'Maps to value' targets** (each with 'Maps to' 1340204):
  - 40491445 Intravenous catheter in situ -> 4214115;
  - 4208026 Urinary catheter in situ -> 36715149;
  - 42709970 Nasogastric tube in situ -> 4227418;
  - 45763675 Ventriculoperitoneal shunt in situ -> 4188466;
  - 42539099 Prosthetic heart valve in situ -> 4145884;
  - 4265443 Device in situ -> 37204303.
- **Immunosuppression causes.** 4239314 lies under 433740, not under 4242843. 320073 lies under neither.
- **Organisms.** 4248426, 4140691, 4348164, 4031192, 4005794 and 4030716 all descend from 4166716 Enterobacterales (417937002).
- **Field concepts.** 1147049 specimen.specimen_id; 1147138 measurement.measurement_id; 1147165 observation.observation_id.
- **Answer concepts.** 9191 Positive, 9189 Negative, 45878594 Resistant.
- **Susceptibility tests.** 3014271 Vancomycin [Susceptibility] (19000-9) is standard. All 12 susceptibility concept_ids are standard LOINC lab tests.
