# Rationale, part 3: rows s3_59 to s3_90

Templates T1 and T2 are defined in RATIONALE_2.md. The rules G1–G13 are in ASSUMPTIONS.md.

## Erratum to RATIONALE_2.md

In the s3_19 entry, "desc(4029048?) 'Disorder of skin'" is wrong: 4029048 is *Quetiapine fumarate*. The rejected alternative is 4317258 *Disorder of skin*. No SQL uses either id.

## Shared templates for risk factors

### H: history of an event (E4, G7)
- OBSERVATION with a history attribute in observation_concept_id and the event in value_as_concept_id. The qualifier must not be negative.
- **Attribute sets.** The OMOP Extension "History of event" concepts form two time-window chains under 1340204:
  - "within …": 1340219 10 y ⊃ 1340225 5 y ⊃ 1340224 3 y ⊃ 1340218 1 y ⊃ 1340226 6 m ⊃ 1340222 3 m ⊃ 1340220 2 m ⊃ 1340216 1 month ⊃ 1340223 3 w ⊃ 1340221 2 w ⊃ 1340217 1 w;
  - "longer than …": under 1340206 *History of event longer than 1 week ago*.
  
  Which attributes a row accepts:
  - "< 12 months", when a competing 1-month item exists (admissions): {1340204, 1340219, 1340225, 1340224, 1340218}.
  - "< last month": desc(1340216).
  - Items with no competing window (ICU, surgery, prosthetic surgery, ambulatory procedures): desc(1340204) minus desc(1340206) ("hat").
  - Device and dialysis items, which are states with no window: desc(1340204) plus the diagnosis attributes of T1.
- **Direct branch.** OBSERVATION with the event as observation_concept_id, not negated (G6). This is the question/answer form of a Yes/No item (E3).
- **Procedure branch.** PROCEDURE_OCCURRENCE inside the window [index_date − N, index_date], where N = 365 or 31. The record must not belong to the presenting episode: it is dated before the index date, or it has no visit, or its visit is not an ED-episode visit (E10). This branch exists because some ETLs turn a "previous surgery" item into a procedure record.

Rejected for all rows: rebuilding previous admissions or surgeries from VISIT_OCCURRENCE or PROCEDURE_OCCURRENCE dates alone (E8). The eCRF items are Yes/No without dates.

### D: device or dialysis status (no time window)
A person counts if any of these holds:
- a DEVICE_EXPOSURE with the device in the set;
- a PROCEDURE_OCCURRENCE with the insertion or procedure in the set;
- a non-negated OBSERVATION with either concept as attribute;
- an OBSERVATION with either concept as value under a history or diagnosis attribute (3001062, 4160039, 3027027, 4234469, 46234711, 4206460, 46234706).

### S: site of infection of the ED episode (item 45, one site per patient)
- **Records:**
  - CONDITION_OCCURRENCE in scs;
  - non-negated OBSERVATION with the concept in scs;
  - OBSERVATION with the value in scs under a non-history diagnosis or complaint attribute.
  
  scs = desc of the site ancestors below, minus desc(439727 HIV, 4267414 AIDS, 194984 *Disease of liver*, 438112 *Neoplastic disease*, 4280828 *Carrier of infectious organism*). These are comorbidity or colonisation items.
- **ED context (G2, E10):**
  - the record is dated on or after the index date;
  - it is linked to an ED-episode visit or has no visit;
  - records with no visit are used only when the person has no visit-linked site record.
- **Site of a record:** the site whose ancestor is closest (min_levels_of_separation). Ties are broken by this priority: biliary 1, urinary 2, venous catheter 3, CNS 4, cardiovascular 5, SSTI 6, osteoarticular 7, ENT 8, obstetric-gynaecological 9, pulmonary 10, intra-abdominal 11, unknown 12.
  - Records whose closest site is Unknown are dropped if they are sepsis, septic shock, bacteraemia or bloodstream infection: desc(132797, 196236, 132736 *Bacteremia*, 4331670 *Infection of bloodstream*). Those records describe the systemic picture, not a site.
  - When such concepts sit under a specific site (urosepsis, catheter-related bloodstream infection), they keep that site.
- **Site of the patient:** the record site with the best priority. A specific site beats "Unknown".
- **Site ancestors:**

