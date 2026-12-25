# VOCABULARY_LOG

## 1. Release and method
- **Release:** the vocabulary files under `vocabulary/`, version v5.0 27-AUG-25. Component versions:
  - SNOMED: International 2025-02-01, US 2025-03-01, UK 2025-04-09
  - LOINC 2.80
  - RxNorm 20250602; RxNorm Extension 2025-08-12
  - ATC 2024-12-29
  - OMOP Extension 20240716
- **Files used:** concept.tsv, concept_relationship.tsv (concept_id_1, relationship_id, concept_id_2), concept_synonym.tsv and concept_ancestor_direct.tsv (ancestor_concept_id, descendant_concept_id).
- **Reading:** the files were never read whole. They were searched with `grep -E` under `LC_ALL=C.UTF-8`, anchored on the concept_id or on tab-delimited name fragments.
- **Hierarchy questions** ("is X a descendant of Y") were answered by an in-memory breadth-first traversal of concept_ancestor_direct.tsv. The queries themselves use @cdm.concept_ancestor.
- **Web:** OHDSI pages consulted were cdm54.html, the Themis index and tag_negative.html, and measurement.html. They gave no specific convention for microbiology, negation or history, so those choices rest on E1 to E11 and the vocabulary.
- **Text matching:** none of the queries matches on text (E1). Name searches were used only to find candidate concepts.

## 2. Answer value sets
- **NEG** (a negative answer, excluded by the guard):
  - 4188540 No, 45878245 No
  - 4132135 Absent, 45884086 Absent
  - 9189 Negative, 45878583 Negative
  - 9190 Not detected, 45880296 Not detected
  - 4253629 Known absent, 45878588 Not present
  - 4124462 None, 45878582 None
  - 4272339 False, 45880729 False
  - 763692 Never, 45876662 Never
  - 4118638 Not performed, 45884119 Not performed
  - 4301433 Not done, 45878559 Not done
  - 4129922 Unknown, 45877986 Unknown
  - 4139623 No growth
  - 4069590 Normal, 45884153 Normal
- **POS** (a positive answer; used for culture candidate C):
  - 9191 Positive, 45884084 Positive
  - 4126681 Detected, 45877985 Detected
  - 4188539 Yes, 45877994 Yes
  - 4181412 Present, 45879438 Present
  - 1094302 Known present (LOINC), 4253628 Known present (SNOMED)
  - 4135944 True, 45879152 True
- **Non-resistant susceptibility values** (phenotypes.sql): NEG, plus 4038110 and 36210475 Susceptible, and 4043352 and 45881795 Intermediate.

## 3. History model (E4)
- **Non-standard history concepts:** SNOMED "History of …" and "H/O" concepts are non-standard in this release. They map to 1340204 History of event (OMOP Extension) through "Maps to", plus a "Maps to value" that names the event.
- **Temporal variants:** 1340204 has these descendants, nested in this order:
  - 1340219 History of event within 10 years
  - 1340225 within 5 years
  - 1340224 within 3 years
  - 1340218 within 1 year
  - 1340226 within 6 months
  - 1340222 within 3 months
  - 1340220 within 2 months
  - 1340216 within 1 month
  - 1340223 within 3 weeks
  - 1340221 within 2 weeks
  - 1340217 within 1 week

  The "longer than" variants are 1340205 to 1340215.
- **Use in the queries:** history branches use D(1340204). The windows used are s3_62 = D(1340216) and s3_59 = D(1340204) minus D(1340216).
- **Mappings verified:**
  - 4058419 History of surgery → 1340204, value 4301351 Surgical procedure
  - 761997 History of hemodialysis → 1340204, value 4120120 Hemodialysis
  - 600783 History of peritoneal dialysis → 1340204, value 4324124 Peritoneal dialysis
  - 762030 History of porcine cardiac valve replacement → 1340204, value 764010
  - 764969 History of tissue graft heart valve replacement → 1340204, value 4115332
  - 600686 History of implantation of penile prosthesis → 1340204, value 4165348
  - 759925 History of arthroplasty of right knee → 1340204, value 4078547 Arthroplasty of knee

