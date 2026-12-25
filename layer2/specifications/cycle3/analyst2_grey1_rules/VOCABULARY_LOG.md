# VOCABULARY LOG (analyst 2)

## Method
**Sources.** Only the instance vocabulary files in vocabulary/ were searched:
- concept.tsv: concept_id, concept_name, domain_id, vocabulary_id, concept_class_id, standard_concept, concept_code, invalid_reason.
- concept_ancestor_direct.tsv: ancestor_concept_id, descendant_concept_id. Direct parent-child pairs only.
- concept_relationship.tsv: concept_id_1, relationship_id, concept_id_2.
- concept_synonym.tsv.

The files are large, so they were never read whole. Searches were exact-id lookups with awk on column 1, name searches with Grep or awk on concept_name (case-insensitive, restricted by vocabulary, domain and class), and lookups of 'Maps to' and 'Answer of' in concept_relationship.

**Descendants.** concept_ancestor_direct holds only direct links, so overlaps were checked by a breadth-first walk over it. The queries use the instance's full CONCEPT_ANCESTOR, whose min_levels_of_separation feeds the nearest-root rule.

**Validity.** Every id was checked as standard ('S'), except:
- the deliberate source concepts (G9);
- the ATC class 21602795 (classification, 'C').

**Final check.** All concept ids in the delivered files were looked up in concept.tsv. Only one is missing (see Erratum).

**Not used.** A custom vocabulary (IMPACT-COHORTE) belongs to another study. It has no concept for this eCRF and was not used.

## L01 Visits, sex, condition status
| Search | Result | Decision |
|---|---|---|
| ER and inpatient visit concepts | 9203 Emergency Room Visit (ER); 262 Emergency Room and Inpatient Visit (ERIP); 9201 Inpatient Visit (IP); 32037 Intensive Care | ED visit = 9203 or 262 (G2) |
| Children of 9201 | Only 32760 Isolation in inpatient setting; 262 is not under 9201 | The index ED visit cannot fall into the hospital set (s3_59, s3_62) |
| Sex | 8507 MALE | s3_07 |
| Condition Status vocabulary | 32890-32911 exist; 32906 Resolved condition | History marker for s3_61 and the site rows (G3) |
| CDM field concepts | vocabulary_id 'CDM', class 'Field', names written as table.field | Resolved by name inside the queries (G10) |

## L02 Negation and positive values (G7, G11)
**NEG (26 concepts):**

| id | name | source |
|---|---|---|
| 4188540 / 45878245 | No | SNOMED / LA32-8 |
| 9189 / 45878583 | Negative | SNOMED 260385009 / LA6577-6 |
| 9190 / 45880296 | Not detected | SNOMED / LA11883-8 |
| 4132135 / 45884086 | Absent | SNOMED / LA9634-2 |
| 4124462 | None | |
| 4272339 | False | |
| 4139623 | No growth | |
| 36309869 | Never true | LA28398-8 |
| 4253629 | Known absent | |
| 45878588 | Not present | LA14895-9 |
| 40480940 | Denied | |
| 4157699 | Absence findings | |
| 4129922 / 45877986 | Unknown | SNOMED / LA4489-6 |
| 45876636 | Don't know | LA12688-0 |
| 4301433 / 45878559 | Not done | SNOMED / LA6630-3 |
| 4069590 / 45884153 | Normal | SNOMED / LA6626-1 |
| 4084764 | Within reference range | |
| 4217851 / 45884696 | Suspected | SNOMED / LA15291-0 |

**Positive values:**
- 9191 Positive (10828004, the code item 77 gives); 45884084 Positive (LA6576-8)
- 4126681 Detected; 45877985 Detected (LA11882-0)
- 4181412 Present; 45879438 Present (LA9633-4)
- 4188539 Yes; 45877994 Yes (LA33-6)

**Interpretation values:**
- 4328749 High; 45876384 High (LA9193-9); 4155142 Abnormally high
- 4267416 Low; 45881666 Low (LA9194-7); 4155143 Abnormally low

**Operators** (checked, not used): 4171754 <=, 4171755 >=, 4171756 <, 4172703 =, 4172704 >.

**Resistance:** 4148441 Resistant (30714006); 45878594 Resistant (LA6676-6).

**Pre-coordinated negations.** "No history of X"-type concepts are not descendants of the positive findings, so they cannot enter a set.

## L03 Attributes (G6)
**Current-episode (ac):**

