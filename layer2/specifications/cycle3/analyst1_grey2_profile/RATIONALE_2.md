# RATIONALE, part 2 of 2 (rows s3_34 to s3_90)

The shared building blocks (Descendants, NN, HX, IX, LK, NEG) are defined at the top of RATIONALE_1.md.

## Comorbidity rows (s3_34 to s3_50): common design
- **Representation.** A person counts if any one of these exists:
  - a CONDITION_OCCURRENCE with condition_concept_id in the set, at any date and any status;
  - an NN OBSERVATION with observation_concept_id in the set;
  - an HX OBSERVATION whose value_as_concept_id is in the set.
- **Alternatives.**
  - I rejected restricting to dates before IX. Comorbidities are often recorded on the ED date, and the items carry no date (E11, E6).
  - I rejected restricting to status "history". The CDM has no such status, and E4 sends history to OBSERVATION, which the HX branch covers.
- **Rests on:** E1, E3, E4, E5, E11.
- **Main risk:** a condition diagnosed only in the current episode, such as acute heart failure, is counted as a comorbidity.

## s3_34 Diabetes
- **Set:** 201820 Diabetes mellitus + descendants, which covers both item values ("without" and "with target organ damage").
- **Confidence:** high.

## s3_35 Immunosuppression
- **Set:** 4242843 Immunosuppression, 4153516 Patient immunocompromised and 433740 Immunodeficiency disorder, each + descendants. The 432250 Infectious disease subtree is taken out; this removes HIV/AIDS, which has its own row, and adenovirus-type entries.
- **Alternative rejected:** inferring immunosuppression from immunosuppressive drugs. The item is a recorded answer (E7, E11).
- **Confidence:** medium.

## s3_36 Neoplasia (solid)
- **Set:** 438112 Neoplastic disease + descendants, minus the 432571 Malignant lymphoma and 317510 Leukemia subtrees (rows s3_45 and s3_46).
- **Risk:** 438112 also contains benign and some non-lymphoma haematological neoplasms (e.g. myeloma), which would be counted. I kept the broad set so that the ETL's choice of a generic "neoplasm" concept is still found.
- **Confidence:** medium.

## s3_37 Chronic kidney disease
- **Set:** 46271022 Chronic kidney disease + descendants.
- **Confidence:** high.

## s3_38 Congestive heart failure
- **Set:** 316139 Heart failure + descendants.
- **Confidence:** high.

## s3_39 Chronic lung disease
- **Set:** 4186898 Chronic lung disease and 255573 Chronic obstructive pulmonary disease, + descendants, plus 4063381 Chronic disease of respiratory system (self).
- **Confidence:** medium-high.

## s3_40 Cerebrovascular disease
- **Set:** 381591 Cerebrovascular disease + descendants.
- **Confidence:** high.

## s3_41 Peripheral vascular disease
- **Set:** 321052 Peripheral vascular disease + descendants.
- **Confidence:** high.

## s3_42 Dementia
- **Set:** 4182210 Dementia + descendants.
- **Confidence:** high.

## s3_43 Liver disease
- **Set:** 194984 Disease of liver and 4212540 Chronic liver disease, + descendants.
- **Note:** both item values (mild; moderate or severe) count. Infections of the liver are not taken out, so viral hepatitis counts as liver disease.
- **Confidence:** medium-high.

## s3_44 Myocardial infarction
- **Set:** 4329847 Myocardial infarction + descendants, which includes 314666 Old myocardial infarction.
- **Confidence:** high.

## s3_45 Lymphoma
- **Set:** 432571 Malignant lymphoma + descendants.
- **Confidence:** high.

## s3_46 Leukaemia
- **Set:** 317510 Leukemia + descendants.
- **Confidence:** high.

## s3_47 Collagenopathy
- **Set:** 255334 Collagen disease, 4179877 Autoimmune connective tissue disorder and 4134867 Mixed collagen vascular disease, each + descendants.
- **Risk:** the boundary of "collagenopathy" is not clear-cut.
- **Confidence:** medium.

