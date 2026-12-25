# RATIONALE, part 2 of 2: S3 rows s3_51 to s3_90

Field meanings as in part 1.

## Shared templates
- **T-WIN** (a past event with a window). It has three branches:
  - (1) OBSERVATION with a HIST attribute whose window fits the item, and the event as value_as_concept_id;
  - (2) the event as observation_concept_id with a non-negative answer, where the item has no other window competing for it;
  - (3) PROCEDURE_OCCURRENCE dated inside the item window (index − 365 or index − 31, up to the index date).
  - Basis: E4 (history goes to OBSERVATION as "History of event" + value: the OHDSI target of the SNOMED "History of …" concepts, verified in VOC), E3, E5, DD items 60-65.
- **T-DEV** (device or dialysis present, any date):
  - DEVICE_EXPOSURE with the device concept, or the "in situ" concept as device_source_concept_id;
  - PROCEDURE_OCCURRENCE with the insertion or dialysis procedure, or the source concept;
  - CONDITION_OCCURRENCE with the source concept;
  - OBSERVATION with the device, procedure or source concept and a non-negative answer;
  - OBSERVATION with the device or procedure as value under a HIST or clinical PRESENT attribute.
  - Basis: CDM DEVICE_EXPOSURE, the 'Maps to' of the SNOMED "… in situ" findings (each maps to 1340204 History of event + an insertion procedure, VOC), E2, E3, E5.
- **T-SITE** (site of infection):
  - CONDITION_OCCURRENCE dated on or after the index date;
  - OBSERVATION dated on or after the index date, with the infection concept as observation_concept_id (non-negated), or as the value under a PRESENT attribute or "Source of infection" 4084383 (stored as the concept or the source concept, E2).
  - Basis: DD item 45, G6.

## s3_51 Charlson index; s3_53 SOFA
See charlson.sql and sofa.sql in part 1.

## s3_54 to s3_57 qSOFA = 0, 1, 2, 3 (item 58)
- **Rep:** one value per patient from value_as_number in MEASUREMENT or OBSERVATION, chosen by the G10 order; the row keeps the patients whose value equals k.
- **Concepts:** = 506600 qSOFA (SNOMED, preferred), = 1616732 Quick SOFA score (LOINC 96791-9). 506601 is non-standard and maps to 506600.
- **Alt:**
  - Rejected: computing qSOFA from its components (respiratory rate, systolic BP, mental status), because item 58 is recorded.
- **Basis:** DD item 58, E6 (no value = not counted).
- **Risk:** the score stored under another concept would give empty rows.
- **Conf:** medium.

## s3_59 Hospital admission < 12 months (item 60), T-WIN
- **Concepts:** ADM = << {8715 Hospital admission, 4205408 Inpatient stay}, both Observation domain.
- **Attributes:** generic {1340204, 4214956, 4215685, 3001062, 40770405} plus the windows 1 year 1340218, 6 months 1340226, 3 months 1340222 and 2 months 1340220. Windows of 1 month or less belong to s3_62.
- **Branch 2:** ADM as the observation concept, any date. The DD has no current-episode admission item.
- **Alt:**
  - Rejected: VISIT_OCCURRENCE rows of previous stays, because item 60 is a Yes/No answer with no dates.
- **Risk:** the ETL coded both items 60 and 61 with the same generic attribute. Then patients with only item 61 = Yes are counted here too, which is clinically consistent.
- **Conf:** medium.

## s3_60 Antibiotics < 3 months (repeatable form, item 89)
- **Rep:**
  - DRUG_EXPOSURE whose drug_concept_id or drug_source_concept_id is under << 21602795 ATC J (the ATC classes are ancestors of the RxNorm drugs, and the ATC code itself can be the source). The start date must be no later than index + 365 and must differ from the index date.
  - Also OBSERVATION with a HIST attribute and an ATC J drug as value, dated no later than index + 365.
- **Alt:**
  - Rejected: telling item 89 from item 92 by route or end date (G12).
