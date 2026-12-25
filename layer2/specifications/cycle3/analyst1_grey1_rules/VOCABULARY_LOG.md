# Vocabulary log

## Sources and method
- **Files:** only the files under `vocabulary/` were used: concept.tsv, concept_ancestor_direct.tsv (direct parent-child pairs), concept_relationship.tsv, concept_synonym.tsv, domain.tsv and vocabulary.tsv.
- **Name and code searches:** done with `grep -P` (UTF-8 locale) or single-pass `awk` on concept.tsv, filtered on standard_concept = 'S' and invalid_reason empty, and read together with domain_id and concept_class_id.
- **Hierarchy checks:** done by climbing or descending concept_ancestor_direct.tsv with awk, in breadth-first order. The queries use @cdm.concept_ancestor, which is the transitive closure of these pairs.
- **Non-standard codes:** "Maps to" was checked in concept_relationship.tsv for every non-standard code considered (E2).

## Searches and outcomes

| # | Topic | Search | Outcome and decision |
|---|---|---|---|
| 1 | ED visit | Visit vocabulary for "Emergency" | 9203 Emergency Room Visit, 262 Emergency Room and Inpatient Visit; descendants are taken. |
| 2 | Sepsis | "Sepsis", "Septic shock"; children of 132797 | 196236 Septic shock is under 132797. It is excluded, because item 47 is separate (data dictionary). |
| 3 | Age | LOINC "Age" observations | 3022304 Age, 3007191 Age - Reported, 3023631 Age calculated. |
| 4 | Charlson | "Charlson" | 42538860 Charlson Comorbidity Index (SNOMED, Measurement); 715970 Age-adjusted Charlson (OMOP Extension). |
| 5 | SOFA | "SOFA", "Sequential Organ Failure" | 1616852 SOFA Total Score, 1616328 SOFA (LOINC), 36684937 (SNOMED). 37156961 and 37394663 are non-standard and used only as source concepts. |
| 6 | qSOFA | "qSOFA", "quick SOFA" | 1616732 Quick SOFA score (LOINC), 506600 qSOFA (SNOMED); 506601 is non-standard, used as a source concept. |
| 7 | Blood culture tests | LOINC "identified in Blood by Culture", "Blood culture" | 3023368, 3005745, 3006673, 3053320, 3049876, 3009171, 1470017, 1469621, 1176227 and SNOMED 4107893. Generic tests: 3002619, 3024461, 3033740, 3042936, 3000494, 3011298. |
| 8 | Blood specimen | Specimen domain "Blood" | 4001225 Blood specimen (SNOMED 119297000, the code named in item 96). |
| 9 | Organisms | Item 97 ECL "<< 410607006 organism" | 4259632 Organism is the root. Species: 4011683, 4209452, 4149419, 4198675, 4321152. Enterobacterales: 4166716. |
| 10 | Result answers | Meas Value "Positive", "Detected", "Present", "Resistant", "Negative", "No", ... | Positive set: 9191, 45884084, 4126681, 45877985, 4181412, 45879438. Resistant: 4148441, 45878594, 1075633. NEG set: 22 SNOMED/LOINC answers (No, Negative, Absent, Not detected, Not present, No growth, Not isolated, Not seen, False, Unknown, Undetermined, Normal, Known absent, Definitely not present, Absence findings). |
| 11 | History attributes | OMOP Extension "History of event" | 1340204 and its "within 1 week / 2 weeks / 3 weeks / 1 month / 1 year" children (1340217, 1340221, 1340223, 1340216, 1340218); 4214956 (non-standard) and 4160039 Co-morbid conditions are also accepted. |
| 12 | Link field concepts | "measurement.measurement_id" etc. in the CDM field concepts | 1147049/1147822 specimen, 1147138/1147729 measurement, 1147165/1147762 observation, 1147127/1147663 condition. |
| 13 | Fever symptom vs sign | Children of 437663 Fever; "Hyperthermia", "Body temperature above" | 4328373 Pyrexia of unknown origin and 4260205 Hyperpyrexia are children of Fever. 37162916 Hyperthermia, 4178904, 4141062 and the LOINC answer 45879562 Hyperthermia are used for the sign row. |
| 14 | Hypothermia | "Hypothermia", "Body temperature below" | 435371, 3661548, and the LOINC answer 45884826. |
| 15 | Abdominal vs renal pain | Children of 200219 | 4167250 Renal pain, 4152353 Loin pain, 4090433 Flank pain and 4010657 Renal angle tenderness are moved to s3_16. |
| 16 | Tenesmus | "Tenesmus" in concept and synonyms | 4149860 Tenesmus (SNOMED 267053000) and 4279274 Rectal tenesmus are non-standard with no usable "Maps to". 4012229/3532823/40304492 "Tenesmus NOS" are non-standard. Standard: 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder. A source-concept branch is added (E2). |
| 17 | Skin lesions | Children of 4316083 | 140214 Eruption is a descendant. The infection and neoplasm subtrees are excluded. |
| 18 | Pollakiuria | "frequency of urination" | 4012368 Increased frequency; 200843 is a parent that also covers decreased frequency, so it is used as self only. |
| 19 | Mucosa | "Lesion of mucosa", "mucous membrane" | 4077967, 37016130, 4318379 (self). |
| 20 | Hypotension | Descendants of 317002 | Septic shock is not a descendant. |
| 21 | Altered mental status | Descendants of 436222 | Dementia is not a descendant. |
| 22 | Immunosuppression | 4242843, 4153516, 433740; overlap with 432250 | HIV/AIDS sits under both. The infection subtree is removed here; AIDS has row s3_49. |
| 23 | Neoplasia | Lymphoma and leukaemia under 438112 | Both are descendants and are excluded from s3_36. |
| 24 | Myocardial infarction | 4329847 | 314666 Old myocardial infarction is a descendant. |
| 25 | Admissions | "Hospital admission", "Hospitalization", "intensive care" | 8715 Hospital admission (Observation), 3019044 History of Hospitalization (LOINC), 4138933 Admission to intensive care unit. |
| 26 | Antibiotics | ATC level 1/2 classes | 21602795 Antiinfectives for systemic use (ATC J, classification concept); RxNorm drugs are reached through concept_ancestor. |
| 27 | Previous infection | 432250 Infectious disease; status concepts | 32906 Resolved condition (Condition Status). 4291005 Viral hepatitis and 439727 HIV are removed as chronic comorbidities. |
| 28 | MDRO | "multidrug", "multi-resistant", "resistant bacteria" | 37017134, 4249827, 44806682, 37016308, 4083965, 4249826; LOINC tests 1988251, 21491103, 3032808, 3034634, 3035240, 3038950; answers 36307673, 1621092. |
| 29 | Carrier / colonisation | "Carrier of", "Asymptomatic carrier" | 4280828 Carrier of infectious organism, with organism-specific children; 1243997 and 1076330 are generic. |
| 30 | Devices | "catheter", "tube", "shunt", "valve prosthesis" | 4124377, 4179206, 4008499 (venous); 4070667, 4035421, 4145656 (urinary); 4063122, 4095054 (NG/feeding); 4107114 (VP shunt); 4102679 (valve) and 42538119 Transplanted heart valve present. |
| 31 | Surgery | "Surgical procedure", "Implantation", "Arthroplasty", "Outpatient procedure", "Ambulatory surgery" | 4301351, 37204304, 40481840, 4155973, 4004517; climbing from 4145119 Heart valve replacement reaches 37204304. 4322976 is the root "Procedure" and is used as self only. |
| 32 | Dialysis | "dialysis" in Observation and Procedure | 40480136, 40482357, 4019967 (dependence); 4120120, 4324124 (procedures); LOINC answers 45876925 Hemodialysis and 45880237 Peritoneal Dialysis. |
| 33 | Infection sites | "Infectious disease of", "infection" per organ | The sets listed under s3_79 to s3_90. 4258835 Infection associated with catheter includes urinary catheter infections, so the urinary set is excluded from s3_85. |
| 34 | Unknown site | "uncertain", "unknown origin", "Bacterial infectious disease" | 4327875 Infection of uncertain etiology, 44790687 Infection - uncertain origin, 432545, 432250 (self only). |