| id | name | source |
|---|---|---|
| 3027027 | Diagnosis | LOINC 29308-4 |
| 4234469 | Diagnosis | SNOMED observable |
| 46234706 | Clinical finding | 75321-0 |
| 46234708 | Condition | 75323-6 |
| 46234710 | Symptom | 75325-1 |
| 46234711 | Problem | 75326-9 |
| 4206460 | Problem | SNOMED |
| 37158808 | Chief complaint | SNOMED |
| 4303401 | Finding reported by subject or history provider | SNOMED |

**History:**
- 1340204 History of event (OMOP Extension), with its window children:
  - 1340216: 1 month
  - 1340217: 1 week
  - 1340218: 1 year
  - 1340220: 2 months
  - 1340221: 2 weeks
  - 1340222: 3 months
  - 1340223: 3 weeks
  - 1340226: 6 months
- 3001062 History of Past illness (11349-8)
- 40770405 History of Procedure (67803-7)
- 3021806 History of Medication use (8677-7)
- 3019044 History of Hospitalization (11337-3)

**Comorbidity questions** (found through 'Answer of'):
- 46235351 Comorbid condition (75618-9)
- 36032409 Immune status (96381-9)
- 21495004 Paralysis [Type] (80326-2)
- 3001410 Primary diagnosis (18630-4)

## L04 Symptoms and signs (s3_09 to s3_32)
**Roots.** All were checked as standard; names and codes are in RATIONALE_rows_a.md. LOINC answers found by name in class 'Answer':
- Fever 45878866 (LA7435-6; an answer of the "special circumstances" questions 3034765, 3038147, 3028530, 3033565, 40766397, 40758545)
- Shortness of breath 45882679; Dyspnea 21498684; Cough 1989721; Abdominal pain 45877062
- Vomiting 45876723; Dysuria 21499235; Diarrhea 45884747; Nausea 45882288; Headache 45883730
- Tachycardia 45877481; Hypoxia 45883922; Hypotension 45876625; Hyperthermia 45879562
- Tachypnea 45879564; Altered mental status 45883054; Hypothermia 45884826

No LOINC answer was found for renal fossa pain, joint pain, skin lesion, rib pain, pollakiuria, mucous membrane lesion or tenesmus.

**Tenesmus.** 4149860 Tenesmus (267053000) is non-standard and deprecated, with no 'Maps to'. It is read as a source concept (E2). The standard ones are 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder.

**Temperature hierarchy (direct links):**
- 4178904 Body temperature above reference range is the parent of 437663 Fever.
- 437663 Fever is the parent of 4141062 Fever greater than 100.4 Fahrenheit (Measurement domain).
- 3661548 Body temperature below reference range is the parent of 435371 Hypothermia (its only child).
- 37162916 Hyperthermia has a different parent (4166729).

This led to: Fever at level 0 for s3_09, and 4141062 at level 0 for s3_29.

**Overlap walk.** Root descendants were compared with the comorbidity and infection sets. Overlaps found:

| Row | Overlapping concepts |
|---|---|
| s3_20 | 37110241 Stroke co-occurrent with migraine |
| s3_11 | Chronic cough concepts under chronic lung disease |
| s3_23 | 25 concepts (rhinitis, mucosal erosion, Barrett ulcer, keratoconjunctivitis sicca in Sjögren) |
| s3_27 | Chronic hypoxemic respiratory failure; 4159144 Hepatopulmonary syndrome |
| s3_19 | 19 concepts (Fabry-related, purpura, AIDS rash, lupus rash) |
| s3_29 | 4250734 Febrile neutropenia, periodic fever syndrome |
| s3_10 | 4228754 Dyspnea with AIDS |

The fix was to exclude the comorbidity roots, 432250, 438112 and 4328373 from the whole family. No symptom or sign root lies under any of them.

**Vital-sign tests (LOINC and SNOMED, standard):**
- Heart rate: 3027018 (8867-4), 21490670 (60978-4).
- Oxygen saturation: 3016502 (2708-6), 40762499 (59408-5), 3013502 (20564-1), 4011919.
- Blood pressure: 3004249 (8480-6), 4152194, 3027598 (8478-0), 4108289, 21490852 (76214-6), 4326744, 3012888 (8462-4), 4154790.
- Temperature: 3020891 (8310-5), 3006322, 3025085, 3022060, 3025163, 3025704, 3025926, 46235152, 4302666, 4174894, 4188706, 4215364, 4218834.
- Respiratory rate: 3024171 (9279-1), 4313591.

## L05 Comorbidities (s3_34 to s3_50)
**Roots.** All standard SNOMED disorders; the list is in RATIONALE_rows_a.md.

