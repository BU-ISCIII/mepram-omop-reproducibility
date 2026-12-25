# Revised global assumptions (revision with the ETL basic rules and the aggregated profile)

Material added in this revision: `inputs_rules/ETL_basic_rules.md` (cited by rule id) and `inputs_profile/` (cited by file and analysis id; 822 = observation_concept_id by value_as_concept_id, record counts). Hierarchy statements were checked by computing the full ancestor closure of every concept that the profile shows in the instance, from `vocabulary/concept_ancestor_direct.tsv`. For the 29 files listed in CHANGES.md this document and CHANGES.md replace the corresponding RATIONALE entries; everything else in spec_start (ASSUMPTIONS.md, RATIONALE_1/2.md, VOCABULARY_LOG.md) still applies.

## R1. Decisions confirmed and kept (files unchanged)
- **Index date.** P2, P3; 200/201: 3855 persons, 3855 visits, all 9203 Emergency Room Visit. spec_start's IX selects that single visit.
- **Sepsis (cohort.sql).** S2; 400: 132797 Sepsis (1899 persons) and 196236 Septic shock (377) are separate condition rows. In this release 196236 is not a descendant of 132797 (its parents are Shock and Acute infectious disease), so spec_start's exclusion is harmless.
- **Age, s3_06.** P1, N1. Item 4 is not loaded and there is no age observation (ext06), so the recorded-age branch is inert. P1 states that item 8 (4010349 Age more than 65 years, 2457 persons) equals computed age >= 66, so the computed rule is kept.
- **Symptoms and signs.** H1, H5; 400 and ext05: one concept per answer, with the ED visit. Tenesmus is concept 0 with source 4149860 (V1; ext06; 1900 source value 7), which s3_24 already covers. Pollakiuria is OBSERVATION 4012368, which s3_22 covers.
  - Sign totals equal 3855 persons for each item:
    - temperature: normal 2439, above reference range 1168, Hypothermia 248;
    - Tachycardia 2366 / Normal heart rate 1489;
    - Low blood pressure 1242 / Normal blood pressure 2613;
    - Tachypnea 1107 / Respiratory rate normal 2748;
    - Hypoxemia 1438 / Clinical finding absent with value 437390, 2417 records;
    - Altered mental status 697 / Clinical finding absent with value 436222, 3158 records.
  - Closure check against the spec_start sets found only two overlaps, both already handled:
    - Fever 437663 lies under 4178904. s3_29 uses 4178904 alone and its fallback cannot fire.
    - Renal angle pain 4012551 lies under Abdominal pain through Renal pain 4167250. s3_12 removes it and s3_16 keeps it.
- **Scores.** H6; 1800/1815: Charlson 42538860 (0-15), SOFA total 1616852 (0-17, 3094 persons), qSOFA 1616732 (0-3). One record per person.
- **Comorbidities kept** (s3_34, s3_37-s3_42, s3_44, s3_47-s3_50). Each spec_start set contains the item concept that 822 shows for both Yes and No:
  - 201820, 46271022, 319835, 255573, 381316, 321052, 4182210, 4329847, 255334, 4027663, 4267414, 374022.
  - No value of another item falls in these sets.
  - Diabetes level 2 (442793) is not a descendant of 201820, so it carries the extra 201820 row of H4 (1041 Yes + 2814 No = 3855).
- **MDRO risk factors kept.** Each pair below is the 822 attribute and value. The extra branches of these files find nothing: P7 puts no admission concept in the attribute, and the ED contact concept 4163685 is not under 8715. PROCEDURE_OCCURRENCE holds only 3655896 Vasopressor therapy, and DEVICE_EXPOSURE is empty (N1).
  - s3_59: 1340218 / 8715
  - s3_62: 1340216 / 8715
  - s3_65: 1340216 / 4004517
  - s3_71: 1340218 / 4138933
  - s3_74: 1340204 / 4120120
  - s3_75: 1340204 / 4324124
  - s3_72: carrier observation dated in the window (L2)
- **Microbiology (cohort.sql, isolates.sql, phenotypes.sql).** M1-M6; ext01, ext02, 1800/1801.
  - There are 4008 blood specimens (4001225): [masked] linked to 3023368 Bacteria identified in Blood by Culture and <10 to 3009171 Fungus identified in Blood by Culture. Both tests are in spec_start's blood-test set, so no blood culture uses a test outside it.
  - The organism is the observation linked with field 1147138, one link hop from the culture.
  - The MDRO flag is 37017134 with 9191/9189, linked with 1147165 to the organism, two hops from the culture. 9189 is in NEG.
  - Phenotypes are the susceptibility measurements linked with 1147165 with value 45878594. The 12 tests in the instance are 3025242, 3009016, 3014271, 3035366, 3022324, 3025361, 3006072, 3024521, 3023143, 3009196, 43533627 and 43533628. Each falls under exactly one phenotype list of phenotypes.sql (closure checked), with no cross-phenotype overlap.

## R2. History items (changed rows)
- **Pattern** (H2, H3, H7):
  - A Yes answer is an OBSERVATION with a History-of attribute and the item concept as value_as_concept_id.
  - A No answer has the same value with 40481925 (condition) or 4166732 (procedure/contact).
  - Queries select on the attribute, so No rows are never counted (E3, E5).
