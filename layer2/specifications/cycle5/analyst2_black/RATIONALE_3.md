# RATIONALE, part 3 of 3: site of infection (rows s3_79 to s3_90)

## Shared representation

- **Item.** Item 45 has one value per patient, for the ED episode.
- **Representation.**
  - CONDITION_OCCURRENCE with the concept in the site set.
  - OBSERVATION with the concept as attribute, not negated (K2).
  - OBSERVATION with the concept as value under an attribute that is neither history nor negation (K3).
- **Time window.** Rows dated on or after the index date (K4). This is stricter than the general ED-episode rule (ED
  visit or date on or after the index date). The previous-infection form (item 75) uses the same site concepts, and
  E10 and E11 require keeping those records out even when the ETL attaches them to the ED visit. A site diagnosis of
  the ED episode cannot be dated before the ED admission.
- **Removed from every set (EX).** The descendants of 132797 Sepsis, 196236 Septic shock, 132736 Bacteremia and 4291005
  Viral hepatitis. Sepsis and septic shock are items 46 and 47, bacteraemia is the blood-culture result, and viral
  hepatitis is a chronic comorbidity that sits under "Infectious disease of abdomen".
- **Overlaps.** Where SNOMED places one site under another, the more specific site is subtracted from the broader one,
  so that a single site concept counts in one row:
  - ENT from Pulmonary;
  - Biliary, Urinary and Genital/obstetric from Intra-abdominal (Upper urinary tract infection sits under Infectious
    disease of abdomen);
  - Catheter, Osteoarticular and Genital/obstetric from Skin and soft tissue;
  - Catheter from Cardiovascular (Catheter related bloodstream infection sits under Infectious disease of
    cardiovascular system).
- **Alternatives.** A priority rule that forces exactly one site per patient was rejected. It would be arbitrary, and
  the ETL is expected to write one site concept per patient.
- **Basis.** E1, E3, E5, E10, E11. Vocabulary hierarchy checks are listed in VOCABULARY_LOG.md.
- **Common risk.** The ETL may map a category to a concept outside these sets. That patient then falls into Unknown
  (s3_81).

## spec/rows/s3_79.sql (Urinary)

- **Concept set.** Descendants of 81902 Urinary tract infectious disease (includes 4311853 Upper and 4220328 Lower
  urinary tract infection), minus EX.
- **Confidence.** High.

## spec/rows/s3_80.sql (Pulmonary)

- **Concept set.** Descendants of 4028389 Infectious disease of lung, 255848 Pneumonia and 4175297 Lower respiratory
  tract infection, plus 4170143 Respiratory tract infection (exact, as a possible generic mapping). It removes the
  descendants of 4181583 Upper respiratory infection, 4044878 Infection of ear, 4283893 Sinusitis, 4226263 Pharyngitis
  and 4234533 Tonsillitis, and EX.
- **Main risk.** Pulmonary tuberculosis is counted here.
- **Confidence.** High.

## spec/rows/s3_81.sql (Unknown)

- **Representation.** Every patient (from ed, i.e. PERSON) with no record on or after the index date in the union of
  the eleven site sets (minus EX).
- **Alternatives.** Searching an explicit "Unknown" answer under a site question was rejected. The question concept is
  unknown, and the complement already covers both "Unknown" and a missing answer (each patient has one site).
  Patients outside the cohort are ignored by the engine (brief section 4).
- **Main risk.** Any site coded outside the sets inflates this row.
- **Confidence.** Medium.

## spec/rows/s3_82.sql (Intra-abdominal)

- **Concept set.** Descendants of 4028062 Infectious disease of abdomen and 196152 Peritonitis. It removes the
  descendants of the biliary set (3655135, 195856, 192956, 4098128), 81902 Urinary tract infectious disease, 4193988
  Genital infection, 4075295 Postnatal infection, 4021397 Chorioamnionitis, 4302765 Endometritis, 4062133 Infection of
  obstetric surgical wound, 199067 Female pelvic inflammatory disease and 4200518 Infection of uterus, and EX.
- **Main risk.** Appendicitis or diverticulitis coded with concepts outside 4028062.
- **Confidence.** Medium to high.

## spec/rows/s3_83.sql (Biliary)

- **Concept set.** Descendants of 3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis and
  4098128 Ascending cholangitis, minus EX.
- **Confidence.** High.

## spec/rows/s3_84.sql (Skin and soft tissue)

- **Concept set.** Descendants of 201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection,
  and 435613 and 4299470 Cellulitis (not under 201093 in this release). It removes:
  - the catheter set (4181811, 42537216 and 1077006 with descendants; 4258835 and 43021283 exact);
  - the osteoarticular set (72410, 4180167, 4178815 and 43021259 with descendants; 4193176 exact);
  - the genital/obstetric set;
  - EX.
- **Confidence.** High.

## spec/rows/s3_85.sql (Venous catheter)

- **Concept set.** Descendants of 4181811 Infection of vascular catheter, 42537216 Catheter related bloodstream
  infection and 1077006 Localized infection associated with central venous catheter, plus 4258835 Infection associated
  with catheter and 43021283 Infection associated with vascular device (both exact, as possible generic mappings),
  minus EX.
- **Main risk.** If the ETL coded the site as "sepsis caused by central venous catheter" (1076394, under Sepsis), EX
  removes it.
- **Confidence.** Medium.

## spec/rows/s3_86.sql (Ear, nose and throat)

- **Concept set.** Descendants of 4181583 Upper respiratory infection, 4044878 Infection of ear, 4283893 Sinusitis,
  4226263 Pharyngitis and 4234533 Tonsillitis, minus EX.
- **Confidence.** Medium to high.

## spec/rows/s3_87.sql (Cardiovascular)

- **Concept set.** Descendants of 4028265 Infectious disease of cardiovascular system and 4119460 Infective
  endocarditis, minus the catheter set and EX.
- **Confidence.** High.

## spec/rows/s3_88.sql (Osteoarticular)

- **Concept set.** Descendants of 72410 Infection of bone, 4180167 Infectious disorder of joint, 4178815 Infectious
  disorder of cartilage and 43021259 Infection associated with internal fixation device, plus 4193176 Musculoskeletal
  infective disorder (exact; its descendants include myositis and parametritis), minus EX.
- **Confidence.** High.

## spec/rows/s3_89.sql (Central nervous system)

- **Concept set.** Descendants of 4028070 Infectious disease of central nervous system, 4207307 Infective meningitis
  and 435785 Meningitis, minus EX.
- **Confidence.** High.

## spec/rows/s3_90.sql (Obstetrics-gynaecological)

- **Concept set.** Descendants of 4193182 Female genital infection, 4075295 Postnatal infection, 4021397
  Chorioamnionitis, 4302765 Endometritis, 4062133 Infection of obstetric surgical wound, 199067 Female pelvic
  inflammatory disease and 4200518 Infection of uterus, plus 4193988 Genital infection (exact), minus EX.
- **Alternatives.** 4121604 Maternal infection was rejected: it covers infections of any site during pregnancy.
- **Main risk.** Puerperal sepsis is removed by EX.
- **Confidence.** Medium to high.