## s3_48 Peptic ulcer
- **Set:** 4027663 Peptic ulcer + descendants.
- **Confidence:** high.

## s3_49 AIDS
- **Set:** 4267414 AIDS and 439727 Human immunodeficiency virus infection, + descendants.
- **Risk:** HIV infection without AIDS is counted. Charlson-style CRF items usually mean HIV/AIDS together, so I kept both.
- **Confidence:** medium.

## s3_50 Hemiplegia
- **Set:** 374022 Hemiplegia + descendants.
- **Confidence:** high.

## qSOFA rows (s3_54 to s3_57)
- **Representation.**
  - Records come from MEASUREMENT or OBSERVATION, using value_as_number.
  - They qualify through the concept (1616732 Quick SOFA score, LOINC; 506600 qSOFA, SNOMED) or through the source concept (506601 qSOFA score, non-standard, E2; or 1616732 or 506600).
  - Each person gets one value. Records with a standard concept come first, then the record nearest IX, then the lowest record id.
  - The rows filter that value: = 0, = 1, = 2 and >= 3. The last can only be 3, since qSOFA cannot exceed 3.
- **Alternative rejected:** computing qSOFA from respiratory rate, systolic blood pressure and mental status. The item is the recorded score (E11, E7).
- **Rests on:** E1, E2, E11.
- **Risk:** the score could be stored as value_as_concept_id, for example as LOINC answers, and would then be missed.
- **Confidence:** medium-high.

## Previous risk factors for MDRO: common design
- **Answers recorded as history:** read through HX (E4). The 12-month items use 1340218 History of event within 1 year, 1340204 History of event and 4214956. The 1-month items use 1340216 within 1 month, 1340217 within 1 week, 1340221 within 2 weeks and 1340223 within 3 weeks.
- **Dated records:** OBSERVATION, PROCEDURE_OCCURRENCE or DEVICE_EXPOSURE records are counted when they fall in the item's window relative to IX (E11).
- **Repeatable forms (s3_60, s3_61, s3_66, s3_69, s3_72):** these follow their own date rules from rows.csv.

## s3_59 Hospital admission < 12 months
- **Representation.** Any one of:
  - HX (12-month attributes) with value 8715 Hospital admission + descendants;
  - an NN OBSERVATION 3019044 History of Hospitalization (LOINC);
  - an NN OBSERVATION 8715 + descendants dated within [IX-365, IX].
- **Alternative rejected:** earlier inpatient VISIT_OCCURRENCEs. A study CRF does not hold the earlier encounters themselves (E7), and the item is a recorded answer.
- **Risk:** the current admission, if recorded as an 8715 observation dated on IX, would count.
- **Confidence:** medium.

## s3_60 Antibiotics < last 3 months
- **Representation.**
  - HX with value in ATC 21602795 Antiinfectives for systemic use + descendants (RxNorm via CONCEPT_ANCESTOR), with observation_date <= IX+365.
  - Or DRUG_EXPOSURE in the same set, with start <= IX+365. The start must be before IX, or after IX in a visit other than the index visit.
  - These limits follow the definition: only records more than 365 days after admission are dropped, and the 3-month window is not re-checked.
- **Index-date exclusion:** exposures on the index date or in the index visit are left out. They are the empirical antibiotic treatment of the current episode, not a previous antibiotic (E10).
- **Alternatives:**
  - ATC J01 only was rejected: the form may hold antifungals or antivirals.
  - No date limit at all was rejected, because it would count the ED treatment.
- **Risks:**
  - A previous antibiotic whose date equals IX is lost.
  - ATC J also contains vaccines and immune sera.
- **Confidence:** medium-low.

## s3_61 Infection < last 12 months
- **Representation.** Any one of:
  - HX with value in the infection set;
  - a CONDITION_OCCURRENCE in the set with status 32906 Resolved condition or start < IX;
  - an EPISODE with episode_object_concept_id in the set and start < IX (E8).

  No other date limit applies, as the definition says.