- **Item concepts and attributes** (822, Yes / No records; each pair sums to 3855):
  - 1340204 family (comorbidities):
    - 29 Immunosuppression: 4242843 (948 / 2907)
    - 20 Neoplasia: 443392 for level 2 (583) and 432851 for level 3 (289); No 2703
    - 22 Lymphoma: 432571 (209 / 3646)
    - 23 Leukaemia: 317510 (133 / 3722)
    - 25 Liver disease: 194984 (307 / 3586)
  - Time-qualified:
    - 60: 1340218 / 8715 (1926)
    - 61: 1340216 / 8715 (869); No 3858 for items 60 and 61 together
    - 62: 1340218 / 4138933 (181 / 3674)
    - 63: 1340218 / 4301351 (196 / 3659)
    - 64: 1340218 / 37204304 (278 / 3577)
    - 65: 1340216 / 4004517 (502 / 3353)
  - 1340204 (H7 devices and dialysis):
    - 66: 4120120 (98 / 3757)
    - 67: 4324124 (19 / 3836)
    - 68: 4214115 (515 / 3340)
    - 69: 36715149 (328 / 3527)
    - 70: 4227418 (11 / 3844)
    - 71: 4188466 (13 / 3842)
    - 72: 4145884 (106 / 3749)
    - 73: 37204303 (509 / 3346)
  - Each device value is the 'Maps to value' of the "<device> in situ" finding: Intravenous catheter in situ -> 4214115, Urinary catheter in situ -> 36715149, Nasogastric tube in situ -> 4227418, Prosthetic heart valve in situ -> 4145884, Ventriculoperitoneal shunt in situ -> 4188466, Device in situ -> 37204303.
- **Contamination by items that share the pattern.** Items 21 (cancer type, ICD-10-CM), 26 (liver disease type, ICD-10-CM) and 30 (cause of immunosuppression) also write History-of-event rows:
  - Item 21: C80 maps to 443392, C94/C95 map to 317510, C81-C88 map to lymphoma subtypes under 432571, and C22 (4246127) lies under 194984.
  - Item 26: K76/K77 map to 194984, and K70-K75 and B15-B19 map under it.
  - Item 30: 4239314 lies under 433740; 4208341 and 4120445 lie under 37204304.
  - Rule applied:
    - Use the exact item concept, or for the multi-level liver item 194984 + descendants minus the 438112 neoplasm subtree.
    - For items 22, 23 and 25, exclude persons who carry the item's explicit No row. H3 loads that row whatever items 21 and 26 hold; its only exceptions are items 20 and 61.
  - Residual risk: item 21 = C80 for a patient with item 20 = No would count in s3_36.
- **Attributes.** For item 64 and item 63 the exact time-qualified attribute 1340218 is required, because device, transplant and VP-shunt procedures used by other items (with 1340204) lie under 37204304 and 4301351. Device items use 1340204 exactly (H7).

## R3. Site of infection (changed rows s3_79-s3_90)
- S1: the site is the only condition with condition_status_concept_id 32890 (Admission diagnosis), dated on the index date with the ED visit.
- ext05 lists 12 concepts with this status, which sum to 3855 = persons:
  - 81902 Urinary 1282
  - 4028389 Pulmonary 1148
  - 432250 Unknown 436 (an empty site is loaded with the same concept, S1)
  - 4028062 Intra-abdominal 406
  - 3655135 Biliary 190
  - 4029043 Skin and soft tissue 175
  - 4181811 Venous catheter 70
  - 4181583 ENT 41
  - 4028265 Cardiovascular 38
  - 4193176 Osteoarticular 31
  - 4028070 CNS 29
  - 4193182 Obstetrics-gynaecological <10
- Exact concepts are mandatory: all lie under 432250, and 3655135 lies under 4028062.
- Previous-infection conditions (no visit, no status) are excluded by the status.

## R4. Repeatable previous forms (changed rows s3_60, s3_61, s3_66, s3_69)
- P5: previous infections, colonisations and antibiotic treatments are the only clinical rows with visit_occurrence_id NULL (ext05: drug_exposure and condition_occurrence split by visit; carrier observations 4280828 have no visit).
- Previous infection (L1):
  - CONDITION_OCCURRENCE without visit or status.
  - An empty syndrome is 4327875 with condition_source_value NULL (G4).
  - The condition is linked to its organism observation by FACT_RELATIONSHIP 44818768, stored with its reverse 44818866 (ext03).
- Previous colonisation (L2): the carrier observation is linked to its organism observation by FACT_RELATIONSHIP 44818768/44818866. An empty organism is 4259632 Organism (M2).
- The MDRO flag (M3) is 37017134 with value 9191, linked to the organism observation through observation_event_id with field 1147165.
- Previous antibiotic (D1): DRUG_EXPOSURE without visit; start date = administration date.
- EPISODE is not used: P4 makes the single disease episode start the day before the index date whenever an ED culture is dated then, so it cannot mark previous infections.