- **Basis:** ROWS (no other date restriction), DD items 88-92, CDM DRUG_EXPOSURE.
- **Risk:**
  - previous antibiotics dated exactly on the index date are lost;
  - empirical antibiotics the ETL dated after the index date would be counted.
- **Conf:** medium.

## s3_61 Previous infection < 12 months (form, item 75 filled)
- **Rep:**
  - an INF condition or observation dated strictly before the index date;
  - or an OBSERVATION with a HIST attribute {1340204-1340226, 4214956, 4215685, 3001062} and an INF value, at any date.
- **Concepts:** INF = << {432250 Infectious disease, 4328373 Pyrexia of unknown origin, 196152 Peritonitis, 195856 Cholangitis, 435613 Cellulitis, 441589 Endocarditis, 435785 Meningitis, 4226263 Pharyngitis, 4283893 Sinusitis, 372328 Otitis media}
  - minus << {196236 Septic shock, 132797 Sepsis, 132736 Bacteremia, 439727 HIV, 4291005 Viral hepatitis, 4012113 Chronic viral hepatitis, 194984 Disease of liver, 4280828 Carrier};
  - plus << 201901 Abscess of liver.
  - It covers all 14 categories of item 75.
- **Alt:**
  - Rejected: requiring the item-77 culture or item-78 organism. ROWS asks only for item 75.
- **Risk:**
  - previous infections dated on the index date, or after it through data errors, are lost (G6);
  - comorbidity infections dated before the index date (for example HIV) are subtracted.
- **Conf:** medium.

## s3_62 Hospital admission < 1 month (item 61), T-WIN
- **Rep:** ADM as the value under the windows 1 month 1340216, 1 week 1340217, 2 weeks 1340221 and 3 weeks 1340223, ∪ observation_source_concept_id = 765465 "Hospital inpatient stay within past 30 days", which maps to 1340216 + 4205408.
- **Risk:** the ETL coded item 61 with a generic attribute; it then falls only into s3_59.
- **Conf:** medium.

## s3_63 Venous catheter (item 68), T-DEV
- **Concepts:**
  - devices: << {4124377 Venous catheter, 4219637 Peripheral intravenous catheter};
  - procedures: << {4214115 Catheterization of vein (50 descendants, no venepuncture), 40482732 Insertion of tunneled venous catheter, 42709988 Insertion of nontunneled CVC};
  - sources: "in situ" findings 3558697, 4231223, 4234785, 3556122, 3556123.
- **Alt:**
  - Rejected: Vascular catheter 4121349, because it would also cover arterial lines.
- **Conf:** medium.

## s3_64 Other indwelling devices (item 73), T-DEV
- **Rep:**
  - any DEVICE_EXPOSURE row (concept 0 included) that is not in the specific device sets of items 66-72 (<< 4121349, 4124377, 4219637, 4070667, 4063122, 4107114, 4102679) and has none of their "in situ" sources;
  - PROCEDURE_OCCURRENCE = 37204303 Insertion procedure;
  - OBSERVATION with a generic device concept as the concept or value: = 4169265 Device, 4223622 Implant, 4205702 Prosthesis, 4306146 Tube, 4139147 Drain, 45767987 Surgical drain, 4280677 Stent, 4060422 Catheter;
  - a generic history attribute with = 37204303 or = 37204304 as value (the targets of 4265443 "Device in situ" and ICD-10 Z97.8);
  - sources 4265443, 35225431 (Z97.8), 45547380 (Z96.89).
- **Risk:**
  - a specific device coded with an unexpected concept lands here;
  - the generic Implantation procedure under a generic attribute is shared with s3_68 by design (s3_68 excludes it from the generic attributes).
- **Conf:** low.

## s3_65 Ambulatory invasive procedures < 1 month (item 65), T-WIN
- **Concepts:** INV = = 4322976 Procedure (the target of the non-standard 40573496 Invasive procedure), << 4155973 Outpatient procedure, << 4004517 Ambulatory surgery; source = 40573496.
- **Attributes:** generic plus windows of 1 month or less. Procedures from index − 31 to the index date.
- **Alt:**
  - Rejected: endoscopic procedures 4179713, because the item names no procedure family.
