# RATIONALE, part 3: site of infection (s3_79 to s3_90, item 45)

These rows share one template:
- **Table/fields:** CONDITION_OCCURRENCE (concept or source); OBSERVATION (concept or source, non-negated); OBSERVATION with a current attribute (4160001, 3027027, 3025141, 4206460, 3049423, 3013360) whose value is the site, with a non-negated qualifier.
- **Window:** Rule E (on or after index_date, and in the index visit or in a table that links no visits). This separates the site of the ED episode from previous infections (s3_61), which use Rule H.
- **Alternatives:**
  - The history attributes are not used, because they mark previous infections.
  - Sepsis concepts "due to X" are counted only where they sit under a site root; 132797 Sepsis itself sits under none of them.
- **Rests on:** E1, E3, E8, E10, E11.
- **Partition:** item 45 holds one site per patient. The sets were made disjoint where generic site concepts overlap, using a parent-by-parent walk over concept_ancestor_direct for all 11 roots (VOCABULARY_LOG):
  - 3655135 Infection of biliary tract sits under 4028062 Infectious disease of abdomen;
  - CRBSI and CLABSI sit under 4028265 Infectious disease of cardiovascular system;
  - catheter-associated UTI sits under both 81902 and 4258835;
  - peritoneal-dialysis catheter infections sit under the abdomen root.

  The remaining overlaps involve only rare, specific disorders (for example infected abrasion of the abdominal wall, which sits under both the skin and abdomen roots).
- **Shared risk:** if the ETL dated the site at symptom onset (before the ED date) while linking it to the ED visit, Rule E rejects it. In that case the patient falls into Unknown.

One entry per row:

- **s3_79 Urinary (code 4):** desc(81902 Urinary tract infectious disease). It includes pyelonephritis, cystitis and CAUTI, and 4311853 Upper urinary tract infection. Confidence: high.
- **s3_80 Pulmonary (code 1):** desc(4175297 Lower respiratory tract infection, 4028389 Infectious disease of lung, 255848 Pneumonia), plus 4170143 Respiratory tract infection exact. The descendants of 4170143 are not used, because they include URTI (ENT). Confidence: high.
- **s3_81 Unknown (code 12):**
  - A Rule E record of 432250 Infectious disease (exact), 4328373 Pyrexia of unknown origin or 45879852 Site unknown (LOINC answer).
  - Or, as the residual, no Rule E record in any of the 11 named site sets. This applies "each patient has one site" (rows.csv) and E6: a missing site cannot be named.
  - Risk: patients whose site was coded with a concept outside every set fall here, so Unknown absorbs the misses of the other rows.
  - Confidence: medium-low.
- **s3_82 Intra-abdominal (code 2):** desc(4028062 Infectious disease of abdomen, 196152 Peritonitis) EXCEPT the biliary roots, 81902 and the gynaecological and obstetric roots. Peritoneal-dialysis catheter peritonitis stays here. Confidence: medium.
- **s3_83 Biliary (code 3):** desc(3655135 Infection of biliary tract, 195856 Cholangitis, 192956 Cholecystitis). Risk: non-infective cholecystitis is counted, but only an ED-episode record would match. Confidence: high.
- **s3_84 Skin and soft tissue (code 6):** desc(201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection, 435613 Cellulitis). Risk: the SNOMED skin-infection subtree also holds systemic exanthems; only ED-episode records matter. Confidence: high.
- **s3_85 Venous catheter (code 8):**
  - The vascular-catheter infection subtrees: 4181811 Infection of vascular catheter, 4149606 Infection of intravenous catheter, 1077006, 4326841 CVC exit-site infection, 43021261 implantable port infection, 43021262 tunnel infection, 42537043 CLABSI, 42537216 CRBSI, the haemodialysis catheter infections 42537495, 42537497, 42537540, 764914, 764921, 764924 and 37395728, 4201197 Candidemia associated with intravascular line, 40487398 Infection of catheter exit site, 763164 Septicemia associated with vascular access catheter, 763165 Sepsis associated with internal vascular access.
  - Plus 4258835 Infection associated with catheter exact, and the non-standard source 1076394.
  - Minus the urinary and peritoneal-dialysis catheter infections.
  - Confidence: medium.
- **s3_86 ENT (code 9):** desc(4181583 Upper respiratory infection, 4044878 Infection of ear, 4283893 Sinusitis, 4226263 Pharyngitis, 4234533 Tonsillitis, 4183452 Otitis, 374655 Mastoiditis, 440751 Peritonsillar abscess, 4214374 Epiglottitis, 24969 Laryngitis), minus the pulmonary roots (croup and laryngotracheobronchitis stay with pulmonary). Most of these do not sit under 4181583, which is why they are listed. Confidence: medium.
- **s3_87 Cardiovascular (code 5):** desc(4028265 Infectious disease of cardiovascular system, 4119460 Infective endocarditis, 441589 Endocarditis), minus the vascular-catheter set. Septic thrombophlebitis and mycotic aneurysm stay here. Confidence: medium-high.
- **s3_88 Osteoarticular (code 10):** desc(72410 Infection of bone, 4262590 Infective arthritis, 141663 Osteomyelitis). Confidence: high.
- **s3_89 Central nervous system (code 7):** desc(4028070 Infectious disease of central nervous system, 435785 Meningitis). Confidence: high.
- **s3_90 Obstetrics-gynaecological (code 11):**
  - desc(4129391 Female genital tract infection, 199067 Female pelvic inflammatory disease, 4302765 Endometritis, 436180 Infection of amniotic cavity, 4021397 Chorioamnionitis, 4062133 Infection of obstetric surgical wound, 4102318 Puerperal sepsis, 4060296 Infections of the genital tract in pregnancy, 4034154 Puerperal pyrexia, 74434 and 4063697 obstetric breast infection).
  - Plus 4193988 Genital infection exact. Its descendants are not used, because they include male genital infections.
  - Confidence: medium.
