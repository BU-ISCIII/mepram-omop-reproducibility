# RATIONALE: rows s3_59 to s3_90

Abbreviations are those of RATIONALE_rows_a.md (desc, LA, NEG, ac). There are two more:
- **ah** = history attributes: desc(1340204 History of event), 3001062 History of Past illness (11349-8), 40770405 History of Procedure (67803-7). For drugs the set is 3021806 History of Medication use (8677-7) instead of 40770405; for admissions 3019044 History of Hospitalization (11337-3) is added.
- **Windows** = the "History of event within ..." children of 1340204 (OMOP Extension):
  - 1340216: 1 month
  - 1340217: 1 week
  - 1340218: 1 year
  - 1340220: 2 months
  - 1340221: 2 weeks
  - 1340222: 3 months
  - 1340223: 3 weeks
  - 1340226: 6 months

---

## Family hospital and ICU admissions (s3_59, s3_62, s3_71): shared parts
**Concept sets.**
- **hs (hospital):** desc of these roots, minus desc(4138933, 32037), so the hospital and ICU sets do not overlap (G4):
  - 8715 Hospital admission (32485007; Observation domain, SNOMED class Procedure);
  - 4205408 Inpatient stay (308540004);
  - 9201 Inpatient Visit;
  - 3019044 History of Hospitalization (11337-3).
- **ic (ICU):** desc of 4138933 Admission to intensive care unit (305351004) and 32037 Intensive Care. 4138933 lies under 4137915 Admission to department and 4322976 Procedure, not under 8715, so it has to be named on its own.

**Tables.** OBSERVATION only, in two branches:
- **Attribute branch:** an accepted history or window attribute in observation_concept_id, with value_as_concept_id in the set. The qualifier, number and string are not negated. No date condition.
- **Event branch:** observation_concept_id in the set, not negated (G7), dated inside the row window.

**Alternatives.** Rejected: earlier VISIT_OCCURRENCE rows.
- Items 60-62 are Yes/No flags with no date, so an ETL cannot build a visit row from them.
- The current episode's own inpatient stay would be miscounted.

**Basis.** E3, E4, E5, E6, E11; G6, G8.

**Shared risk.** The flag is stored with a question concept not in the lists, for example a local "Hospital admission in last 12 months" question with the answer Yes.

## s3_59 Hospital admission < last 12 months (item 60)
**Representation.**
- Attribute branch, with value in hs, under 1340218 (within 1 year) or the unwindowed 1340204, 3001062, 40770405, 3019044.
- Event branch: concept in hs, dated [index-365, index].

**Alternatives.**
- Rejected: windows longer than 1 year (such as "longer than 1 year").
- The shorter windows (1 week to 6 months) were not added to the attribute list. A record with a window of 1 month or less is item 61 (s3_62), which, if the eCRF is consistent, normally comes with item 60.

**Main risk.** Item 60 stored only with a short window would be missed here.

**Confidence.** medium.

## s3_62 Hospital admission < last month (item 61)
**Representation.**
- Attribute branch, with value in hs, under 1340216, 1340217, 1340221 or 1340223 only.
- Event branch: concept in hs, dated [index-31, index-1].

**Alternatives.** Rejected:
- the index date itself, because a record on that date cannot be told apart from item 60 (G8);
- unwindowed history attributes, which do not state a 1-month window.

**Main risk.** Item 61 stored with the same unwindowed attribute as item 60 would be missed.

**Confidence.** medium-low.

## s3_71 ICU admission < last 12 months (item 62)
**Representation.**
- Attribute branch, with value in ic, under any window up to 1 year (1340216, 1340217, 1340218, 1340220, 1340221, 1340222, 1340223, 1340226) or the unwindowed 1340204, 3001062, 40770405, 3019044.
- Event branch: concept in ic, dated [index-365, index].
- The ic set is unique to item 62, so every window up to 1 year is accepted.

