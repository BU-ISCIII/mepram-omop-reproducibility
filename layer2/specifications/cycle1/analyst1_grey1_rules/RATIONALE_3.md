# RATIONALE, part 3: rows s3_66 to s3_90

Device template (s3_67, s3_73 to s3_77): PROCEDURE_OCCURRENCE, DEVICE_EXPOSURE, OBSERVATION attribute (non-negated)
and history rows (1340204 or 40770405 with the item as value); no time window. Basis common to these rows: E1, E4, E5;
CDM PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE; the vocabulary maps "X in situ" findings to 1340204 History of event with
the insertion procedure as value (VOCABULARY_LOG).

Site template (s3_79 to s3_90): CONDITION_OCCURRENCE or non-negated OBSERVATION records in the index episode (G2: dated
on or after the index date in a visit starting on or after it, or without visit and dated on the index date). History
rows are not used (item 45 is the source of the current episode). Basis common to these rows: E1, E5, E10, E11; CDM
CONDITION_OCCURRENCE. A patient may appear in more than one site row if the ETL recorded several; no ranking is applied
because the CDM holds no "main site" field (E6).

## s3_66 MDRO infection < last 12 months
- Representation: (1) a previous-infection record (s3_61 set; condition, non-negated observation or history row) dated
  before the index date that is itself an MDRO record (G10) or is linked to one (G6: event fields, FACT_RELATIONSHIP,
  EPISODE_EVENT; up to two hops, never through a visit), the MDRO record also dated before the index date; or (2) desc
  37016308 Infection caused by multi drug resistant bacteria as a condition or history value dated before the index
  date.
- Alternatives: any MDRO record before the index date without a link to an infection rejected (it cannot be told from a
  colonisation MDRO flag, item 86; E8); linking by date rejected (E8).
- Basis: rows.csv (item 79 Yes and item 74 strictly before the index date); E8, E11; G6, G10.
- Main risk: the MDRO flag stored without any link to the infection, or more than two hops away; the dates of the
  previous-infection records set to the recording date instead of item 74.
- Confidence: low.

## s3_67 Urinary catheter
- Representation: device template; devices desc 4070667 Urinary catheter, 4035421 Indwelling urinary catheter, 4145656
  Indwelling urethral catheter; procedures desc 36715149 Introduction of urinary catheter, 4257824 Insertion of catheter
  into urinary bladder ("Urinary catheter in situ" maps to 1340204 with value 36715149).
- Alternatives: none rejected beyond G4.
- Basis: common basis.
- Main risk: a suprapubic or nephrostomy catheter coded outside the set.
- Confidence: medium.

## s3_68 Prosthetic surgery < last 12 months
- Representation: PROCEDURE_OCCURRENCE or history rows with desc 37204304 Implantation procedure minus desc of the
  valve, VP shunt, venous and urinary catheter, nasogastric tube and dialysis sets and 4164278 Catheterization (they
  belong to items 66 to 72). Hip and knee replacements were checked to be descendants of 37204304; the deprecated
  "Implantation of prosthetic device" maps to 37204304.
- Alternatives: 40481840 Arthroplasty rejected (includes non-prosthetic arthroplasty).
- Basis: E1, E4, E7; G3; VOCABULARY_LOG.
- Main risk: item 64 coded with a generic surgical concept (then counted in s3_70, not here).
- Confidence: low.

## s3_69 Colonisation < last 12 months
- Representation: OBSERVATION with attribute desc 4280828 Carrier of infectious organism, non-negated; or history rows
  with that value; or an organism record (value in desc 4259632 Organism) linked in one or two hops (G6, not through a
  visit) to a carrier observation whatever its answer (item 85 filled even when item 82 is No). No date restriction.
- Alternatives: any culture with an organism outside the episode rejected (cannot be told from previous infections; E8).
- Basis: rows.csv; data dictionary items 82 to 85; E3, E5, E8, E11.
- Main risk: colonisation stored only as a culture without the carrier observation or a link to it.
- Confidence: medium.

