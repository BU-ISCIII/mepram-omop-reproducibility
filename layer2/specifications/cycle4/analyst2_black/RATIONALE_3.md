# RATIONALE_3.md: site of infection, item 45 (s3_79 to s3_90)

## Shared template T-SITE
- **P1.** A CONDITION_OCCURRENCE in CS with condition_start_date on or after index_date and condition_status other than 32906 "Resolved condition" (E10).
- **P2.** An OBSERVATION attribute in CS, not negated, dated on or after index_date.
- **P3.** An OBSERVATION value in CS, dated on or after index_date, with no negating qualifier. The attribute may be anything except a history attribute. Excluded are the 1340204-1340226 family, 4214956, 4215685, 4207283, 3021806, 3027619, 40770405, 3002660, 3035885 Problem list and 4160039 Co-morbid conditions. This admits presentation-type attributes such as 4160001, 46234706, 3025141 Reason for visit or 3009860 Hospital admission diagnosis.
- **Window.** On or after the index date. This separates the presenting episode from previous infections (item 74), which share concepts (G5).
- **Mutual exclusivity.** The sets are made exclusive with EXCEPT (G6). I checked that none of the exclusion roots (Bacteremia, Fungemia, Liver disease, HIV, AIDS) contains a site root.
- **Basis:** E1, E3, E5, E10, E11.
- **Shared risk.**
  - A previous infection recorded with a date on or after the ED date and no history marker is read as a second site.
  - An item 45 category mapped by the ETL to a concept outside these sets is missed.
- Brief §3 says each patient has one site. The rows are evaluated independently, and no ranking is imposed.

## s3_79 Urinary (item 45 = 4)
- **Concept set.** desc(81902 Urinary tract infectious disease). It includes 4311853 Upper urinary tract infection, pyelonephritis and catheter-associated UTI.
- **Confidence:** high.

## s3_80 Pulmonary (= 1)
- **Concept set.** desc of 255848 Pneumonia and 4175297 Lower respiratory tract infection, plus 4170143 Respiratory tract infection exact. Its descendants include upper respiratory and ENT infections (item 45 = 9).
- **Confidence:** high.

## s3_81 Unknown (= 12)
- **Concept set.** Exact concepts 432250 Infectious disease, 432545 Bacterial infectious disease and 4328373 Pyrexia of unknown origin. The vocabulary has no standard "infection of unknown site". These are the generic concepts an ETL would choose, and their descendants are the other sites.
- **Risk.** An unknown site coded as Sepsis only, or as Bacteremia, would not be found.
- **Confidence:** medium-low.

## s3_82 Intra-abdominal (= 2)
- **Concept set.** desc of 4028062 Infectious disease of abdomen, 196152 Peritonitis and 4195847 Acute peritonitis, EXCEPT desc of:
  - biliary: 3655135, 195856, 192956;
  - urinary: 81902 and 4311853 Upper UTI, which sits under 4028062;
  - gynaecological and obstetric: 4129391, 4193988, 4200518, 199067, 4075295;
  - 194984 Liver disease, so that viral hepatitis stays a comorbidity.
- **Confidence:** medium-high.

## s3_83 Biliary (= 3)
- **Concept set.** desc of 3655135 Infection of biliary tract, 195856 Cholangitis and 192956 Cholecystitis. Cholangitis and cholecystitis are outside 432250.
- **Confidence:** high.

## s3_84 Skin and soft tissue (= 6)
- **Concept set.** desc of 201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection, 435613 Cellulitis, 4029043 Infection of skin and 443600 Localized infection of skin and/or subcutaneous tissue, EXCEPT desc of the catheter infections (s3_85) and of the osteoarticular set (s3_88).
- **Confidence:** medium-high.

## s3_85 Venous catheter (= 8)
- **Concept set.** desc of 4181811 Infection of vascular catheter, 4149606 Infection of intravenous catheter, 42537216 Catheter related bloodstream infection, 42537043 CLABSI, 1077006 Localized infection associated with central venous catheter, 4326841 Infection of central venous catheter exit site and 43021262 Infection of tunnel site of tunneled central venous catheter.
- **Hierarchy check.** CRBSI and CLABSI are not under Bacteremia, so they do not collide with the bacteraemia fallback of isolates.sql.
- **Confidence:** medium-high.

## s3_86 Ear, nose and throat (= 9)
- **Concept set.** desc of 4044878 Infection of ear, 4181583 Upper respiratory infection, 257011 Acute upper respiratory infection, 4226263 Pharyngitis, 4283893 Sinusitis and 372328 Otitis media, plus 4339468 Ear, nose and throat disorder exact.
- **Confidence:** medium-high.

## s3_87 Cardiovascular (= 5)
- **Concept set.** desc of 4028265 Infectious disease of cardiovascular system and 4119460 Infective endocarditis, EXCEPT desc of the catheter infections.
- **Confidence:** medium-high.

## s3_88 Osteoarticular (= 10)
- **Concept set.** desc of 72410 Infection of bone, 4262590 Infective arthritis, 141663 Osteomyelitis and 80482 Suppurative arthritis.
- **Confidence:** high.

## s3_89 Central nervous system (= 7)
- **Concept set.** desc of 4028070 Infectious disease of central nervous system, 435785 Meningitis and 4147498 Encephalitis, myelitis and encephalomyelitis.
- **Risk.** Meningitis includes non-infectious forms, which is acceptable in a sepsis cohort.
- **Confidence:** high.

## s3_90 Obstetrics-gynaecological (= 11)
- **Concept set.** desc of 4129391 Female genital tract infection, 4193988 Genital infection, 4200518 Infection of uterus, 199067 Female pelvic inflammatory disease and 4075295 Postnatal infection, EXCEPT desc(81902), which removes urinary infections in pregnancy.
- **Hierarchy check.** Pregnancy and puerperium genital infections (4060296, 45768620) are under 4129391. Puerperal sepsis is under Sepsis only.
- **Risk.** Male genital infections under 4193988.
- **Confidence:** medium.