**Alternatives.** Rejected: ICU visit rows (VISIT_OCCURRENCE 32037), for the same reasons as the family.

**Main risk.** ICU admission stored as a visit detail or care-site row is missed.

**Confidence.** medium.

## s3_60 Antibiotics < last 3 months (items 88-91)
**Representation.**
- **atc** = desc(21602795 ANTIINFECTIVES FOR SYSTEMIC USE, ATC 1st level J; classification concept). Through CONCEPT_ANCESTOR this includes the RxNorm drugs.
- **DRUG_EXPOSURE branch:** drug_concept_id in atc, or drug_source_concept_id in atc (G9: ATC codes as source). drug_exposure_start_date <= index + 365. The row must not have the item-92 signature (G15): route_concept_id null or 0, start on or after index, and start <= index + 1 or the row attached to the ED visit.
- **OBSERVATION branch:** desc(1340204), 3021806 or 3001062 with value_as_concept_id in atc. observation_date <= index + 365. Not negated.

**Alternatives.**
- Covered: a previous antibiotic (with route 4132161 Oral or 4171047 Intravenous) or without a route but dated before the index date.
- Rejected:
  - re-checking the 3-month window (rows.csv forbids it, E11);
  - restricting the set to J01: item 89 is coded on the whole J hierarchy.

**Basis.** E2, E11; G9, G15.

**Main risk.**
- If the ETL gives empirical antibiotics (item 92) a route or a date after index + 1 outside the ED visit, they are counted here.
- A previous antibiotic without a route, dated on the index date and attached to the ED visit, is left out.

**Confidence.** medium-low.

## s3_61 Infection < last 12 months (items 74-75)
**Representation.**
- **inf** = desc of these roots:
  - 432250 Infectious disease;
  - 4328373 Pyrexia of unknown origin (item 75 option 14);
  - 196152 Peritonitis and 195856 Cholangitis (named because their non-infectious forms may lie outside 432250).

  It then removes desc of:
  - 132797 Sepsis, 196236 Septic shock and 132736 Bacteremia (not item 75 syndromes, but index-episode diagnoses, items 46-47);
  - 4280828 Carrier of infectious organism (colonisation form);
  - 439727 HIV, 4267414 AIDS, 194984 Disease of liver, 4291005 Viral hepatitis, 4186898 and 4063381 chronic lung disease (comorbidities);
  - 438112 neoplasms.
- **Branches.** Any one is enough:
  - (a) an OBSERVATION with an ah attribute and value in inf, any date;
  - (b) a CONDITION_OCCURRENCE in inf with condition_status_concept_id 32906 Resolved condition, or outside the ED episode (G3);
  - (c) an OBSERVATION in inf (event shape, or ac with the value), outside the ED episode, not negated.
- No date restriction, as rows.csv says.

**Alternatives.** Rejected:
- a date window of 12 months (E11);
- counting infections inside the ED episode, which are item 45 (E10).

**Basis.** E4, E5, E10, E11; G3.

**Main risk.**
- An ETL that writes previous infections on the ED visit with no status cannot be told apart from the current episode.
- Infections of the current episode recorded more than one day before the index date, or on a different visit, are counted.

**Confidence.** medium-low.

---

## Family devices (s3_63, s3_64, s3_67, s3_73, s3_76, s3_77): shared parts
**Concept set.**
- Nearest-root classification (G4) over these roots:

| Row | Item | Roots (desc unless "level 0") |
|---|---|---|
| s3_63 | 68 | 4124377 Venous catheter (303728004); 4179206 Central venous catheter (52124006); 4121349 Vascular catheter (258623008) |
| s3_67 | 69 | 4070667 Urinary catheter (20568009); 4035421 Indwelling urinary catheter (23973005); 4145603 Urethral catheter (34759008) |
| s3_76 | 70 | 4063122 Nasogastric tube (17102003) |
| s3_77 | 71 | 4107114 Ventriculoperitoneal shunt, device (257354000); 4188466 Ventriculoperitoneal shunt, procedure (47020004); 40492327 Drainage of cerebrospinal fluid (447336008), level 0 |
| s3_73 | 72 | 4102679 Cardiac valve prosthesis (25510005); 4014682 Prosthetic valve (11358008); 42538119 Transplanted heart valve present (739026008) |
| s3_64 | 73 | 4223622 Implant; 4205702 Prosthesis; 4280677 Stent; 4139147 Drain; 4306146 Tube; 4060422 Catheter; 4169265 Device (49062001), level 0; LA 3968760 Presence of indwelling tubes (LA33522-6), level 0 |

