# RATIONALE, part 4 of 4: site of infection (s3_79 to s3_90)

The notation is defined at the top of RATIONALE_1.md and in ASSUMPTIONS.md.

## Common design (template Y)

- **Representation:** item 45 holds one category per patient. A person counts in a site row if either of these
  meets rule Y:
  - a CONDITION_OCCURRENCE with a concept in the site set;
  - an OBSERVATION with a concept in the site set, or with an ATTR_DX or ATTR_FINDING attribute whose value is in
    the site set, that passes the negation checks.
- **Rule Y:** the visit is an episode visit or empty, and the record is dated no earlier than index - 1.
- **Why rule Y:** the same infection concepts appear in the previous-infection form (item 75, dated by item 74).
  Rule Y keeps the site record of the ED episode and leaves out previous infections.
- **No usable attribute:** there is no standard "site of infection" attribute in the vocabulary.
  4084383 Source of infection is a non-standard SNOMED attribute, so the ETL must have used the infection concept
  itself.
- **How each set was built:** an ETL codes each of the 12 categories to one concept. Each set therefore contains:
  - the generic concepts an ETL would choose for the category;
  - their descendants;
  - generic syndromes that are not under 432250 Infectious disease in this release. Cholangitis, cholecystitis,
    meningitis, encephalitis, sinusitis, pharyngitis and peritonitis are such syndromes and were checked to have no
    infectious ancestor.
- **Overlaps found in the hierarchy are removed:**
  - Infectious disease of abdomen contains pyelonephritis, urinary-catheter infection, infection of the uterus,
    infection of the biliary tract and chronic viral hepatitis.
  - Infectious disease of cardiovascular system contains CLABSI and catheter-related bloodstream infection.
  - Catheter exit-site infections can also sit under skin infection.
- **Sepsis concepts** are not in any site set, except the four catheter-sepsis concepts in the venous-catheter row.
  Neither 132797 Sepsis nor 132736 Bacteremia is under any site ancestor, so the sepsis diagnosis (item 46) and
  bacteraemia records do not create a site.
- **Basis:** E1, E3, E5, E8, E10 and E11; CDM CONDITION_OCCURRENCE and OBSERVATION.
- **Common risks:**
  - The site record is linked to a non-episode visit, or dated more than one day before the index date.
  - A previous infection has no date and the ETL used the index date, so it is counted as a site.
  - Several site records exist for one patient. The rows are not forced to be mutually exclusive, because nothing
    in the data shows which record is the item 45 value.

### s3_79 Urinary (item 45 = 4)
- **Set:** desc(81902 Urinary tract infectious disease), which includes pyelonephritis, catheter-associated urinary
  tract infection and infective cystitis.
- **Alternatives:** prostatitis (194997) is not under 81902 and is not added: the source may class it as urinary or
  not.
- **Confidence:** medium-high.

### s3_80 Pulmonary (item 45 = 1)
- **Set:** desc(4175297 Lower respiratory tract infection) and desc(255848 Pneumonia). 4028389 Infectious disease of
  lung and Pneumonia are under 4175297.
- **Alternatives:**
  - desc(4170143 Respiratory tract infection) was rejected because it contains the upper respiratory infections,
    which belong to ENT.
  - Influenza and bronchitis, which are not under 4175297, are not added.
- **Confidence:** medium-high.

### s3_81 Unknown (item 45 = 12)
- **Representation:** the union of two parts.
  1. **Explicit:** desc(44790687 Infection - uncertain origin), desc(4327875 Infection of uncertain etiology) and
     432250 Infectious disease on its own, under rule Y with the negation checks.
  2. **Complement:** persons with no rule-Y record in the union of the 11 other site sets. The union is taken broadly,
     for example every catheter and vascular-device infection, and it leaves out viral hepatitis and HIV.
- **Alternatives:**
  - An ETL may store no record at all for "Unknown" (E5 practice: unknown is not a finding). The row definition says
    every patient has exactly one site, so a patient with none of the 11 sites has site 12 (E11).
  - 4328373 Pyrexia of unknown origin and 432545 Bacterial infectious disease were rejected. The first is the
    previous-infection value 14, and the second is not a "site" statement.
- **Main risk:** the complement also gets the patients whose real site was coded to a concept outside all 11 sets.
  This row absorbs the misses of the other rows.
- **Confidence:** low-medium.

### s3_82 Intra-abdominal (item 45 = 2)
- **Set:** desc(4028062 Infectious disease of abdomen; its synonyms include "Abdominal infection"), desc(196152
  Peritonitis) and desc(201901 Abscess of liver).
- **Removed:**
  - desc(3655135 Infection of biliary tract), desc(195856 Cholangitis) and desc(192956 Cholecystitis): these are
    biliary, site 3;
  - desc(81902): urinary, because pyelonephritis is under 4028062;
  - desc(4193988 Genital infection): because infection of the uterus is under 4028062;
  - desc(4291005 Viral hepatitis): chronic viral hepatitis is under 4028062 and is a liver-disease comorbidity.
- **Main risk:** gastroenteritis or infectious colitis counted here when the source classed it otherwise.
- **Confidence:** medium.