- **Risk:** the ETL chose a specific procedure for this generic item.
- **Conf:** low.

## s3_66 Previous MDRO infection < 12 months (item 79 = Yes, item 74 < index)
- **Rep:**
  - (A) << 37016308 "Infection caused by MDR bacteria" as a condition or observation (or as a HIST value) dated before the index date;
  - (B) a non-negated MDRSET record (concept, value or qualifier, including MDR organisms << 37017134) reached in up to 3 links (G7) from a previous-infection anchor. An anchor is an INF record from s3_61 dated before the index date.
- **Alt:**
  - Rejected:
    - MDRO records not linked to an infection, because they could be colonisation (item 86);
    - matching by person and date (E8).
- **Basis:** ROWS, DD items 74-80, E8.
- **Risk:** an ETL with no links between the item-79 record and the item-75 record would be missed, unless it used 37016308.
- **Conf:** low.

## s3_67 Urinary catheter (item 69), T-DEV
- **Concepts:**
  - devices: << 4070667 Urinary catheter;
  - procedures: << {36715149 Introduction of urinary catheter, 4250000 Urethral catheterization};
  - sources: 4208026, 3564680 Urinary catheter in situ; 764927 long-term urethral; 4234631, 3555913 suprapubic.
- **Conf:** medium.

## s3_68 Prosthetic surgery < 12 months (item 64), T-WIN
- **Concepts:** PROS = << {37204304 Implantation procedure (10,246 descendants), 40481840 Arthroplasty, 1242869 Prosthetic arthroplasty of joint} minus DEVP (G3).
  - Under generic attributes the exact 37204304 and 37204303 are excluded, because they encode item 73.
  - Under windows of 1 year or less, the exact 37204304 is accepted.
  - Procedures from index − 365 to the index date.
- **Risk:**
  - the breadth of 37204304 (for example pacemaker implantation counts as prosthetic surgery);
  - valve replacement is excluded because it encodes item 72.
- **Conf:** low.

## s3_69 Colonisation < 12 months (form, item 85 filled), T-FIND without a window
- **Concepts:** COL = << {4280828 Carrier of infectious organism (40 descendants, including MRSA, ESBL and VRE carriers), 1243997, 1076330 Asymptomatic carrier on skin}. HIST values are accepted.
- **Alt:**
  - Rejected: culture or organism records alone, because they cannot be told apart from item-77/78 records without links.
- **Risk:** the ETL coded only the organism and specimen, without item 82 "Infectious agent carrier".
- **Conf:** medium.

## s3_70 Non-prosthetic surgery < 12 months (item 63), T-WIN
- **Concepts:** SURG = << 4301351 Surgical procedure minus << {37204304, 40481840, 1242869, 4155973, 4004517} minus DEVP.
- **Attributes:** generic plus windows of 1 year or less. Procedures from index − 365 to the index date.
- **Risk:** endoscopic or ambulatory procedures under 4301351 that encode item 65.
- **Conf:** low to medium.

## s3_71 ICU admission < 12 months (item 62), T-WIN
- **Concepts:** << 4138933 Admission to intensive care unit (Observation domain, procedure class).
- **Rep:** generic plus windows of 1 year or less; also the concept as an observation, or as PROCEDURE_OCCURRENCE, at any date.
- **Risk:** low, because the DD has no current-episode ICU item.
- **Conf:** medium.

## s3_72 "MDRO colonisation" (ROWS: any colonisation record from index − 365 to the index date)
- **Rep:** as s3_69, with all branches dated from index − 365 to the index date, both limits included.
- **Alt:**
  - Rejected: item 86, because ROWS says it is not used.
- **Risk:** colonisation records the ETL dated at the ED date are still inside the window. That is consistent with ROWS.
- **Conf:** medium.

## s3_73 Prosthetic valve (item 72), T-DEV
- **Concepts:**
  - devices: << 4102679 Cardiac valve prosthesis;
  - procedures and findings: << 4145884 Prosthetic replacement of heart valve, << 42538119 Transplanted heart valve present (the target of ICD-10 Z95.2);
  - sources: 3558892, 3558910, 35225415, 45542495.