- By the nearest-root rule, specific devices (venous or urinary catheters, NG tube, valve, shunt) go to their own items. Other catheters, tubes, drains, stents, implants and prostheses go to "Other indwelling devices".
- Laboratory devices are removed: desc(4205953 Specimen container, 4326824 Laboratory equipment, 618883 Blood culture bottle). The blood-culture workflow may put them in DEVICE_EXPOSURE.

**Tables.**
- DEVICE_EXPOSURE.device_concept_id.
- CONDITION_OCCURRENCE.condition_concept_id.
- OBSERVATION, not negated: event shape (for "presence of" findings such as 42538119), or value_as_concept_id in the set under ah or ac.
- s3_77 also reads PROCEDURE_OCCURRENCE (shunt and CSF drainage procedures).

**Time window.** None. Items 68-73 describe the patient's state at arrival, and the eCRF records no device inserted in the ED (E7).

**Alternatives.** Rejected:
- insertion procedures (4052413, 4227418, 4076762, 37156340) as proxies for the device. They lie only under 4322976 Procedure or 4164278 Catheterization (the surgery holding class), and an insertion does not mean the device is still in place.
- Unique Device Identifier matching.

**Basis.** E1, E3, E5, E7, E11; G4, G6.

**Shared risk.**
- A generic "Catheter" record with no subtype goes to s3_64, not to s3_63 or s3_67.
- Devices placed during the ED stay, if the ETL created any, are counted.

## s3_63 Venous catheter (item 68)
**Representation.** Per the family.

**Alternatives.** Arterial catheters are included only where they lie under 4121349 Vascular catheter. They are vascular access, and the item is not split.

**Main risk.** Peripheral venous cannulas recorded under "Cannula" are missed.

**Confidence.** medium.

## s3_64 Other indwelling devices (item 73)
**Representation.** Per the family. The generic 4169265 Device counts only as itself (level 0), not with its whole hierarchy.

**Alternatives.** Rejected: desc(4169265), which would take in every device (lab devices, dressings, drugs-in-device).

**Main risk.**
- Implant or prosthesis concepts that are not indwelling devices (dental, orthopaedic) are counted.
- Specific items (68-72) recorded with generic concepts land here.

**Confidence.** low-medium.

## s3_67 Urinary catheter (item 69)
**Representation.** Per the family.

**Alternatives.** Rejected: nephrostomy tubes and ureteral stents. Under the nearest-root rule they fall to s3_64, or to this row if they lie under a urinary-catheter root.

**Main risk.** Low.

**Confidence.** medium.

## s3_73 Prosthetic cardiac valve (item 72)
**Representation.** Per the family. Valve implantation procedures are not read: they are the surgery item.

**Alternatives.** "Presence of prosthetic heart valve" findings are covered where they lie under the roots (for example 42538119 for transplanted valves).

**Main risk.** A "Presence of prosthetic heart valve" finding outside these roots is missed.

**Confidence.** medium.

## s3_76 Nasogastric tube (item 70)
**Representation.** Per the family.

**Alternatives.** Rejected: gastrostomy (PEG) tubes, which go to s3_64.

**Main risk.** Low.

**Confidence.** medium.

## s3_77 Ventriculoperitoneal shunt (item 71)
**Representation.** Per the family, plus PROCEDURE_OCCURRENCE. CSF drainage is level 0 only, so its other descendants (lumbar drains) do not count.