**Ancestor checks:**
- 4147164 Malignant tumor of lymphoid hemopoietic and related tissue is the parent of both 432571 Malignant lymphoma and 317510 Leukemia. It was not used as a root.
- 4038835 Hodgkin's disease and 4038838 Non-Hodgkin's lymphoma lie under 432571.
- 4291005 Viral hepatitis lies under both 432250 and 194984. This is why 432250 is not excluded from liver disease.
- 4148231 Hereditary hemochromatosis is not under 194984, so it was added as a root (item 26 lists E83.110).
- 4267414 AIDS lies under 432250, 433740 and 439727. This is why 432250 is not excluded from s3_49, and why AIDS leaves s3_35.
- 319835 Congestive heart failure exists, but 316139 Heart failure was used as the broader root.

**LOINC answers** (class 'Answer', checked with 'Answer of'):
- Answers of 46235351 Comorbid condition: 1620816, 1990140, 1989955, 1620969, 1620328, 36210750.
- 21499273 Hemiplegia is an answer of 21495004.
- 36032707 Immunosuppressed is an answer of 36032409.
- The Charlson-style series LA31445-2 to LA31457-7:
  - 1620969 Previous myocardial infarction; 1620551 Cerebrovascular disease; 1620458 Perhipheral vascular disease
  - 1620816 Diabetes without complications; 1620328 Congestive heart failure; 1620753 Diabetes with end organ damage
  - 1620830 Chronic pulmonary disease; 1621281 Mild liver or renal disease; 1620406 Any tumor
  - 1620946 Connective tissue disease; 1620421 Moderate or severe liver or renal disease; 1621181 Metastatic solid tumor
- Other answers: 1990377, 36210383, 1472181, 1472251, 1177289, 1472264, 1177335, 36309918, 1472175, 21499348, 1472237, 36210710.

## L06 Scores and age
| Concept | Result |
|---|---|
| Charlson | 42538860 Charlson Comorbidity Index (762713009); 715970 Age-adjusted Charlson comorbidity Index (OMOP Extension); 1616381 Comorbidity score (96750-5) |
| SOFA | 36684937 Sequential Organ Failure Assessment (459231000124102, the standard target of the other SNOMED SOFA concepts); 1616852 SOFA Total Score (96790-1); 1616328 Sequential Organ Failure Assessment SOFA (96789-3) |
| qSOFA | 506600 qSOFA (SNOMED 1052121000000102); 1616732 Quick SOFA score SOFA.quick (96791-9) |
| Age | 3022304 Age (30525-0); 4314456 Current chronological age; 3007191 Age - Reported (21612-7); 3023631 Age calculated (29553-5) |

## L07 Microbiology (cohort, isolates, phenotypes)
**Blood-specific tests:**
- 3023368 (600-7); 3005745 (17928-3); 3006673 (17934-1); 1091433 (104553-3)
- 4107893 Blood culture (30088009); 4016944 Blood culture for bacteria, including anaerobic screen (104177005)

**Generic tests:**
- 3002619 Bacteria identified in Specimen by Culture (6463-4, the code of item 77)
- 3024461 (11475-1); 3013867 (634-6); 3033740 (41852-5); 3042936 (43409-2); 3000494 (580-1)
- 4189544 Microbial culture (61594008); 4016945 Bacterial culture (104178000)

**Specimen.** 4001225 Blood specimen (119297000).

**Organism.** 4259632 Organism (410607006). Item 85 gives the ECL << 410607006.

**Species** (exact, Observation domain):
- 4011683 Escherichia coli (112283007)
- 4209452 Klebsiella pneumoniae (56415008)
- 4149419 Staphylococcus aureus (3092008)
- 4198675 Pseudomonas aeruginosa (52499004)
- 4321152 Streptococcus pneumoniae (9861002)
- 4166716 Enterobacterales (417937002)

**MDR concepts:**
- 37017134 Multidrug-resistant bacteria; 45770553 Multidrug resistant organism
- 37016308 Infection caused by multi drug resistant bacteria; 4249827 Infection caused by antimicrobial resistant bacteria
- 36307673 Multidrug-resistant organism (MDRO) (LA27848-3); 1621092 Multi-resistant (LA31908-9)
- 21491103 (78702-8); 1988251 (99780-9); 3032808 (42773-2); 3034634 (42774-0); 3035240 (42775-7)

**Phenotype concepts:**
- Code 1: 4253018 Penicillin resistant Streptococcus pneumoniae; 37118023 Ampicillin resistant bacteria.
- Code 2:
  - 4019195 Methicillin resistant Staphylococcus aureus;
  - 36716392 Methicillin resistant Staphylococcus, coagulase negative;
  - 37017617 Methicillin resistant Staphylococcus epidermidis;
  - 605510 Borderline oxacillin-resistant Staphylococcus aureus;
  - 44806672 Infection resistant to methicillin;
  - 440940 Methicillin resistant Staphylococcus aureus infection;
  - 37079272 Methicillin-resistant Staphylococcus aureus (MRSA) (LA29705-3; answer of 92049-6). See Erratum.
