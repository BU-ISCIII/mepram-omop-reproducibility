# Vocabulary log

All searches ran on the files of `vocabulary/` (release v5.0 27-AUG-25) with grep, using `^<id>\t` or `\t<name>\t`
patterns on concept.tsv and concept_relationship.tsv. Hierarchy checks walked the parents in
concept_ancestor_direct.tsv. The queries use the full `@cdm.concept_ancestor`.

## History, negation and answers

| Search | Finding | Used in |
|---|---|---|
| "History of" and "in situ" concepts with their Maps to | Non-standard. They map to 1340204 History of event plus a "Maps to value" (for example 4208026 to 36715149, 3558950 to 4227418, 3558896 to 4003037, 4060089 and 3558892 to 4145884, 4058419 to 4301351, 4265443 to 37204303, ICD10 Z96, Z97 and Z97.8 to 37204304) | K3, s3_59 to s3_77 |
| Descendants of 1340204 | A chain of time windows from 10 years down to 1 week (1340219 ... 1340217) | s3_59, s3_62 |
| "No history of" | 40481925, 4030249, 4032324 | K2, K3 |
| Negative and absent answers | 25 SNOMED and LOINC answers (NEG) | all files |
| Positive answers | 9191, 45884084, 4181412, 45877985, 4188539, 45877994, 4123508 | isolates.sql, cohort.sql |
| High and Low interpretations | 4328749, 45876384; 4267416, 45881666 | s3_26 to s3_32 |

## Visits and statuses

| Search | Finding | Used in |
|---|---|---|
| Visit concepts | 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit, 32037 Intensive Care | K4 |
| Condition status | 32890 to 32911; 32906 Resolved condition | s3_61 |
| CDM field concepts | 'measurement.measurement_id', 'observation.observation_id', 'specimen.specimen_id', 'condition_occurrence.condition_occurrence_id' exist (two concept_ids each), so they are matched by name | link graph |

## Sepsis and symptoms

| Search | Finding | Used in |
|---|---|---|
| Parents of 196236 Septic shock | 201965 Shock and 4271450, not 132797 Sepsis; some "septic shock co-occurrent" concepts are children of Sepsis | cohort.sql |
| Ancestry of 132797 Sepsis | Not under 432250 Infectious disease | s3_61, sites |
| Children of 437663 Fever | 4141062, 4260205, 4328373; parent 4178904 | s3_09, s3_29 |
| Children of 200219 Abdominal pain | Include 4167250 Renal pain, whose child is 4012551 Renal angle pain | s3_12, s3_16 |
| Mappings of non-standard concepts | 4149860 Tenesmus: no Maps to, only "possibly equivalent" links (E2); 40519497 to 200843; 40453080 to 4260205; 40263096 to 4178904 | s3_24, s3_22, s3_29 |
| Domains | 4012368 and 436222 are in the Observation domain; 4314777 is a Procedure | s3_22, s3_31, s3_35 |

## Comorbidities

| Search | Finding | Used in |
|---|---|---|
| 255573 COPD | Under 4063381, not under 4186898 | s3_39 |
| 316139 Heart failure | Includes "Myocardial dysfunction with sepsis" | s3_38 |
| 4267414 AIDS | Parent 4140977, under 433740 | s3_35, s3_49 |
| 255334 Collagen disease | Children: SLE, Sjögren, polymyalgia rheumatica, mixed collagen vascular disease | s3_47 |
| 443392 Malignant neoplastic disease | Includes 4147164 and the lymphoma and leukaemia concepts | s3_36 |

## Scores

| Search | Finding |
|---|---|
| Charlson | 42538860 Charlson Comorbidity Index; 715970 Age-adjusted Charlson comorbidity Index |
| SOFA | 36684937, 1616852, 1616328 |
| qSOFA | 506600, 1616732 |
| Age | 3022304, 3007191, 3023631, 40766621 |

## Microbiology

| Search | Finding | Used in |
|---|---|---|
| 4259632 Organism | Its descendants include 45770553 Multidrug resistant organism and 37017134 Multidrug-resistant bacteria (MDRO flags) | isolates.sql |
| 4166716 Enterobacterales | Ancestor of E. coli and K. pneumoniae | aetiology |
| Blood-culture LOINC tests | "identified in Blood by Culture" family, listed in RATIONALE_1 | isolates.sql |
| Blood specimen | 4001225 | isolates.sql |
| MDRO concepts | 1988251, 21491103, 36307673, 1621092, 37154632 | isolates.sql, s3_66 |
| "<drug> \| Isolate \| Antibiotic susceptibilities" (LOINC Hierarchy, class C) | One node per drug, disjoint; 43533628 ceftazidime+avibactam is not under 37061061 ceftazidime | phenotypes.sql |
| MDRO infection | 4249827, 37394537, 37016308, 40486500, 761972, 440940 | s3_66 |
| 4280828 Carrier of infectious organism (target of ICD10 Z22 and Z22.3) | Children include 4160859 MRSA carrier (under 4016358), 4160574 VRE carrier, 37159795, 37175238, 1243997 Asymptomatic carrier (generic) | s3_69, s3_72 |
| "coloni" | No usable standard colonisation concept | s3_69 |

## Risk factors

| Search | Finding | Used in |
|---|---|---|
| 8715 Hospital admission | Observation domain; its descendants include 4176269 Emergency room admission, so it is used exact | s3_59 |
| 4138933 Admission to intensive care unit | Parent 4137915, not 8715; LOINC answer 45877945 | s3_71 |
| Ancestry of procedures | 4145884, 4160418 and 1242869 are under 37204304; catheter and tube insertions are under 37204303 and 4027403, not 37204304; 4188466, 4003037, 4004517 and 40481840 are under 4301351; 4120120 is under 4146536; 4324124 Peritoneal dialysis is not under 4146536 | s3_63 to s3_77 |
| 40573496 Invasive procedure | Non-standard, Maps to 4322976 | s3_65 |
| Ambulatory and outpatient procedures | 4004517 Ambulatory surgery, 4155973 Outpatient procedure | s3_65, s3_70 |
| Dialysis | Z99.2 maps to 4019967; 40482357 is a child of 4019967; answers 45876925 and 45880237 | s3_74, s3_75 |
| Valve | Z95.2 maps to 42538119 Transplanted heart valve present | s3_73 |
| 3586481 VP shunt catheter in situ | Non-standard, no Maps to | s3_77 |
| ATC J | 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (classification) | s3_60 |

## Site of infection

| Search | Finding |
|---|---|
| Parents of the site concepts | See RATIONALE_3 |
| Ancestry under 432250 Infectious disease | 196152, 195856, 192956, 435613, 4299470, 435785, 4283893, 4226263, 4234533, 4302765, 4121604, 4328373 and 132736 are not under it; all the other site concepts are |
| 42537216 CRBSI | Parents 4028265, 4181811, 4331670 |
| 4311853 Upper UTI | Parents 81902 and 4028062 |
| Viral hepatitis 4291005 and hepatitis B and C | Under 4028062 |
| Pulmonary tuberculosis | Under 4028389 |
| Children of 4193176 and 4193988 | Include parametritis and male genital infections, so both are used exact |
| "unknown site" | No standard concept for an infection of unknown site, so s3_81 is built as a complement |