**Alternatives.** Rejected: other CSF shunts (ventriculoatrial).

**Main risk.** A "Presence of VP shunt" finding outside the roots is missed.

**Confidence.** medium.

---

## Family surgery and procedures (s3_65, s3_68, s3_70): shared parts
**Concept set.**
- Nearest-root classification over these roots:
  - s3_70 (item 63): 4301351 Surgical procedure (387713003), desc.
  - s3_68 (item 64): 37204304 Implantation procedure (782902008), 4287998 Fitting of prosthesis (69406003), 40481840 Arthroplasty (442095009), 4165384 Implantation of heart valve prosthesis or synthetic device (47432005), all desc.
  - s3_65 (item 65): 4155973 Outpatient procedure (371883000) and 4004517 Ambulatory surgery (110468005), desc; 4322976 Procedure (71388002), level 0.
  - 'abs' (holding class, reported in no row): 4188466 VP shunt, 40492327 CSF drainage, 4146536 Renal dialysis, 4324124 Peritoneal dialysis, 4164278 Catheterization.
- The ancestor checks behind these placements:
  - 4004517 lies under 4301351, so as a level-0 root it goes to s3_65;
  - 4165384 and 40481840 lie under 4301351, so they go to s3_68;
  - 4287998 is not under 4301351;
  - the dialysis procedures and catheter insertions are kept out of the surgery rows by the holding class.

**Tables.**
- PROCEDURE_OCCURRENCE.procedure_concept_id, dated inside the row window.
- OBSERVATION event shape in the same window, not negated.
- OBSERVATION attribute branch: an accepted window or history attribute with value in the set, not negated, no date condition.

**Alternatives.** Rejected:
- telling prosthetic surgery apart through DEVICE_EXPOSURE links (E8 allows the link, but item 64 is a flag with no device);
- anaesthesia records.

**Basis.** E1, E3, E4, E5, E11; G4, G8.

## s3_70 Non-prosthetic surgery < last 12 months (item 63)
**Representation.**
- Attributes: windows up to 1 year (1340216, 1340217, 1340218, 1340220, 1340221, 1340222, 1340223, 1340226) or the unwindowed 1340204, 3001062, 40770405.
- Event window [index-365, index].

**Alternatives.** Rejected: excluding minor surgery. The item does not say "major".

**Main risk.**
- Procedures done on the index date for the current episode (for example drainage) are counted.
- Generic "History of surgery" records whose value is the root are counted with no window.

**Confidence.** medium-low.

## s3_68 Prosthetic surgery < last 12 months (item 64)
**Representation.** As s3_70, with the s3_68 set.

**Alternatives.** Rejected: pacemaker or stent insertions that do not lie under the roots.

**Main risk.** The ETL records item 64 with a generic surgery concept, which would land in s3_70.

**Confidence.** low-medium.

## s3_65 Ambulatory invasive procedures < last month (item 65)
**Representation.**
- Attributes: 1340216, 1340217, 1340221, 1340223, or the unwindowed 1340204, 3001062, 40770405. An unwindowed attribute whose value is the generic 4322976 Procedure is not accepted (it states neither the procedure type nor the window).
- Event window [index-31, index]. The set is unique to item 65, so the index date is allowed (G8).

**Alternatives.** Rejected: endoscopy or biopsy roots taken one by one, because "invasive procedure" has no single standard root (E7).

**Main risk.**
- Endoscopies and biopsies recorded under their own concepts are missed, because those concepts are not under 4155973 or 4004517.
- Generic "Procedure" events in the window are counted.

**Confidence.** low.