- Code 3:
  - 4034133 Vancomycin resistant Enterococcus;
  - 4225532 Vancomycin resistant Staphylococcus aureus;
  - 4249133 Vancomycin intermediate/resistant Staphylococcus aureus;
  - 3654770 Linezolid and vancomycin resistant Enterococcus;
  - 44806675 Infection resistant to vancomycin;
  - 4228938 Infection caused by vancomycin resistant Enterococcus;
  - 4229404 Infection caused by vancomycin resistant Staphylococcus aureus.

**Susceptibility tests.** LOINC concepts whose name ends in "[Susceptibility]" were searched by the exact antibiotic component names of codes 1-12. This is the only text match (G5). No hierarchy links these tests to drugs.

## L08 Risk factors (s3_59 to s3_77)
**Admissions:**
- 8715 Hospital admission (32485007; Observation domain, class Procedure).
- 4205408 Inpatient stay (308540004).
- 4138933 Admission to intensive care unit (305351004). Its ancestors are 4137915 Admission to department and 4322976 Procedure, not 8715, so it was named separately and removed from the hospital set.

**Antibiotics:**
- 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (ATC 1st level J; 'C'). Items 89 and 92 are coded on the J hierarchy.
- Routes: 4132161 Oral; 4171047 Intravenous.

**Devices:**
- Roots: 4124377, 4179206, 4121349, 4070667, 4035421, 4145603, 4063122, 4107114, 4102679, 4014682, 42538119, 4169265, 4223622, 4205702, 4280677, 4139147, 4306146, 4060422; LA 3968760 Presence of indwelling tubes (LA33522-6).
- Lab devices excluded: 4205953 Specimen container, 4326824 Laboratory equipment, 618883 Blood culture bottle.
- 1449374 Blood culture storage container was also found. Its direct parents are 45768152 Blood collection/transfer device and 45768321 Container, and it was not added to the exclusion. It could enter s3_64 only if it lay under one of that row's device roots (residual risk).

**Procedures:**
- Insertion procedures 4052413 Central venous cannula insertion, 4227418 Insertion of nasogastric tube, 4076762 Insertion of indwelling urethral catheter and 37156340 Insertion of peritoneal dialysis catheter lie only under 4322976 Procedure. 4076762 and 37156340 also lie under 4164278 Catheterization. None is used as a device proxy.
- Surgery:
  - 4004517 Ambulatory surgery, 4188466 VP shunt (procedure), 4165384 and 40481840 lie under 4301351 Surgical procedure.
  - 4165384 also lies under 37204304 Implantation procedure.
  - 4287998 Fitting of prosthesis does not lie under 4301351.
  - The dialysis procedures are not under 4301351.
- Dialysis: 4324124 Peritoneal dialysis is not under 4146536 Renal dialysis. Dependence concepts 40480136, 4019967, 40482357; procedures 4120120, 46273700.

**Colonisation.** 4280828 Carrier of infectious organism (66598005, Observation domain). The LOINC answer 37079307 "Carrier of Methicillin resistant Staphylococcus aureus" (LA29944-8) was seen and not used: it is not under 4280828, and no colonisation question for it was found.

## L09 Site of infection (s3_79 to s3_90)
- All roots are standard SNOMED disorders (listed in RATIONALE_rows_b.md), and all lie under 432250 Infectious disease.
- The search for a "site of infection" question concept found none.
- The search for "infection of unknown site" or "unknown source" found none. Hence s3_81 is built as a complement.
- 4328373 Pyrexia of unknown origin (7520000) is kept for item 75 option 14 (s3_61) and not used for s3_81.

## Erratum (found in the final id check)
**What is wrong.** phenotypes.sql (and RATIONALE_core.md) use 1674146 for code 2 (methicillin resistance). That id does not exist in concept.tsv, so it matches nothing.

**Fix.** Replace the literal 1674146 with 37079272, Methicillin-resistant Staphylococcus aureus (MRSA), LA29705-3. It is standard, maps to itself, and is an answer of 92049-6, "Staphylococcus species methicillin resistant identified in Isolate or Specimen by Molecular genetics method". No other change.

**Not added.** 36662431 "MRSA positive, SA positive" (LA30691-2, an answer of 94512-1). It is the result of a combined molecular assay, not the item 99 checkbox (E7).