- **Set:** 432250 Infectious disease and 4328373 Pyrexia of unknown origin, + descendants, minus the subtrees of 439727 HIV infection and 4291005 Viral hepatitis (chronic comorbidities) and of 132797 Sepsis and 196236 Septic shock (the current episode).
- **Risks:**
  - A previous sepsis episode is not counted.
  - Pyrexia of unknown origin is not strictly an infection.
  - A current-episode infection dated before IX would be counted.
- **Confidence:** medium-low.

## s3_62 Hospital admission < last month
- **Representation:** HX (1-month attributes) with value 8715 + descendants, or an NN OBSERVATION 8715 + descendants dated within [IX-30, IX-1].
- **Rests on:** E4, E11.
- **Confidence:** medium.

## s3_63 Venous catheter
- **Representation:** a DEVICE_EXPOSURE (any date) in 4124377 Venous catheter, 4179206 Central venous catheter or 4008499 Implantable venous catheter, + descendants; or HX with a value in that set.
- **Alternative rejected:** catheter-insertion procedures (E7).
- **Risk:** a line placed in the ED and recorded as a device would count.
- **Confidence:** medium.

## s3_64 Other indwelling devices
- **Representation:**
  - a DEVICE_EXPOSURE whose concept is in none of the named device sets of s3_63, s3_67, s3_73, s3_76 and s3_77 (concept 0 included);
  - or HX with a value in the Device domain that is not in those sets.
- **Rests on:** E2 (unmapped devices stay as 0), E11.
- **Risk:** any unrelated device record counts.
- **Confidence:** low.

## s3_65 Ambulatory invasive procedures < last month
- **Set:** 4155973 Outpatient procedure and 4004517 Ambulatory surgery, + descendants, plus 4322976 Procedure (self only).
- **Representation:** HX with a value in the set, using the 1-month attributes plus 1340204; or a PROCEDURE_OCCURRENCE in the set dated within [IX-30, IX].
- **Risk:** the ETL may use a specific procedure concept that is not under these parents.
- **Confidence:** low.

## s3_66 MDRO infection < last 12 months
- **Representation.** A flag dated strictly before IX, as the definition requires. A flag is one of:
  - an NN OBSERVATION or a non-negated MEASUREMENT whose concept or value is in the MDR set;
  - a CONDITION_OCCURRENCE in 4249827 Infection caused by antimicrobial resistant bacteria, 44806682 Infection resistant to multiple antibiotics, 37016308 Infection caused by multi drug resistant bacteria or 4083965 Multiple-resistant S. aureus infection, + descendants.

  Excluded:
  - flags that are themselves carrier records;
  - flags linked within 1–2 LK hops to a carrier record (4280828 Carrier of infectious organism + descendants), because those belong to the colonisation form (E8).
- **MDR set:**
  - 37017134 Multidrug-resistant bacteria, 4249827, 44806682, 4083965, 1988251 and 21491103 (MDR gram-negative LOINC tests), and 3032808/3034634/3035240/3038950 (MDRO identified LOINC tests), each + descendants;
  - 36307673 Multidrug-resistant organism (MDRO) and 1621092 Multi-resistant (LOINC answers), and 4249826 Resistant bacteria.
- **Risk:** an MDRO answer on the infection form stored with no link and no date is lost.
- **Confidence:** low.

## s3_67 Urinary catheter
- **Set:** 4070667 Urinary catheter, 4035421 Indwelling urinary catheter and 4145656 Indwelling urethral catheter, + descendants, as DEVICE_EXPOSURE or HX value.
- **Confidence:** medium.

## s3_68 Prosthetic surgery < 12 months
- **Set:** 37204304 Implantation procedure and 40481840 Arthroplasty, + descendants. 4145119 Heart valve replacement is a descendant of 37204304.
- **Representation:** HX (12-month attributes) with a value in the set, or a PROCEDURE_OCCURRENCE in the set dated within [IX-365, IX].
- **Risk:** implantation also covers ports and pacemakers.
- **Confidence:** medium-low.