## s3_66 MDRO infection < last 12 months (item 79)
**Representation.**
- **mdi** = desc of 37016308 Infection caused by multi drug resistant bacteria and 4249827 Infection caused by antimicrobial resistant bacteria (409796004).
- **mdr** = desc of these 10 roots:
  - 37017134 Multidrug-resistant bacteria;
  - 45770553 Multidrug resistant organism;
  - 37016308;
  - LA 36307673 Multidrug-resistant organism (MDRO) (LA27848-3);
  - LA 1621092 Multi-resistant (LA31908-9);
  - 21491103 (78702-8); 1988251 (99780-9);
  - 3032808, 3034634, 3035240 (42773-2, 42774-0, 42775-7).
- **Positive branches.** Any one is enough:
  - (a) CONDITION_OCCURRENCE in mdi with start < index;
  - (b) OBSERVATION in mdi (event shape, or ah/ac attribute with the value) dated < index, not negated;
  - (c) an MDR flag (OBSERVATION or MEASUREMENT whose concept or value is in mdr, not negated) dated < index, and not in the "bad" set.
- **The "bad" set** separates item 79 from items 86 and 98 by links only (E8):
  - colonisation records (conditions or observations carrying desc(4280828 Carrier of infectious organism)), plus records reached from them by one link or a two-hop shared-specimen link, plus one more hop;
  - blood-culture measurements (G11) and anything linked to them.
- **Links read:** measurement and observation event fields, FACT_RELATIONSHIP (including Condition, domain 19), EPISODE_EVENT with the guard of G10, and shared SPECIMEN rows.

**Alternatives.** Rejected:
- assigning a flag to the previous-infection form by date proximity (E8);
- counting flags dated on the index date (rows.csv requires strictly before).

**Basis.** E3, E5, E6, E8, E9, E11; G10.

**Main risk.**
- An unlinked item 86 flag dated before the index is counted here.
- An item 79 flag with no date, or dated on the index date, is missed.

**Confidence.** low.

## s3_69 Colonisation < last 12 months (items 81-85)
**Representation.**
- **car** = desc(4280828 Carrier of infectious organism, 66598005, Observation domain). This includes the organism-specific carrier concepts.
- **Tables:**
  - CONDITION_OCCURRENCE in car;
  - OBSERVATION in car (event shape; the organism may be in value_as_concept_id), or value in car under ah or ac. Not negated: item 82 = No gives a negated record.
- No date restriction (rows.csv).

**Alternatives.** Rejected: screening cultures (MEASUREMENT) without a carrier concept. The form's anchor is item 82 Infectious agent carrier, and a culture alone cannot be told apart from item 77.

**Main risk.** The ETL stores colonisation only as a culture plus an organism, which this row misses.

**Confidence.** medium-low.

## s3_72 MDRO colonisation < last 12 months (rows.csv definition: colonisation date 0-365 days before index)
**Representation.** As s3_69, with observation_date or condition_start_date in [index-365, index]. Item 86 is not used (E11).

**Alternatives.** Rejected: requiring an MDR flag, which the row explicitly excludes.

**Main risk.** The colonisation date (item 81) is not the record date. For example, the ETL dates the record at the ED visit.

**Confidence.** medium-low.

---

## Family dialysis (s3_74, s3_75): shared parts
**Concept set.**
- Nearest-root classification over:
  - s3_74 (item 66): 40480136 Dependence on hemodialysis (443143006), 4019967 Dependence on renal dialysis (105502003), 4120120 Hemodialysis (302497006), 46273700 Maintenance hemodialysis (708931003), 4146536 Renal dialysis (265764009);
  - s3_75 (item 67): 40482357 Dependence on peritoneal dialysis (443596009), 4324124 Peritoneal dialysis (71192002).
- All roots take desc.
- Peritoneal concepts that lie under the generic dialysis roots go to s3_75 because their root is nearer. 4324124 is not under 4146536.

**Tables.**
- CONDITION_OCCURRENCE.
- PROCEDURE_OCCURRENCE.
- OBSERVATION: event shape, or value under ah or ac, not negated.

**Time window.** None.

**Alternatives.** Rejected: CKD stage 5 as a proxy, and dialysis-access devices (fistula).

**Basis.** E1, E3, E5, E7; G4.