| Code | Site | Ancestors |
|---|---|---|
| 1 | Pulmonary | 4175297 *Lower respiratory tract infection*, 255848 *Pneumonia*, 4028389 *Infectious disease of lung*, 4307774 *Acute lower respiratory tract infection*, 4170143 *Respiratory tract infection* |
| 2 | Intra-abdominal | 4028062 *Infectious disease of abdomen*, 196152 *Peritonitis* |
| 3 | Biliary | 3655135 *Infection of biliary tract*, 4231827 *Infective cholangitis*, 195856 *Cholangitis* |
| 4 | Urinary | 81902 *Urinary tract infectious disease* |
| 5 | Cardiovascular | 4028265 *Infectious disease of cardiovascular system*, 4119460 *Infective endocarditis*, 441589 *Endocarditis* |
| 6 | SSTI | 4320030 *Soft tissue infection*, 201093 *Infection of skin and/or subcutaneous tissue*, 4029043 *Infection of skin*, 435613 *Cellulitis* |
| 7 | CNS | 4028070 *Infectious disease of central nervous system*, 435785 *Meningitis* |
| 8 | Venous catheter | 4181811 *Infection of vascular catheter*, 4258835 *Infection associated with catheter*, 1077006 *Localized infection associated with central venous catheter*, 4326841 *Infection of central venous catheter exit site* |
| 9 | ENT | 4181583 *Upper respiratory infection*, 4044878 *Infection of ear*, 4226263 *Pharyngitis*, 4283893 *Sinusitis*, 372328 *Otitis media* |
| 10 | Osteoarticular | 4193176 *Musculoskeletal infective disorder*, 72410 *Infection of bone*, 4262590 *Infective arthritis*, 141663 *Osteomyelitis* |
| 11 | Obstetric-gynaecological | 4193988 *Genital infection*, 4193182 *Female genital infection*, 4129391 *Female genital tract infection*, 433823 and 762465 (maternal infections), 199067 *Female pelvic inflammatory disease* |
| 12 | Unknown | 432250 *Infectious disease* (catch-all), 4328373 *Pyrexia of unknown origin* |

- **Why closest ancestor plus priority:** several SNOMED infections have more than one parent group. Examples: upper UTI and biliary infection both sit under 4028062 (abdomen); URI sits under 4170143 (respiratory). The closest ancestor recovers the eCRF category without text matching.

Rejected alternatives:
- The first site record by date. Rejected: there is no date order inside the ED episode.
- Text on condition_source_value. Rejected (E1).
- Counting several sites per patient. Rejected: rows.csv says "each patient has one site".

---

## s3_59 Hospital admission < last 12 months (item 60)
- **Representation:** template H.
  - Values: desc(8715 *Hospital admission*) ∪ {4205408 *Inpatient stay*, 4214577 *Inpatient care*, 45884746 *Hospitalization* (LOINC answer)}.
  - Attributes: {1340204, 1340219, 1340225, 1340224, 1340218}.
  - Direct OBSERVATION with the concept in that set, not negated, and with no "within 1 month" value or qualifier.
- **Alternatives:**
  - Accepting the descendants of 1340218. Rejected: they would absorb item 61 records (E11 keeps the items separate).
  - Inpatient VISIT_OCCURRENCE before the index date. Rejected: there are no dates in the item (E8).
- **Main risk:**
  - The ETL codes items 60 and 61 with the same generic attribute 1340204; the two rows then cannot be told apart.
  - The ETL records a direct observation for the current admission.
- **Confidence:** medium.

## s3_60 Antibiotics < last 3 months (item 89 filled)
- **Representation:**
  - DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id in desc(21602795 *ANTIINFECTIVES FOR SYSTEMIC USE*, ATC J). Item 89 is coded directly to ATC J, and the ATC class also reaches RxNorm drugs through CONCEPT_ANCESTOR.
  - Dated no later than index_date + 365.
  - "Previous" (G2): dated before index_date, OR linked to a visit outside the ED episode, OR without a visit while the person has antibiotic records linked to an ED-episode visit (those are the empirical antibiotics, item 92).
  - Plus H: a history observation with an ATC J value, under the same date limit.
- **Alternatives:**
  - Applying a 90-day window. Rejected by rows.csv ("the 3-month window is not re-checked").
  - Using drug_type_concept_id to separate previous from empirical prescriptions. Rejected: its values are not standardised for this purpose.
- **Main risk:** empirical and previous antibiotics both lack a visit and are both dated on or after the index date (a data-entry error in item 88). They are then not counted.
- **Confidence:** medium-high.