## s3_69 Colonisation < last 12 months
- **Representation.** Carrier records:
  - an OBSERVATION in 4280828 Carrier of infectious organism + descendants;
  - HX with a value in that set;
  - a CONDITION_OCCURRENCE in that set.

  A record counts only when the colonising organism is filled in, in one of three ways:
  - the value is in 4259632 Organism + descendants, with a non-negative qualifier;
  - the carrier concept is organism-specific (not 4280828, 1243997 or 1076330), checked with NN;
  - the record is NN and linked within 1–2 LK hops to an organism record (E8).

  There is no date limit, as the definition says.
- **Risk:** a generic carrier answer whose organism sits in an unlinked row is lost.
- **Confidence:** low-medium.

## s3_70 Non-prosthetic surgery < 12 months
- **Set:** 4301351 Surgical procedure + descendants, minus 37204304, 40481840, 4004517, 4155973, 4164278 Catheterization and 4145119 Heart valve replacement (each + descendants).
- **Representation:** HX (12-month attributes), or a PROCEDURE_OCCURRENCE dated within [IX-365, IX].
- **Risk:** a source-control procedure done on IX is counted.
- **Confidence:** low-medium.

## s3_71 ICU admission < 12 months
- **Representation:** HX (12-month attributes) with value 4138933 Admission to intensive care unit + descendants, or an NN OBSERVATION in that set dated within [IX-365, IX].
- **Alternative rejected:** VISIT_DETAIL ICU stays. These are history answers (E4, E7).
- **Confidence:** medium.

## s3_72 MDRO colonisation < 12 months
- **Representation:** any carrier record (as in s3_69: OBSERVATION, HX or CONDITION_OCCURRENCE) dated within [IX-365, IX], both limits included. As rows.csv says, the MDRO answer is not used.
- **Negation:** none is applied, because the definition counts any record of the form.
- **Risk:** a negated carrier record dated in the window is counted.
- **Confidence:** medium-low.

## s3_73 Prosthetic cardiac valve
- **Representation:** a DEVICE_EXPOSURE in 4102679 Cardiac valve prosthesis + descendants; an NN OBSERVATION in 42538119 Transplanted heart valve present + descendants; or HX with a value in either set.
- **Confidence:** medium.

## s3_74 Permanent haemodialysis
- **Representation.** Any one of:
  - an NN OBSERVATION in 40480136 Dependence on hemodialysis + descendants, or 4019967 Dependence on renal dialysis (self);
  - a PROCEDURE_OCCURRENCE in 4120120 Hemodialysis + descendants;
  - HX with a value in those sets;
  - an OBSERVATION with value 45876925 Hemodialysis (LOINC answer).
- **Risks:**
  - Acute dialysis during the admission is counted.
  - 4019967 does not tell haemodialysis from peritoneal dialysis.
- **Confidence:** medium.

## s3_75 Peritoneal dialysis
- **Representation:** as s3_74, with 40482357 Dependence on peritoneal dialysis, 4324124 Peritoneal dialysis and the answer 45880237 Peritoneal Dialysis.
- **Confidence:** medium.

## s3_76 Nasogastric tube
- **Set:** 4063122 Nasogastric tube + descendants, plus 4095054 Feeding tube (self), as DEVICE_EXPOSURE or HX value.
- **Confidence:** medium.

## s3_77 Ventriculoperitoneal shunt
- **Representation:** a DEVICE_EXPOSURE in 4107114 Ventriculoperitoneal shunt + descendants. For HX values, 40492327 Drainage of cerebrospinal fluid + descendants is also accepted.
- **Confidence:** medium.

## Site of infection rows (s3_79 to s3_90): common design
- **Representation.** A CONDITION_OCCURRENCE counts when all of these hold:
  - its start is on or after IX;
  - it belongs to the index visit, or has no visit and starts no later than one day after the end of the visit (or IX);
  - its status is not 32906 Resolved condition.
- **Overlapping sets:** where two site sets overlap, the overlap is given to one site only, as described per row.
- **Rests on:** E1, E10, E11 ("site of infection of the ED episode").
- **Alternatives rejected:**
  - An OBSERVATION "site of infection" attribute: there is no standard attribute concept for it (E7).
  - Choosing one site per patient by a priority order: the ETL holds one site per patient, so no order is needed.