## s3_74 Permanent haemodialysis (item 66)
**Representation.** Per the family.

**Alternatives.** "Permanent" cannot be checked from a single procedure. Every haemodialysis record is counted, because the eCRF has no source of acute dialysis.

**Main risk.** A generic "Renal dialysis" record of a peritoneal-dialysis patient is counted here.

**Confidence.** medium.

## s3_75 Peritoneal dialysis (item 67)
**Representation.** Per the family.

**Alternatives.** None.

**Main risk.** Low.

**Confidence.** medium.

---

## Family site of infection (s3_79 to s3_90): shared parts
**Concept set.**
- Nearest-root classification over the site roots, all desc (table below).
- Removed: desc(194984 Disease of liver, 439727 HIV infection, 4186898 and 4063381 chronic lung disease, 438112 Neoplastic disease, 4280828 Carrier of infectious organism). These are comorbidity or colonisation concepts that some infection roots reach.
- All roots lie under 432250 Infectious disease.
- The vocabulary has no "site of infection" question concept and no "infection of unknown site" concept.

**Records.** A record belongs to the ED episode under G3:
- CONDITION_OCCURRENCE with condition_status_concept_id other than 32906 Resolved condition; or
- OBSERVATION in the set (event shape, or ac with the value), not negated.

The episode test is: same visit as the ED visit with date >= index - 1; or no visit and date in [index, index + 1].

**Alternatives.** Rejected:
- MEASUREMENT culture specimens as the site, because item 45 is a clinical judgement;
- the whole record history, because that mixes in item 75 previous infections (E10).

**Basis.** E1, E3, E5, E10, E11; G3, G4.

**Shared risks.**
- An ETL that records the site with a generic concept (for example 432250 Infectious disease) puts patients into "Unknown".
- A patient with several site records appears in several rows, even though item 45 has one value. The row queries do not force one value; they keep what is recorded (E6).

| Row | Item 45 | Roots |
|---|---|---|
| s3_80 Pulmonary | 1 | 4175297 Lower respiratory tract infection (50417007); 255848 Pneumonia (233604007) |
| s3_82 Intra-abdominal | 2 | 4028062 Infectious disease of abdomen (128070006); 196152 Peritonitis (48661000) |
| s3_83 Biliary | 3 | 3655135 Infection of biliary tract (846685008); 4231827 Infective cholangitis (405590003); 195856 Cholangitis (82403002) |
| s3_79 Urinary | 4 | 81902 Urinary tract infectious disease (68566005) |
| s3_87 Cardiovascular | 5 | 4028265 Infectious disease of cardiovascular system (128402005) |
| s3_84 Skin and soft tissue | 6 | 4320030 Soft tissue infection (95880003); 201093 Infection of skin and/or subcutaneous tissue (19824006) |
| s3_89 CNS | 7 | 4028070 Infectious disease of central nervous system (128117002) |
| s3_85 Venous catheter | 8 | 4258835 Infection associated with catheter (440653007); 4181811 Infection of vascular catheter (429268001); 4149606 Infection of intravenous catheter (310643001); 1077006 Localized infection associated with central venous catheter; 4326841 Infection of central venous catheter exit site (430957008) |
| s3_86 ENT | 9 | 4181583 Upper respiratory infection (54150009); 4044878 Infection of ear (129127001) |
| s3_88 Osteoarticular | 10 | 72410 Infection of bone (111253001); 4262590 Infective arthritis (396234004) |
| s3_90 Obstetric-gynaecological | 11 | 4193988 Genital infection (312155003); 4129391 Female genital tract infection (125585007); 4193182 Female genital infection (312196000); 199067 Female pelvic inflammatory disease (198130006); 4200518 Infection of uterus (301775005); 4021397 Chorioamnionitis (11612004) |

## s3_79 Urinary (item 45 = 4)
**Representation.** Per the family. Upper and lower UTI, pyelonephritis and urosepsis concepts that lie under 81902 are included.