## s3_61 Infection < last 12 months (item 75 filled)
- **Representation:**
  - Concept set INF = desc(432250 *Infectious disease*, 4328373 PUO, 4258835, 4181811), minus desc(132797 Sepsis, 196236 Septic shock, 439727 HIV, 4267414 AIDS, 194984 Liver disease, 438112 Neoplasm, 4280828 Carrier).
  - A person counts if:
    - (a) there is a history observation whose value is in INF; or
    - (b) there is a CONDITION_OCCURRENCE, or a non-negated OBSERVATION, in INF that is "previous". That means it is linked to a non-ED visit, or it has no visit and is dated before the index date, or it has no visit while the person has ED-linked infection records, or it is linked to an ED-episode visit but dated before the index date.
  - No date limit (rows.csv).
- **Alternatives:** counting every infection record before the index date only. Rejected: previous-infection forms may carry the ED visit id, or no visit at all.
- **Main risks:**
  - A current-episode infection linked to the ED visit with a start date before index_date (for example the symptom-onset date) would count as previous.
  - A previous infection coded only as an organism or culture is not counted.
- **Confidence:** medium.

## s3_62 Hospital admission < last month (item 61)
- **Representation:** template H.
  - Values: the same admission set as s3_59.
  - Attribute in desc(1340216 *History of event within 1 month*).
  - Or a direct admission observation whose value or qualifier is in desc(1340216).
- **Main risk:** the ETL uses the generic 1340204 for item 61. The row then returns nobody.
- **Confidence:** medium-low.

## s3_63 Venous catheter (item 68)
- **Representation:** template D.
  - Devices: desc(4124377 *Venous catheter*) ∪ {4121349 *Vascular catheter*}.
  - Procedures: desc(4214115 *Catheterization of vein*), which includes PICC insertion 4322380.
- **Main risk:** a peripheral line placed in the ED and recorded as a procedure would count.
- **Confidence:** medium.

## s3_64 Other indwelling devices (item 73)
- **Representation:** a person counts if any of these holds:
  - a DEVICE_EXPOSURE with a generic device: 4169265 *Device*, 4223622 *Implant*, 4205702 *Prosthesis*, 4060422 *Catheter*, 4306146 *Tube*, 4139147 *Drain*;
  - any DEVICE_EXPOSURE that is not one of the named devices (venous catheter, urinary catheter, nasogastric tube, ventricular shunt, cardiac valve);
  - direct or history observations of the generic devices;
  - OBSERVATION 1340204 + value 37204304 *Implantation procedure*. This is where ICD-10 Z97.8 "presence of other devices" maps (Maps to + Maps to value).
- **Alternatives:** limiting to the generic list. Rejected: "other" means any device not covered by items 68–72.
- **Main risk:** devices recorded for other reasons, such as a prosthesis from item 64 or a dialysis catheter, would count.
- **Confidence:** medium-low.

## s3_65 Ambulatory invasive procedures < last month (item 65)
- **Representation:** template H with "hat" attributes.
  - Values: desc(4155973 *Outpatient procedure*, 4004517 *Ambulatory surgery*) ∪ {4044378 *Open approach*}. In this vocabulary, SNOMED "Invasive procedure" maps to 4044378.
  - Direct observation of the same concepts.
  - PROCEDURE_OCCURRENCE in desc(4155973, 4004517) within 31 days before the index date, outside the presenting episode.
- **Alternatives:** desc(1340216) only. Rejected: no competing item uses these values, so a generic attribute is accepted.
- **Main risk:** the ETL coded the item to a generic procedure concept that this set misses.
- **Confidence:** low-medium.

## s3_66 MDRO infection < last 12 months (item 79 = Yes, item 74 < index)
- **Representation:**
  - A flag record in MEASUREMENT, OBSERVATION or CONDITION_OCCURRENCE:
    - its concept, value name or source values match the MDRO pattern (G11); for example 37016308 *Infection caused by multi drug resistant bacteria*, 45770553 *Multidrug resistant organism*, 1621092 *Multi-resistant*, 36307673 *Multidrug-resistant organism (MDRO)*;
    - it is not negated and not "non-multi…";
    - it is dated strictly before index_date.
  - It must not be a carrier record, and no carrier record may sit within two links of it (G8). This excludes item 86.
  - It must be previous-infection evidence. Any one of these is enough:
    - it is itself an INF concept or has an INF value;
    - it has an infection, culture (desc(4189544), 3002619) or organism record within two links;
    - it shares an EPISODE with such a record. Episode co-membership is used only as positive evidence, never to exclude.
  - The current isolate's flag (item 98) is dated on or after index_date, so it is excluded.
