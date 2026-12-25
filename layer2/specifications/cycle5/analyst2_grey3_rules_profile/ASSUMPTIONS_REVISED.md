# Revised global assumptions (revision with ETL_basic_rules.md and the aggregated profile)

For the files listed in CHANGES.md, these decisions replace sections A1, A3, A4, A7, A8, A9 and A11 of ASSUMPTIONS.md. Files not listed there keep the spec_start logic. Section R8 says why each of them was kept.

## R1. Index date and ED visit
Each person has exactly one VISIT_OCCURRENCE, of type 9203 Emergency Room Visit, and its visit_start_date is item 2 (P2; achilles 200/201: 3855 persons, all 9203). Changed files take the index date from that visit with no fallback. Spec_start's fallbacks (other visit types, observation period) never apply in this instance, so unchanged files get the same index date.

## R2. Negations (E5)
H3 loads explicit "No" answers as rows that carry the finding as value under four attributes:
- 40481925 No history of clinical finding;
- 4166732 No history of procedure;
- 4189457 Clinical finding absent;
- 4168192 Procedure not done.

Spec_start treated only 40481925 and its siblings 4030249 and 4032324 as negations. Its pattern "finding as value under any non-negation attribute" therefore counted the 4166732 and 4189457 rows. In achilles 822 these rows carry 8715, 4227418, 4188466, 4324124, 4120120, 4145884, 4138933, 4301351, 37204304, 36715149, 4004517, 37204303 and 4214115 under 4166732, and 436222 and 437390 under 4189457. Revised rule:
- for history items, a value is read only under a "History of" attribute (descendants of 1340204; H2);
- ED findings are read as CONDITION_OCCURRENCE (H1, H5) or, for Observation-domain findings, as observation_concept_id (H1);
- sepsis and septic shock answered No give no row (S2).

## R3. History items (H2, H4, H7)
- **Pattern.** "Yes" is an OBSERVATION whose attribute is a descendant of 1340204 and whose value is the item concept. For every item, achilles 822 shows one value concept whose "Yes" rows and explicit "No" rows add up to 3855. The value sets follow those concepts.
- **Exact values.** A value is taken exactly where the descendants of the item concept contain values of other items:
  - 37204304 Implantation procedure contains 4208341 and 4120445 (item 30);
  - 443392 Malignant neoplastic disease contains the cancer types of item 21.
- **Liver disease.** H4 requires descendants of 194984 for item 25. Patients with the explicit No row of the same item (40481925 + 194984) are excluded. H3 always loads that row for item 25, and a single-valued item cannot be both No and Yes.
- **Time qualifiers.** In this vocabulary 1340216 (within 1 month) is a descendant of 1340218 (within 1 year). Items 60 and 61 therefore stay separated by explicit attribute lists (s3_59 and s3_62, unchanged; achilles 822: 1340218 + 8715 and 1340216 + 8715).

## R4. ED episode versus previous forms (P5, P6, L1, L2, D1, D2)
- **Separation.** Everything recorded in the ED carries the ED visit. Previous infections, colonisations and antibiotic treatments have visit_occurrence_id NULL. Ext05 confirms this: no-visit conditions are the item-75 syndromes, and the 4280828 carrier rows and the drug rows split by visit. The visit separates the forms, not the date.
- **Date windows.** They are applied only where rows.csv asks for them, on the dates the ETL gives those rows:
  - s3_60: start <= index + 365;
  - s3_66: infection date < index;
  - s3_72: index - 365 <= colonisation date <= index.
- **s3_61.** It excludes the empty-syndrome placeholder (4327875 with NULL source value, L1).

## R5. Site of infection (S1)
Only the site rows carry a condition status, 32890 (achilles 414/416: 3855 records). Ext05 shows 12 concepts with that status, one row per person, adding up to 3855 persons. Each site row uses its exact concept:

| Site | Concept |
|---|---|
| Urinary | 81902 |
| Pulmonary | 4028389 |
| Unknown (including an empty site, S1) | 432250 |
| Intra-abdominal | 4028062 |
| Biliary | 3655135 |
| Skin and soft tissue | 4029043 |
| Venous catheter | 4181811 |
| ENT | 4181583 |
| Cardiovascular | 4028265 |
| Osteoarticular | 4193176 |
| Central nervous system | 4028070 |
| Obstetrics-gynaecological | 4193182 |

Descendant sets are not used because several of these concepts sit under others (for example biliary and urinary under "Infectious disease of abdomen").

## R6. Microbiology chains (M1 to M6, L1, L2; E8, E9)
- **Blood culture.** It has SPECIMEN 4001225; only blood cultures have it (M6).
- **Culture.** The culture MEASUREMENT points to the specimen through measurement_event_id with field 1147049. The result is 9191 or 9189 (item 95).
- **Organism.** An OBSERVATION points to the culture through 1147138. A record without organism gets the placeholder 4259632.
- **MDRO flag.** An OBSERVATION 37017134 with value 9191 or 9189 points to the organism through 1147165.
- **Phenotype.** A susceptibility MEASUREMENT with value 45878594 points to the organism through 1147165. The 12 tests are those in achilles 1800 and ext02; Ampicillin 3009403 and Cefotaxime 3027141 are added because phenotypes 1 and 6 name two drugs.
- **Previous forms.** FACT_RELATIONSHIP 44818768/44818866 links the previous-infection condition (domain 19) or the carrier observation (27) to the organism observation (27).

Field and relationship concepts are used by concept_id, and no link is rebuilt from dates. An isolate is one positive blood-culture measurement. With several organism rows for one culture (V2), the isolate keeps one, chosen by aetiology priority.

Vocabulary checks: 4166716 Enterobacterales is an ancestor of every Enterobacterales organism in the profile, but not of Stenotrophomonas, Haemophilus or Aeromonas.

## R7. Derived and imputed values (G2)
The ETL derives the categorical signs from the measured values (H5) and item 8 from the date of birth (P1). It loads an empty site as Unknown (S1). No type concept marks these rows, so they are accepted as loaded.

Residual risk: s3_26 to s3_32 count signs the ETL derived when the eCRF item was empty. s3_81 counts patients with an empty site together with those who answered Unknown.

## R8. Unchanged files checked against the profile
- **Signs s3_26, s3_28, s3_29, s3_30, s3_32.** Every person has exactly one categorical condition per sign (achilles 400):
  - heart rate: 444070 2366 + 4297303 1489;
  - respiratory rate: 317376 1107 + 4049362 2748;
  - blood pressure: 317002 1242 + 4065875 2613;
  - temperature: 4178904 1168 + 435371 248 + 4337838 2439.

  So the instance-level numeric fallbacks never fire. 437663 (symptom fever) is not under 37162916, 4141062 or 4260205, and s3_29 takes 4178904 exactly.
- **Symptoms s3_09 to s3_24.** Their sets contain the ED symptom concepts of achilles 400, plus 4012368 in OBSERVATION (800) and the source concept 4149860 (425). No symptom concept appears as a value in 822. PUO 4328373 (item 75) stays excluded from s3_09.
- **Comorbidities s3_34, s3_37 to s3_42, s3_44 to s3_50.** Among the 822 values, each set contains only its own item's value. In each, the history Yes rows plus the 40481925 No rows add up to 3855. No comorbidity concept is in CONDITION_OCCURRENCE.
- **Risk factors s3_59, s3_62, s3_64, s3_65, s3_70, s3_71.** They read only history attributes, and their sets contain the profile value of the item and no other item's value (s3_70 removes 4004517, 4188466 and the 4027403 subtree).
- **Scores.** charlson.sql, sofa.sql and s3_54 to s3_57 use 42538860 (3855), 1616852 (3094) and 1616732 (3855, values 0 to 3; achilles_results_dist 1815). All are MEASUREMENT rows with value_as_number (H6).
- **Demographics.** In age.sql, s3_06 and s3_07, age is derived from the birth date and the index date (P1). Item 4 is not loaded (N1). The age records spec_start looks for first do not exist, and P1 states that item 8 (4010349) equals age >= 66 in completed years.