### s3_83 Biliary (item 45 = 3)
- **Set:** desc(3655135 Infection of biliary tract), desc(195856 Cholangitis) and desc(192956 Cholecystitis, which
  includes 198809 Acute cholecystitis).
- **Alternatives:** cholangitis and cholecystitis are not under 3655135 or 432250, so they are added explicitly.
- **Main risk:** chronic cholecystitis recorded in the episode without infection, which is rare.
- **Confidence:** medium-high.

### s3_84 Skin and soft tissue (item 45 = 6)
- **Set:** desc(4320030 Soft tissue infection), desc(201093 Infection of skin and/or subcutaneous tissue), desc(435613
  Cellulitis) and desc(4299470 Cellulitis, Observation domain).
- **Removed:** the vascular-catheter infection set (see s3_85), because catheter exit-site infections are site 8.
- **Alternatives:**
  - Cellulitis is not under 4320030 in this release, so it is added.
  - Necrotizing fasciitis and erysipelas are under 4320030.
- **Confidence:** medium-high.

### s3_85 Venous catheter (item 45 = 8)
- **Set:** the infections that are under both 4258835 Infection associated with catheter and 43021283 Infection
  associated with vascular device, plus desc of these concepts:
  - 4181811 Infection of vascular catheter;
  - 42537043 CLABSI;
  - 42537216 Catheter related bloodstream infection;
  - 763164 Septicemia associated with vascular access catheter;
  - 763165 Sepsis associated with internal vascular access;
  - 1076394 Sepsis caused by central venous catheter in situ;
  - 37395591 Line sepsis associated with dialysis catheter.
  ICD-10 T80.21 maps to 42537043.
- **Alternatives:**
  - The intersection keeps out urinary and peritoneal-dialysis catheter infections (catheter but not vascular) and
    arteriovenous graft infections (vascular but not catheter).
  - The four catheter-sepsis concepts are counted here and kept out of the Sepsis group (cohort.sql).
- **Main risk:** the ETL coded the site with a sepsis or bacteraemia concept that does not name the catheter.
- **Confidence:** medium.

### s3_86 Ear, nose and throat (item 45 = 9)
- **Set:**
  - desc(4044878 Infection of ear) and desc(4181583 Upper respiratory infection);
  - these concepts on their own: 4283893 Sinusitis, 4226263 Pharyngitis, 4234533 Tonsillitis, 372328 Otitis media,
    374655 Mastoiditis, 440751 Peritonsillar abscess and 4214374 Epiglottitis;
  - the descendants of those concepts, and of 24969 Laryngitis, that are also under 432250.
- **Alternatives:** these syndromes are not under 432250 in this release. Taking their whole hierarchies would bring
  in non-infective variants, such as allergic sinusitis or serous otitis.
- **Main risk:** the ETL chose an oral or dental infection concept for ENT.
- **Confidence:** medium.

### s3_87 Cardiovascular (item 45 = 5)
- **Set:** desc(4028265 Infectious disease of cardiovascular system) and desc(4119460 Infective endocarditis),
  minus the vascular-catheter infection set of s3_85.
- **Alternatives:**
  - CLABSI and catheter-related bloodstream infection are under 4028265, so they must be removed to keep site 8
    apart.
  - 441589 Endocarditis (not necessarily infective) is not added.
  - desc(4028265) also contains systemic viral infections such as rubella and measles. They are unlikely in this
    cohort and harmless.
- **Confidence:** medium.

### s3_88 Osteoarticular (item 45 = 10)
- **Set:** desc(4193176 Musculoskeletal infective disorder), desc(72410 Infection of bone), desc(141663
  Osteomyelitis), desc(4262590 Infective arthritis), desc(4180167 Infectious disorder of joint) and desc(4308690
  Prosthetic joint infection), minus desc(4320030 Soft tissue infection).
- **Alternatives:** muscle and soft-tissue infections are left to s3_84. Infective discitis is under 4193176.
- **Confidence:** medium-high.

### s3_89 Central nervous system (item 45 = 7)
- **Set:** desc(4028070 Infectious disease of central nervous system), plus 435785 Meningitis and 378143 Encephalitis
  on their own, plus their descendants that are under 432250 (for example 436091 Bacterial meningitis).
- **Alternatives:** the full meningitis and encephalitis hierarchies contain non-infective forms (carcinomatous,
  autoimmune), which are left out.
- **Confidence:** medium-high.

### s3_90 Obstetrics-gynaecological (item 45 = 11)
- **Set:** desc of these concepts, minus desc(81902), because urinary tract infection in pregnancy belongs to site 4:
  - 4193182 Female genital infection;
  - 4129391 Female genital tract infection;
  - 199067 Female pelvic inflammatory disease;
  - 4102318 Puerperal sepsis;
  - 436180 Infection of amniotic cavity;
  - 4021397 Chorioamnionitis;
  - 4302765 Endometritis;
  - 4239651 Tubo-ovarian abscess;
  - 45768620 Genital tract infection in puerperium.
- **Alternatives:**
  - Puerperal sepsis is under 132797 Sepsis. It is kept as a site concept here, and it is not removed from the
    Sepsis group.
  - Male genital infections are not included.
- **Confidence:** medium.