- **Alternatives:** matching the flag to an infection by date. Rejected (E8).
- **Main risks:**
  - The ETL stores item 79 without any link and as a non-infection concept, so the flag is missed.
  - The ETL dates the flag at index_date instead of the item 74 date, so the flag is missed.
- **Confidence:** low-medium.

## s3_67 Urinary catheter (item 69)
- **Representation:** template D.
  - Devices: desc(4070667 *Urinary catheter*).
  - Procedures: desc(4257824 *Insertion of catheter into urinary bladder*, 4250000 *Urethral catheterization*).
- **Main risk:** a catheter inserted in the ED and recorded as a procedure would count.
- **Confidence:** medium.

## s3_68 Prosthetic surgery < last 12 months (item 64)
- **Representation:** template H with "hat" attributes.
  - Set P: desc(1242869 *Prosthetic arthroplasty of joint*) ∪ {40481840 *Arthroplasty*} ∪ standard Procedure concepts named "%prosthe%". Removed: names containing "valve", and desc(4145119 *Heart valve replacement*, 4165384 *Implantation of heart valve prosthesis…*), which belong to item 72.
  - Value 37204304 *Implantation procedure* counts only with a time-windowed attribute (not plain 1340204), because plain 1340204 + 37204304 is the Z97 mapping used for item 73.
  - Direct observation and PROCEDURE_OCCURRENCE within 365 days, as in template H.
- **Text use (G11):** "%prosthe%" may catch removal or adjustment of prostheses and dental prostheses.
- **Confidence:** medium-low.

## s3_69 Colonisation < last 12 months (item 85 filled)
- **Representation:** a carrier record counts if it is not negated, or if it is linked to an organism record (a measurement or observation with an organism value or concept). The row is keyed on item 85 (organism), not on item 82.
  - Carrier records: an OBSERVATION with concept in desc(4280828 *Carrier of infectious organism*), an OBSERVATION with that value under a history attribute, or a CONDITION_OCCURRENCE in desc(4280828).
  - No date limit.
- **Alternatives:** organism culture records dated before the index date. Rejected: they cannot be told apart from previous-infection cultures without the carrier record.
- **Main risk:** colonisation stored only as a culture plus organism, with no carrier concept.
- **Confidence:** medium.

## s3_70 Non-prosthetic surgery < last 12 months (item 63)
- **Representation:** template H with "hat" attributes, plus the direct and procedure branches.
  - Value set: desc(4301351 *Surgical procedure*), minus:
    - set P;
    - desc(4004517 ambulatory surgery, 4155973 outpatient procedure);
    - transplants desc(4300185, 4120445, 37154552, 4322471);
    - desc(4188466 *Ventriculoperitoneal shunt*) and heart-valve procedures desc(4145119, 4165384);
    - catheter, tube and dialysis procedures desc(4214115, 4322380, 4257824, 4250000, 4227418, 4032243, 4120120, 4324124);
    - the exact concepts 37204304 and 40492327, which other items use.
- **Why the removals:** each removed branch is an eCRF item of its own (G4).
- **Main risk:** the ETL uses 4301351 with plain 1340204 for both items 63 and 64. Both rows then match, and s3_68 misses.
- **Confidence:** medium-low.

## s3_71 ICU admission < last 12 months (item 62)
- **Representation:** template H with "hat" attributes.
  - Values: desc(4138933 *Admission to intensive care unit*) ∪ {45877945 (LOINC answer)}.
  - Direct observation of the same concepts.
  - 4138933 is not a descendant of 8715, so this row and s3_59 do not overlap.
- **Main risk:** the ETL codes the ICU stay as a visit or visit_detail.
- **Confidence:** medium.

## s3_72 MDRO colonisation < last 12 months (date rule only)
- **Representation:** any carrier record (same three forms as s3_69, negated ones included) dated from index_date − 365 to index_date, both inclusive. The date is observation_date or condition_start_date (item 81).
- **Item 86 not used:** rows.csv says so.
- **Main risk:** the ETL puts the colonisation date only on the linked culture record.
- **Confidence:** medium.

## s3_73 Prosthetic cardiac valve (item 72)
- **Representation:** template D.
  - Devices: desc(4102679 *Cardiac valve prosthesis*, 4014682 *Prosthetic valve*).
  - Procedures: desc(4145119, 4165384).
  - Observation 42538119 *Transplanted heart valve present*, which is where ICD-10 Z95.2 maps, used directly or as a value.