- **Conf:** medium.

## s3_74 Permanent haemodialysis (item 66), T-DEV without devices
- **Concepts:** << {4120120 Hemodialysis, 40480136 Dependence on hemodialysis} ∪ = 4019967 Dependence on renal dialysis (the target of Z99.2) ∪ = 4146536 Renal dialysis; source = 761997 History of hemodialysis.
- **Risk:** the generic dialysis concepts given to a PD patient.
- **Conf:** medium to high.

## s3_75 Peritoneal dialysis (item 67)
- **Concepts:** << {4324124 Peritoneal dialysis, 40482357 Dependence on PD}; source = 600783.
- **Conf:** medium to high.

## s3_76 Nasogastric tube (item 70), T-DEV
- **Concepts:** device << 4063122; procedure << 4227418 Insertion of NG tube; source 3558950.
- **Conf:** medium.

## s3_77 Ventriculoperitoneal shunt (item 71), T-DEV
- **Concepts:** device << 4107114; procedures << {4003037 Creation of CSF shunt, 40492327 Drainage of CSF (the target of Z98.2)}; sources 3586481, 3558896, 35225434.
- **Conf:** medium.

## Site of infection (item 45), T-SITE; rows s3_79 to s3_90
| Row | Set | Concepts | Conf |
|---|---|---|---|
| s3_79 Urinary | S4 | << {81902 UTI, 4311853 Upper UTI, 198199 Pyelonephritis, 195588 Cystitis} | medium |
| s3_80 Pulmonary | S1 | << {4175297 LRTI, 4028389, 255848 Pneumonia} | medium |
| s3_81 Unknown | complement | cohort persons with no ED-episode record in S1 ∪ … ∪ S11 (defined exactly as in the 11 rows) | medium |
| s3_82 Intra-abdominal | S2 | << {4028062 Infectious disease of abdomen, 196152 Peritonitis, 201901 Abscess of liver} minus the ancestors of all other sets and << 4291005 Viral hepatitis (all 90 concepts lie under 4028062) | medium |
| s3_83 Biliary | S3 | << {3655135, 195856 Cholangitis, 192956 Cholecystitis} | medium |
| s3_84 Skin and soft tissue | S6 | << {4320030 Soft tissue infection, 201093, 435613 Cellulitis, 4029043} | medium |
| s3_85 Venous catheter | S8 | << {4258835 Infection associated with catheter, 4181811, 4149606, 42537216 CRBSI, 1077006} minus << S4, S7 ancestors, 4028062, 196152 | low |
| s3_86 ENT | S9 | << {4181583 URTI, 4044878, 4226263 Pharyngitis, 4283893 Sinusitis, 372328 Otitis media} | medium |
| s3_87 Cardiovascular | S5 | << {4028265, 4119460, 441589 Endocarditis} minus << S8 ancestors | medium |
| s3_88 Osteoarticular | S10 | << {72410 Infection of bone, 141663, 4180167, 4262590} | medium |
| s3_89 CNS | S7 | << {4028070, 435785 Meningitis} | medium |
| s3_90 Obstetric-gynaecological | S11 | << {4129391, 4193988 Genital infection, 4060296, 199067, 4102318 Puerperal sepsis, 4200518 Infection of uterus, 4302765, 4021397} | medium |

- **Alt:**
  - Covered: the infection as a condition, as an observation question, or as the value of Diagnosis or Problem attributes or "Source of infection".
  - Rejected:
    - anatomical-site concepts as values (G12);
    - HIST attributes, which belong to item 75;
    - the generic "Infectious disease", which is counted as Unknown.
- **Risk:**
  - the generic "catheter-associated infection" concept for a urinary catheter infection is assigned to Urinary;
  - male genital infections (for example prostatitis) are assigned to obstetric-gynaecological if the ETL used the genital-infection subtree for urinary sepsis. That is unlikely, because each category maps to one fixed concept.
- **Basis:** DD item 45, ROWS (one site per patient), G3, G6, G11.