**Alternatives.** Rejected: urinary symptoms as a proxy (they are s3_14 and s3_22).

**Main risk.** Catheter-associated UTI tied with s3_85 counts in both rows.

**Confidence.** medium-high.

## s3_80 Pulmonary (item 45 = 1)
**Representation.** Per the family. Upper respiratory infections go to s3_86.

**Alternatives.** Rejected: bronchitis outside the two roots.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_81 Unknown (item 45 = 12)
**Representation.**
- cs = all descendants of every site root, minus the family exclusions. Nearest-root ranking is not needed here.
- The patient counts when there is no ED-episode record (as defined for the family) with a concept in cs.

**Alternatives.** Rejected:
- a positive concept for "unknown site", which does not exist;
- 4328373 Pyrexia of unknown origin as the marker. It is an item 75 option, and an ETL could use it for both.

**Main risk.** The row is the complement of the others. Every miss in s3_79-s3_90, including site records dated outside the episode test, becomes a false "Unknown".

**Confidence.** low-medium.

## s3_82 Intra-abdominal (item 45 = 2)
**Representation.** Per the family. Biliary infections lie under the abdomen root, but go to s3_83 because their roots are nearer.

**Alternatives.** Rejected: liver abscess handled separately; it stays wherever its nearest root puts it.

**Main risk.** Biliary infections that lie only under 4028062 stay here.

**Confidence.** medium.

## s3_83 Biliary (item 45 = 3)
**Representation.** Per the family.

**Alternatives.** Rejected: non-infectious cholecystitis. 195856 Cholangitis was added because some cholangitis concepts lie outside 3655135.

**Main risk.** Acute cholecystitis concepts outside the three roots go to s3_82 or are missed.

**Confidence.** medium.

## s3_84 Skin and soft tissue (item 45 = 6)
**Representation.** Per the family.

**Alternatives.** Rejected: surgical-site infection as a separate class. It counts wherever its nearest root puts it.

**Main risk.** Diabetic foot infection with osteomyelitis tied with s3_88 counts in both rows.

**Confidence.** medium-high.

## s3_85 Venous catheter (item 45 = 8)
**Representation.** Per the family. 4258835 "Infection associated with catheter" is the broadest root.

**Alternatives.** Rejected: CLABSI defined from blood cultures (that is microbiology, not item 45).

**Main risk.** Catheter-associated UTI or peritoneal-catheter infections nearer to 4258835 than to their organ root are counted here.

**Confidence.** medium-low.

## s3_86 ENT (item 45 = 9)
**Representation.** Per the family.

**Alternatives.** Rejected: dental infections outside the roots.

**Main risk.** Sinusitis or pharyngitis concepts not under 4181583 are missed.

**Confidence.** medium.

## s3_87 Cardiovascular (item 45 = 5)
**Representation.** Per the family. Endocarditis, vascular graft infection and myocarditis are included where they lie under 4028265.

**Alternatives.** Rejected: catheter infections, which go to s3_85 if their root is nearer.

**Main risk.** Low.

**Confidence.** medium.

## s3_88 Osteoarticular (item 45 = 10)
**Representation.** Per the family.

**Alternatives.** Rejected: prosthetic joint infection outside 4262590.

**Main risk.** Spondylodiscitis concepts outside the roots are missed.

**Confidence.** medium.

## s3_89 Central Nervous System (item 45 = 7)
**Representation.** Per the family.

**Alternatives.** None.

**Main risk.** Low.

**Confidence.** medium-high.

## s3_90 Obstetric-gynaecological (item 45 = 11)
**Representation.** Per the family. 4193988 Genital infection also takes male genital infections (prostatitis, orchitis) when no nearer root claims them.

**Alternatives.** Rejected: a female-only filter on PERSON. The item is a site label, not a sex rule.

**Main risk.** Prostatitis, which clinicians often class as urinary, lands here unless it also lies under 81902 at a smaller distance.

**Confidence.** medium-low.