## s3_70 Non-prosthetic surgery < last 12 months
- Representation: PROCEDURE_OCCURRENCE or history rows with desc 4301351 Surgical procedure minus desc 37204304
  Implantation procedure, 37204303 Insertion procedure, 4004517 Ambulatory surgery, 4164278 Catheterization and the
  valve, VP shunt, catheter, nasogastric tube and dialysis sets ("History of surgery" maps to 1340204 with value
  4301351, included).
- Alternatives: keeping insertions rejected (they are device items).
- Basis: E1, E4; G3.
- Main risk: prosthetic surgery coded as the generic 4301351 is counted here.
- Confidence: medium.

## s3_71 ICU admission < last 12 months
- Representation: OBSERVATION with attribute desc 4138933 Admission to intensive care unit (non-negated) or history
  rows with that value.
- Alternatives: ICU visit_detail rejected (no date; E7).
- Basis: E1, E3, E4, E5.
- Main risk: a custom or broader admission concept.
- Confidence: medium.

## s3_72 MDRO colonisation < last 12 months
- Representation: the colonisation records of s3_69, each dated by its own date (carrier observation, history row or
  linked organism record), kept when the date is from index - 365 days to the index date, both included. The MDRO flag
  is not used.
- Alternatives: requiring an MDRO flag rejected (rows.csv says item 86 is not used; E11).
- Basis: rows.csv; E6 (dates are not taken from neighbouring records), E11.
- Main risk: item 81 stored on a record other than the one counted, or recording dates used instead of item 81.
- Confidence: low.

## s3_73 Prosthetic cardiac valve
- Representation: device template; desc 4145119 Heart valve replacement, 4165384 Implantation of heart valve prosthesis
  or synthetic device, 4102679 Cardiac valve prosthesis, 4014682 Prosthetic valve, 42538119 Transplanted heart valve
  present.
- Alternatives: none rejected beyond G4.
- Basis: common basis.
- Main risk: transcatheter valve implantation coded outside the set.
- Confidence: medium.

## s3_74 Permanent haemodialysis
- Representation: device template; desc 4120120 Hemodialysis, 46273700 Maintenance hemodialysis, 40480136 Dependence on
  hemodialysis; 4019967 Dependence on renal dialysis (exact).
- Alternatives: desc 4019967 rejected (it contains peritoneal dialysis dependence).
- Basis: common basis.
- Main risk: a peritoneal dialysis patient coded with the generic 4019967 is counted here.
- Confidence: medium.

## s3_75 Peritoneal dialysis
- Representation: device template; desc 4324124 Peritoneal dialysis, 4080169 Continuous ambulatory peritoneal dialysis,
  40482357 Dependence on peritoneal dialysis.
- Alternatives: none rejected.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_76 Nasogastric tube
- Representation: device template; desc 4063122 Nasogastric tube, 4227418 Insertion of nasogastric tube
  ("Nasogastric tube in situ" maps to 1340204 with value 4227418).
- Alternatives: gastrostomy tubes not added (a different device; E7).
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_77 Ventriculoperitoneal shunt
- Representation: device template; desc 4107114 Ventriculoperitoneal shunt (device), 4188466 Ventriculoperitoneal shunt
  (procedure) ("Ventriculoperitoneal shunt in situ" maps to 1340204 with value 4188466).
- Alternatives: none rejected.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_79 Urinary
- Representation: site template; desc 81902 Urinary tract infectious disease (includes pyelonephritis) and desc 195588
  Cystitis (not under an infection concept in SNOMED).
- Alternatives: none rejected.
- Basis: common basis; VOCABULARY_LOG.
- Main risk: prostatitis coded as the site (outside the set).
- Confidence: medium.