- **Confidence:** medium.

## s3_74 Permanent haemodialysis (item 66)
- **Representation:** template D, plus CONDITION_OCCURRENCE and LOINC answers.
  - Set: desc(4120120 *Hemodialysis*, 40480136 *Dependence on hemodialysis*, 46273700 *Maintenance hemodialysis*) ∪ {4019967 *Dependence on renal dialysis*, 4146536 *Renal dialysis*, 4032243 *Dialysis procedure*, 45876925 *Hemodialysis* (LOINC answer), 36310349 *Renal Dialysis* (LOINC answer)}.
  - The LOINC answers are accepted under any attribute and in MEASUREMENT.
- **Main risks:**
  - The generic dialysis concepts (Z99.2 → 4019967) also catch peritoneal-dialysis patients.
  - Acute dialysis during the episode would count.
- **Confidence:** medium.

## s3_75 Peritoneal dialysis (item 67)
- **Representation:** as s3_74, with the set desc(4324124 *Peritoneal dialysis*, 40482357 *Dependence on peritoneal dialysis*) ∪ {45880237 *Peritoneal Dialysis* (LOINC answer)}.
- **Main risk:** peritoneal-dialysis patients coded only with generic dialysis concepts are missed here (they are counted in s3_74).
- **Confidence:** medium.

## s3_76 Nasogastric tube (item 70)
- **Representation:** template D.
  - Devices: desc(4063122 *Nasogastric tube*).
  - Procedures: desc(4227418 *Insertion of nasogastric tube*).
- **Confidence:** medium.

## s3_77 Ventriculoperitoneal shunt (item 71)
- **Representation:** template D, plus a history observation with value 40492327 *Drainage of cerebrospinal fluid*, which is where ICD-10 Z98.2 maps.
  - Devices: desc(4122288 *Ventricular shunt*).
  - Procedures: desc(4188466 *Ventriculoperitoneal shunt*).
- **Confidence:** medium.

## s3_79 Site: Urinary (code 4)
- **Representation:** template S, site 4, ancestor 81902. Upper UTI and pyelonephritis are closer to 81902 than to 4028062.
- **Confidence:** medium-high.

## s3_80 Site: Pulmonary (code 1)
- **Representation:** template S, site 1.
- **Main risk:** pneumonia recorded as a comorbidity or previous infection in the ED context would win over intra-abdominal.
- **Confidence:** medium-high.

## s3_81 Site: Unknown (code 12)
- **Representation:** template S, site 12. The patient's only site records are generic infection concepts or PUO, after the soft exclusions.
- **Main risk:** the ETL stores no record for "Unknown" (the row then misses), or maps it to a concept outside 432250 and 4328373.
- **Confidence:** low.

## s3_82 Site: Intra-abdominal (code 2)
- **Representation:** template S, site 2.
- **Main risk:** biliary or urinary concepts that are not under their own ancestors fall here.
- **Confidence:** medium.

## s3_83 Site: Biliary (code 3)
- **Representation:** template S, site 3 (highest priority on ties). Cholecystitis is assumed to sit under 3655135 *Infection of biliary tract*. If it does not, it lands in intra-abdominal.
- **Confidence:** medium.

## s3_84 Site: Skin and soft tissue (code 6)
- **Representation:** template S, site 6.
- **Confidence:** medium.

## s3_85 Site: Venous catheter (code 8)
- **Representation:** template S, site 8. Catheter-related bloodstream infection keeps site 8 even though it is a bloodstream infection.
- **Main risk:** the ETL maps the item to a generic "complication of catheter" concept with no infection parent.
- **Confidence:** medium-low.

## s3_86 Site: ENT (code 9)
- **Representation:** template S, site 9.
- **Confidence:** medium.

## s3_87 Site: Cardiovascular (code 5)
- **Representation:** template S, site 5.
- **Confidence:** medium.

## s3_88 Site: Osteoarticular (code 10)
- **Representation:** template S, site 10.
- **Confidence:** medium.

## s3_89 Site: Central nervous system (code 7)
- **Representation:** template S, site 7.
- **Confidence:** medium-high.

## s3_90 Site: Obstetrics-gynaecological (code 11)
- **Representation:** template S, site 11.
- **Main risk:** male genital infections (under 4193988) are also counted. They are rare in this cohort.
- **Confidence:** medium.