## 4. Device-presence mappings (they drove the batch 4 revision)
| Source concept | Code / vocabulary | Maps to | Maps to value |
|---|---|---|---|
| 35225415 / 45542495 Presence of prosthetic heart valve | Z95.2 ICD10CM / ICD10 | 42538119 Transplanted heart valve present | none |
| 35225436 / 45581097 Dependence on renal dialysis | Z99.2 | 4019967 Dependence on renal dialysis | none |
| 35225431 / 45581095 Presence of other specified devices | Z97.8 | 1340204 | 37204304 Implantation procedure |
| 45756555 Presence of other devices | Z97 (ICD10) | 1340204 | 37204304 |
| 35225425 Presence of functional implant, unspecified | Z96.9 | 1340204 | 37204304 |
| 45542502 / 1576301 Presence of other specified functional implants | Z96.8 | 1340204 | 37204304 |
| 35225420 / 45590782 Presence of urogenital implants | Z96.0 | 1340204 | 4042840 Introduction to urinary tract |
| 45576220 / 1576287 / 1576288 / 45542496 (other cardiac/vascular implants; coronary angioplasty implant) | Z95.828, Z95.8, Z95.81, Z95.5 | 1340204 | 4040722 Implantation to cardiovascular system |
| 35225434 / 45605183 Presence of cerebrospinal fluid drainage device | Z98.2 | 1340204 | 40492327 Drainage of cerebrospinal fluid |
| 4265443 Device in situ | SNOMED | 1340204 | 37204303 Insertion procedure |
| 45766277 Cardiac implant in situ | SNOMED | 1340204 | 37204304 |
| 4141771 / 40310462 Indwelling catheter inserted | SNOMED | 1340204 | 4164278 Catheterization |
| 4208026 / 3564680 Urinary catheter in situ | SNOMED | 1340204 | 36715149 Introduction of urinary catheter |
| 4234631 Suprapubic urinary catheter in situ | SNOMED | 1340204 | 4023112 Cystostomy and insertion of suprapubic catheter |
| 4231223 Tunneled central venous catheter in situ | SNOMED | 1340204 | 40482732 Insertion of tunneled venous catheter |
| 4234785 Nontunneled central venous catheter in situ | SNOMED | 1340204 | 42709988 Insertion of nontunneled central venous catheter |
| 3558697 Intravenous catheter in situ | SNOMED | 1340204 | 4214115 Catheterization of vein |
| 3558892 Tissue prosthetic heart valve in situ | SNOMED | 1340204 | 4145884 Prosthetic replacement of heart valve |
| 3558910 Prosthetic replacement metal mitral valve in situ | SNOMED | 1340204 | 4160418 Mechanical prosthetic mitral valve replacement |
| 3558896 Hydrocephalic shunt catheter in situ | SNOMED | 1340204 | 4003037 Creation of cerebrospinal fluid shunt |
| 42537737 Cerebrospinal fluid drainage device in situ | SNOMED | 1340204 | 40492327 |
| 4204620 / 3556124 Peritoneal dialysis catheter in situ | SNOMED | 1340204 | 37156340 Insertion of peritoneal dialysis catheter |
| 3558950 Nasogastric tube in situ | SNOMED | 1340204 | 4227418 Insertion of nasogastric tube |
| 3586481 Ventriculoperitoneal shunt catheter in situ | SNOMED | no "Maps to" | read via source fields (E2) |
| 4041259 Implantation of prosthetic device | SNOMED | 37204304 | none |
| 45768380 Implantable prosthesis | SNOMED | 4033677 Prosthetic implant | none |
| 4215662 Miscellaneous catheters | SNOMED | 4060422 Catheter | none |
| 3549386 Ventriculoperitoneal shunt (device) | SNOMED | 4107114 | none |

Other mappings checked:
- 40263096 (legacy fever) → 4178904 Body temperature above reference range.
- 40453080 → 4260205 Hyperpyrexia.
- ATC 5th-level codes have "Maps to" RxNorm ingredients (for example 21602863 → 1713332). ATC 21602795 J (and J01 21602796 ANTIBACTERIALS FOR SYSTEMIC USE) are ancestors of RxNorm drugs in CONCEPT_ANCESTOR.

## 5. Hierarchy checks: concept IS a descendant
- **Signs and symptoms:**
  - 437663 Fever is a child of 4178904 Body temperature above reference range.
  - 4167250 Renal pain is under 200219 Abdominal pain.
  - 4012551 Renal angle pain is under 4167250.