## s3_80 Pulmonary
- Representation: site template; desc 4175297 Lower respiratory tract infection, 4028389 Infectious disease of lung,
  255848 Pneumonia.
- Alternatives: none rejected.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_81 Unknown
- Representation: site template; exact 432250 Infectious disease and 432545 Bacterial infectious disease.
- Alternatives: descendants rejected (they name a site or agent); 132797 Sepsis rejected (present for all Sepsis+
  patients); 4328373 Pyrexia of unknown origin rejected (not an item 45 value).
- Basis: common basis; E1.
- Main risk: the ETL may code "unknown site" with a concept not tested here, or record a generic infection next to a
  specific site.
- Confidence: low.

## s3_82 Intra-abdominal
- Representation: site template; desc 4028062 Infectious disease of abdomen minus desc of the urinary (81902, 195588),
  biliary (3655135, 195856), obstetric-gynaecological (4193182, 4129391, 433823) and venous catheter (4181811, 1077006,
  4326841) sets, 4291005 Viral hepatitis (comorbidity item 26) and 4258835.
- Alternatives: keeping biliary and hepatitis rejected (biliary infection 3655135 and viral hepatitis are descendants
  of 4028062 in this vocabulary).
- Basis: common basis; G3; VOCABULARY_LOG.
- Main risk: an intra-abdominal infection coded with a non-infectious concept (for example appendicitis or
  diverticulitis outside 4028062).
- Confidence: medium.

## s3_83 Biliary
- Representation: site template; desc 3655135 Infection of biliary tract and desc 195856 Cholangitis (not under an
  infection concept).
- Alternatives: cholecystitis not added (an inflammatory disorder in SNOMED; E7).
- Basis: common basis.
- Main risk: acute cholecystitis coded as the site.
- Confidence: medium.

## s3_84 Skin and soft tissue
- Representation: site template; desc 4320030 Soft tissue infection, 201093 Infection of skin and/or subcutaneous
  tissue.
- Alternatives: none rejected.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_85 Venous catheter
- Representation: site template; desc 4181811 Infection of vascular catheter, 1077006 Localized infection associated
  with central venous catheter, 4326841 Infection of central venous catheter exit site, plus 4258835 Infection
  associated with catheter (exact; its descendants include urinary catheter infections).
- Alternatives: desc 4258835 rejected (see above).
- Basis: common basis; G3.
- Main risk: the ETL may code the site as bacteraemia or sepsis without the catheter concept.
- Confidence: medium.

## s3_86 Ear, nose and throat
- Representation: site template; desc 4181583 Upper respiratory infection, 4044878 Infection of ear.
- Alternatives: none rejected.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_87 Cardiovascular
- Representation: site template; desc 4028265 Infectious disease of cardiovascular system minus desc of the venous
  catheter set and 4258835 (row s3_85). Sepsis and septic shock were checked not to be descendants of 4028265.
- Alternatives: none rejected.
- Basis: common basis; G3.
- Main risk: endocarditis coded outside the infectious hierarchy.
- Confidence: medium.

## s3_88 Osteoarticular
- Representation: site template; desc 4193176 Musculoskeletal infective disorder, 72410 Infection of bone, 4262590
  Infective arthritis, minus desc of the skin and soft tissue set (row s3_84).
- Alternatives: none rejected.
- Basis: common basis; G3.
- Main risk: low.
- Confidence: medium.

## s3_89 Central nervous system
- Representation: site template; desc 4028070 Infectious disease of central nervous system.
- Alternatives: none rejected.
- Basis: common basis.
- Main risk: low.
- Confidence: medium.

## s3_90 Obstetrics-gynaecological
- Representation: site template; desc 4193182 Female genital infection, 4129391 Female genital tract infection, 433823
  Infectious disease in mother complicating pregnancy, childbirth AND/OR puerperium.
- Alternatives: male genital infections not added (the item is obstetric-gynaecological).
- Basis: common basis.
- Main risk: low.
- Confidence: medium.