- **Main risks:**
  - The site may be coded only through the organ system and not as an infection concept, for example "Pneumonia" versus "Lung disease".
  - A second infection diagnosis in the same visit gives two sites.

## s3_79 Urinary
- **Set:** 81902 Urinary tract infectious disease, 4220328 Lower urinary tract infectious disease, 4311853 Upper urinary tract infection, 195588 Cystitis and 198199 Pyelonephritis, + descendants.
- **Confidence:** high.

## s3_80 Pulmonary
- **Set:** 4175297 Lower respiratory tract infection, 255848 Pneumonia and 4028389 Infectious disease of lung, + descendants, plus 4170143 Respiratory tract infection (self; its descendants include upper airway infections, which belong to ENT).
- **Confidence:** high.

## s3_81 Unknown
- **Representation.** Explicit concepts, self only: 432250 Infectious disease, 432545 Bacterial infectious disease, 4327875 Infection of uncertain etiology and 44790687 Infection - uncertain origin, in the ED episode.
- **Fallback:** used only when no explicit concept exists in any ED episode and some site records do exist. It returns the persons with no site record of any other row (E6: unknown stays unknown, so absence is not used while the explicit form exists).
- **Risk:** a patient with a specific site and a generic "Infectious disease" record is counted in both rows.
- **Confidence:** low-medium.

## s3_82 Intra-abdominal
- **Set:** 4028062 Infectious disease of abdomen and 196152 Peritonitis, + descendants, minus the biliary (s3_83), urinary (s3_79) and gynaecological (s3_90) sets and 4291005 Viral hepatitis.
- **Confidence:** medium.

## s3_83 Biliary
- **Set:** 3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis and 198809 Acute cholecystitis, + descendants.
- **Risk:** non-infectious cholecystitis is counted.
- **Confidence:** medium-high.

## s3_84 Skin and soft tissue
- **Set:** 4320030 Soft tissue infection, 201093 Infection of skin and/or subcutaneous tissue, 4029043 Infection of skin and 435613 Cellulitis, + descendants, minus the venous catheter set (s3_85).
- **Confidence:** high.

## s3_85 Venous catheter
- **Set:** 4258835 Infection associated with catheter, 4149606 Infection of intravenous catheter and 42537043 CLABSI, + descendants. Also, self only: 1076394 Sepsis caused by central venous catheter in situ, 1077006 Localized infection associated with central venous catheter and 37395591 Line sepsis associated with dialysis catheter.
- **Exclusion:** the urinary set is taken out, because catheter-associated urinary tract infections sit under 4258835.
- **Confidence:** medium.

## s3_86 Ear, nose and throat
- **Set:** 4181583 Upper respiratory infection, 4044878 Infection of ear, 372328 Otitis media, 4283893 Sinusitis and 4226263 Pharyngitis, + descendants.
- **Confidence:** medium-high.

## s3_87 Cardiovascular
- **Set:** 4028265 Infectious disease of cardiovascular system and 441589 Endocarditis, + descendants, minus the venous catheter set.
- **Risk:** non-infective endocarditis is counted.
- **Confidence:** medium-high.

## s3_88 Osteoarticular
- **Set:** 72410 Infection of bone, 4262590 Infective arthritis and 141663 Osteomyelitis, + descendants, plus 4193176 Musculoskeletal infective disorder (self).
- **Confidence:** high.

## s3_89 Central nervous system
- **Set:** 4028070 Infectious disease of central nervous system and 435785 Meningitis, + descendants.
- **Risk:** non-infectious meningitis is counted.
- **Confidence:** high.

## s3_90 Obstetrics-gynaecological
- **Set:** 4193988 Genital infection, 4129391 Female genital tract infection, 199067 Female pelvic inflammatory disease and 4021397 Chorioamnionitis, + descendants.
- **Risk:** 4193988 also covers male genital infections (prostatitis, orchitis), which a clinician might classify as urinary.
- **Confidence:** medium.