- **Comorbidities:**
  - Old myocardial infarction is under 4329847.
  - Chronic renal failure, ESRD and chronic renal insufficiency are under 46271022 Chronic kidney disease.
  - Viral hepatitis and chronic viral hepatitis are under 194984 Disease of liver.
  - 4267414 AIDS is under 439727 HIV infection and under 433740 Immunodeficiency disorder.
  - 4186898 is under 4063381.
  - Collagen disease is under Disorder of connective tissue.
  - Peripheral arterial disease is under 321052.
  - Lymphoma and leukemia are under 438112 Neoplastic disease.
- **Organisms:** Proteus, Morganella, Enterobacter and K. oxytoca are under 4166716 Enterobacterales. Serratia is too, via Yersiniaceae 37154560.
- **Dialysis:**
  - 40482357 and 40480136 are under 4019967 Dependence on renal dialysis.
  - 4120120 Hemodialysis is under 4146536 Renal dialysis and 4032243 Dialysis procedure.
- **Infections:**
  - 42537216 CRBSI is under 4028265, 432250 and 4258835.
  - 4119460 is under 4028265.
  - 198199 Pyelonephritis, 3655135 Infection of biliary tract and 4291005 Viral hepatitis are under 4028062 Infectious disease of abdomen.
  - 4311853 is under 81902.
  - 4175297 and 255848 are under 4170143 and 432250; 255848 is also under 4175297.
  - 4181583 URI is under 4170143.
  - 4326841 CVC exit-site infection is under 4258835.
  - 4207307 is under 4028070.
- **Devices and procedures:**
  - 4179206 CVC and 4161814 PICC are under 4124377 Venous catheter; 4179206 is also under 4121349.
  - 4035421 and 40625746 are under 4070667 Urinary catheter.
  - 4107114 is under 4122288 Ventricular shunt.
  - 4004517 Ambulatory surgery is under 4301351 Surgical procedure.
  - 1242869 is under 4301351, 40481840 and 37204304.
  - 4188466 VP shunt procedure is under 4301351. This, with the line above, is why s3_70 uses 4301351 exact only.
  - 42709988 and 40482732 are under 4214115.
  - 4214115, 4164278, 4227418 and 37156340 are under 37204303 Insertion procedure.
  - 4023112 is under 36715149.
  - 4145884, 4160418 and 4115332 are under 4145119 Heart valve replacement.
  - 42538119 is under 42537741 Transplant present and 4116634 Heart valve finding.

## 6. Hierarchy checks: concept is NOT a descendant
- 196236 Septic shock is not under 132797 Sepsis. Its parents are Shock and Acute infectious disease.
- 439727 HIV infection and 4242843 Immunosuppression are not under 433740.
- 4065756 Hemiparesis is not under 374022 Hemiplegia.
- 4148231 Hereditary hemochromatosis is not under 194984.
- 4138933 Admission to ICU is not under 8715 or 4205408.
- 132736 Bacteremia is not under 4028265 or 432250.
- 81902 UTI is not under 4028062. 4129391 is not under 4028062 or 81902.
- 4262590 Infective arthritis is not under 72410.
- 4324124 Peritoneal dialysis is not under 4120120 or 4146536.
- 4179206 and 4161814 (devices) are not under 4214115 (procedure).
- 764010 Porcine cardiac valve replacement is not under 4145119.
- 4188466 is not under 4003037.
- 36715149 is not under 37204303.

## 7. Concepts looked at and not used
| Concept | Why not used |
|---|---|
| 1012577 Implanted device; 1032467 Indwelling catheter | LOINC parts, not usable as clinical concepts |
| 3046203 Indwelling catheter [Minimum Data Set] | Survey question |
| 3968760 Presence of indwelling tubes; 45883901 Implanted device | LOINC answers; not chosen (E7) |
| 437758 Dependence on enabling machine or device | Not an indwelling device; removed from s3_64 in batch 4 |
| 4122288 Ventricular shunt | Too broad for a VP shunt |
| 4193988 Genital infection (with descendants) | Includes male genital infections; used exact only (s3_90) |
| 4164278 Catheterization (as a value for s3_64) | Ambiguous between urinary and other catheters |
| 37204304 Implantation procedure as an s3_64 value | Kept for s3_68; s3_64 is identified through the device-presence source concepts instead |
| 4060422 Catheter, 4205702 Prosthesis, 4223622 Implant, 4139147 Drain, 4280677 Stent (with descendants) | Their descendants are the specific devices of other rows, so they are used exact only |

Concepts used per file and row, with names and descendant flags, are listed in RATIONALE_1.md to RATIONALE_3.md.
