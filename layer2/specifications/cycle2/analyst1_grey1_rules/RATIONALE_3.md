# RATIONALE, part 3 of 4: qSOFA (s3_54 to s3_57) and MDRO risk factors (s3_59 to s3_77)

The notation is defined at the top of RATIONALE_1.md and in ASSUMPTIONS.md.

## qSOFA (item 58)

### s3_54, s3_55, s3_56, s3_57 qSOFA 0, 1, 2, 3
- **Representation:**
  - MEASUREMENT or OBSERVATION rows with concept 506600 qSOFA (SNOMED, standard) or 1616732 Quick SOFA score
    (LOINC), or with source concept 506600, 506601 or 506602. The two SNOMED source concepts map to 506600.
  - The value is value_as_number, or else a purely numeric value string.
  - Only values from 0 to 3 are kept, and there is one value per person: SNOMED first, then nearest to the index
    date, then lowest record id. This is the same selection rule as sofa.sql.
  - Each row returns the persons whose selected value equals 0, 1, 2 or 3.
- **Alternatives:**
  - Recomputing qSOFA from the respiratory rate, systolic pressure and mental status was rejected, because item 58
    is recorded (E11).
  - Patients without a value are in none of the four rows, which matches a reference table built from item 58.
- **Basis:** E1, E2 and E11; CDM MEASUREMENT.
- **Main risk:** the score is stored under another concept, or as an answer concept instead of a number.
- **Confidence:** medium-high.

## Risk factors: common design

- **Yes/No items 60 to 73** are searched with the history pattern (E4): an OBSERVATION whose attribute is in HIST and
  whose value is the event. Direct records of the event concept (OBSERVATION, PROCEDURE_OCCURRENCE,
  DEVICE_EXPOSURE, depending on the domain) are also counted. Negation checks apply to the observation branch.
- **No date restriction:** the items carry no date. An ETL must give these records an arbitrary date (usually the
  index date), so dates cannot be used (E11: the definition is "item = Yes").
- **Windowed items:** the history attributes that state the opposite window are removed. "Longer than ... ago"
  (desc(1340206 History of event longer than 1 week ago)) is removed from every windowed row. For the 12-month
  hospital admission, "within 1 month" (1340216 History of event within 1 month) is also removed, so that item 61
  is not counted as item 60.
- **Pre-coordinated "in situ" and "history of" concepts:** these are non-standard and map to 1340204 History of
  event, with the procedure as 'Maps to value'. For example, 40486191 Central venous catheter in situ maps to
  4052413, 4208026 Urinary catheter in situ to 36715149, 42709970 Nasogastric tube in situ to 4227418, and
  4060089 History of artificial heart valve to 4145884. Each row's procedure set was therefore checked to contain
  those mapped values.
- **Basis:** E2, E3, E4, E5, E7 and E11; CDM OBSERVATION, PROCEDURE_OCCURRENCE and DEVICE_EXPOSURE.

### s3_59 Hospital admission < last 12 months
- **Representation:** OBSERVATION rows that pass the negation checks, with any of:
  - a concept in HOSP = desc(8715 Hospital admission) and desc(4205408 Inpatient stay), minus desc(4176269
    Emergency room admission) and desc(762839 Hospital admission, transfer from emergency department);
  - concept 3019044 History of Hospitalization (LOINC), as a Yes/No question or as an attribute;
  - a HIST attribute (minus the 1-month and "longer than" windows) with a value in HOSP.
- **Alternatives:**
  - Emergency and ED-transfer admissions are removed, so that a record of the index admission cannot count.
  - VISIT_OCCURRENCE inpatient visits before the index date were rejected: item 60 has no date, so the ETL cannot
    create a dated visit.
- **Main risk:** the ETL coded items 60 and 61 with the same plain concept. Then this row is the union of both, which
  is close to item 60 because item 61 = Yes nearly always implies item 60 = Yes.
- **Confidence:** medium.

### s3_60 Antibiotics < last 3 months
- **Representation:**
  - DRUG_EXPOSURE rows whose drug_concept_id or drug_source_concept_id is in desc(21602795 ATC J, Antiinfectives
    for systemic use). The ATC classes are ancestors of the RxNorm drugs in CONCEPT_ANCESTOR.
  - The start date must be no later than index + 365, and one of these must hold:
    - the start date is before the index date;
    - the record has no visit and the instance links its ED antibiotics to episode visits.
  - Also, OBSERVATION rows with a HIST attribute and an ATC J value, dated no later than index + 365.
- **Alternatives:**
  - The empirical antibiotic of the ED (item 92) is also in DRUG_EXPOSURE and must not be counted. It is recognised
    as a record dated on or after the index date that is linked to an episode visit, or that has no visit in an
    instance where ED drugs are not linked.
  - The 3-month window is not re-checked, as the definition says.
  - Restricting to J01 (antibacterials) was rejected, because item 89 allows the whole J hierarchy.
- **Main risks:**
  - Previous antibiotics dated on or after the index date are lost when the instance links every record to the ED
    visit. They cannot be told apart from item 92.
  - If ED antibiotics are only partly linked to visits, some may be counted.
- **Confidence:** medium.

### s3_61 Infection < last 12 months
- **Representation:** INF = desc(432250 Infectious disease) plus 4328373 Pyrexia of unknown origin (item 75 = 14),
  minus desc(132797 Sepsis), desc(196236 Septic shock), desc(439727 HIV infection), desc(4291005 Viral hepatitis)
  and desc(4280828 Carrier of infectious organism). A person counts if any of these exists:
  1. An OBSERVATION with a HIST attribute and a value in INF, with any date.
  2. A CONDITION_OCCURRENCE in INF that fails rule Y: it is linked to a non-episode visit, or dated before index - 1.
  3. An OBSERVATION in INF, or an ATTR_DX attribute with a value in INF, that fails rule Y and passes the negation
     checks.
- **Alternatives:**
  - The site-of-infection record of the ED episode (item 45) uses the same concepts, so it is removed by rule Y.
  - HIV and viral hepatitis are removed because they are comorbidity items.
  - Carriers are removed because colonisation is a separate form.
  - Sepsis is removed because it is the episode diagnosis.
- **Main risk:** a previous infection with a missing date, or dated within one day of the index date, is treated as
  the current episode and lost.
- **Confidence:** medium-low.

### s3_62 Hospital admission < last month
- **Representation:** OBSERVATION rows that pass the negation checks, with either observation_source_concept_id =
  765465 Hospital inpatient stay within past 30 days (which maps to 1340216 with value 4205408), or attribute
  desc(1340216 History of event within 1 month) with a value in HOSP (as in s3_59).
- **Alternatives:** direct admission records were rejected, because their window cannot be known (they are counted
  in s3_59).
- **Main risk:** the ETL coded item 61 without any window, with the same concept as item 60. The row then comes out
  empty.
- **Confidence:** low-medium.

### s3_63 Venous catheter
- **Representation:** set desc(4124377 Venous catheter), desc(4179206 Central venous catheter), desc(4214115
  Catheterization of vein), desc(4311035 Intravenous cannulation) and desc(4052413 Central venous cannula
  insertion), plus 4121349 Vascular catheter on its own. It is searched in DEVICE_EXPOSURE, PROCEDURE_OCCURRENCE,
  OBSERVATION (concept) and OBSERVATION (HIST attribute with value in the set).
- **Alternatives:** the "in situ" concepts were checked against their mapped values, which are all in the set:
  40486191 maps to 4052413, 3558697 to 4214115, 4231223 to 40482732 and 4234785 to 42709988.
- **Main risk:** a peripheral line placed in the ED recorded as a procedure. No eCRF item creates one.
- **Confidence:** medium.

### s3_64 Other indwelling devices
- **Representation:** any of the following:
  - HIST attribute with value 37204303 Insertion procedure or 4164278 Catheterization, both on their own;
  - source concept 4265443 Device in situ (which maps to 1340204 plus 37204303) or 4141771 Indwelling catheter
    inserted (which maps to 1340204 plus 4164278), in OBSERVATION, PROCEDURE_OCCURRENCE or DEVICE_EXPOSURE;
  - PROCEDURE_OCCURRENCE 37204303 or 4164278;
  - DEVICE_EXPOSURE of the generic devices 4169265 Device, 4060422 Catheter or 4223622 Implant.
- **Alternatives:**
  - Descendants are not used: they contain the specific devices of items 68 to 72.
  - Generic device concepts are the only sensible device_exposure target for a nonspecific item.
- **Main risk:** the ETL coded item 73 as Z97.8, which maps to 1340204 plus 37204304 Implantation procedure. That
  record would count as prosthetic surgery (s3_68) instead.
- **Confidence:** low-medium.

### s3_65 Ambulatory invasive procedures < last month
- **Representation:** set desc(4004517 Ambulatory surgery) plus 4155973 Outpatient procedure on its own, in
  PROCEDURE_OCCURRENCE, OBSERVATION and HIST attributes (minus "longer than"). There is also a source fallback:
  40573496 Invasive procedure, which is upgraded and maps to the generic 4322976 Procedure.
- **Alternatives:** 4322976 Procedure as a standard concept was rejected as too generic. Only its source concept is
  accepted.
- **Main risk:** the ETL used a specific procedure, such as endoscopy, or the generic Procedure without a source
  concept.
- **Confidence:** low.

### s3_66 MDRO infection < last 12 months
- **Representation:** a person counts if any of these exists:
  1. A CONDITION_OCCURRENCE dated before the index date, in MDI = desc of 37016308 Infection caused by multi drug
     resistant bacteria, 440940 MRSA infection, 4228938 VRE infection, 4229404 VRSA infection, 4260333 and 37394468
     ESBL infection, 37016724 and 37171368 carbapenem-resistant or carbapenemase-producing Enterobacteriaceae
     infection, 45768770 and 40492698 carbapenem-resistant infection, and 37017354 Drug resistant Streptococcus
     pneumoniae disease.
  2. An OBSERVATION dated before the index date with concept in MDI, or a HIST attribute with a value in MDI. For
     example, 759832 History of infection caused by MDR bacterium maps to 1340204 plus 37016308.
  3. An MDRO marker row (the same marker set as isolates.sql) linked, directly or through one intermediate row
     (FACT_RELATIONSHIP or event fields), to a previous-infection record dated before the index date. That record
     is a CONDITION_OCCURRENCE in INF, or an OBSERVATION in INF or with a HIST attribute and an INF value.
- **Alternatives:**
  - Unlinked MDRO markers dated before the index date were rejected. The colonisation form has the same flag
    (item 86), and the two forms can only be told apart through the link (E8).
  - "Strictly before" is the definition's own condition (E11).
- **Main risk:** the flag is stored unlinked. History records dated at the index date are lost.
- **Confidence:** low.

### s3_67 Urinary catheter
- **Representation:** set desc(4070667 Urinary catheter), desc(4035421 Indwelling urinary catheter), desc(4145656
  Indwelling urethral catheter), desc(36715149 Introduction of urinary catheter) and desc(4076762 Insertion of
  indwelling urethral catheter). It is searched in the same tables as s3_63.
- **Alternatives:** the "in situ" concepts map to values in the set: 4208026 and 3564680 map to 36715149, 4234631 to
  4023112, 37109714 to 4076762 and 764927 to 4250000.
- **Confidence:** medium.

### s3_68 Prosthetic surgery < last 12 months
- **Representation:** set 37204304 Implantation procedure on its own, plus desc(1242869 Prosthetic arthroplasty of
  joint). It is searched in PROCEDURE_OCCURRENCE and HIST attributes (minus "longer than"). There is a source
  fallback: 4041259 Implantation of prosthetic device (deprecated, maps to 37204304) and 4229604 Prosthetic
  procedure (deprecated, no mapping).
- **Alternatives:** desc(37204304) was rejected because it contains the device insertions of items 68 to 72.
- **Main risk:** the Z97.8 collision with s3_64, or a specific prosthesis procedure outside joints (for example, a
  vascular prosthesis).
- **Confidence:** low-medium.

### s3_69 Colonisation < last 12 months
- **Representation:** CARR = desc(4280828 Carrier of infectious organism), desc(1243997 Asymptomatic carrier of
  infectious organism), desc(36684426 Colonization of lower respiratory tract) and the LOINC carrier answers
  37079177, 37079267, 37079307, 37079385 and 37079466. Hereditary-hepatitis, HIV, HTLV-1 and STD carrier branches are
  removed. A person counts if either of these exists:
  - a carrier record that is not negated (OBSERVATION with concept or value in CARR, or CONDITION_OCCURRENCE in
    CARR);
  - an organism-valued record (value in desc(4259632 Organism)) linked, directly or through one intermediate row,
    to any carrier record.
- **Alternatives:**
  - Culture or organism records that are not linked to a carrier record were rejected. They cannot be told apart
    from previous-infection or ED cultures (E8).
  - No date restriction, as the definition says.
- **Main risk:** the ETL recorded colonisations only as cultures with organisms, without any carrier concept.
- **Confidence:** low.

### s3_70 Non-prosthetic surgery < last 12 months
- **Representation:** 4301351 Surgical procedure on its own, in PROCEDURE_OCCURRENCE or as a HIST value (minus
  "longer than"). There is a source fallback, 4058419 History of surgery, which maps to 1340204 plus 4301351.
- **Alternatives:** desc(4301351) was rejected because it contains prosthetic surgery, catheter insertions and shunt
  creation, which are other items.
- **Main risk:** the ETL coded the item with a specific surgical procedure.
- **Confidence:** medium.

### s3_71 ICU admission < last 12 months
- **Representation:** set desc(4138933 Admission to intensive care unit), with 8 descendants, including 4134750
  Unexpected admission to intensive care unit. It is searched as a direct OBSERVATION or as a HIST value (minus
  "longer than").
- **Confidence:** medium.

### s3_72 Colonisation < last 12 months, date 0 to 365 days before index ("MDRO colonisation" label)
- **Representation:**
  - Any carrier record (CARR as in s3_69), whatever its answer, dated between index - 365 and the index date
    inclusive.
  - An organism record linked, directly or through one intermediate row, to a carrier record, where either the
    organism record or the carrier record is dated in that window.
- **Alternatives:**
  - The MDRO item (86) is not used, as the definition says.
  - Negated carrier records are counted because they prove that a colonisation form record exists. The definition
    counts form records by their date, not by the carrier answer (E11 takes precedence over E5 here).
- **Main risk:** the same as s3_69.
- **Confidence:** low.

### s3_73 Prosthetic cardiac valve
- **Representation:** set desc(4102679 Cardiac valve prosthesis), desc(42538119 Transplanted heart valve present, the
  Z95.2 target), desc(4145884 Prosthetic replacement of heart valve), desc(44783274 Mechanical heart valve
  replacement) and desc(4165384 Implantation of heart valve prosthesis or synthetic device). It is searched in the
  same tables as s3_63.
- **Alternatives:** 4060089 History of artificial heart valve maps to 1340204 plus 4145884, 37174659 Mechanical
  cardiac valve prosthesis in situ to 44783274, and 3558892 Tissue prosthetic heart valve in situ to 4145884. All of
  these are covered.
- **Confidence:** medium-high.

### s3_74 Permanent haemodialysis
- **Representation:** set desc(40480136 Dependence on hemodialysis) and desc(4120120 Hemodialysis), plus 4019967
  Dependence on renal dialysis on its own (the Z99.2 target).
- **Alternatives:** 4146536 Renal dialysis was rejected as generic: it would also count peritoneal dialysis.
- **Main risk:** a patient on peritoneal dialysis coded with 4019967.
- **Confidence:** medium-high.

### s3_75 Peritoneal dialysis
- **Representation:** set desc(40482357 Dependence on peritoneal dialysis) and desc(4324124 Peritoneal dialysis).
- **Confidence:** medium-high.

### s3_76 Nasogastric tube
- **Representation:** set desc(4063122 Nasogastric tube) and desc(4227418 Insertion of nasogastric tube).
  42709970 Nasogastric tube in situ maps to 1340204 plus 4227418.
- **Confidence:** medium-high.

### s3_77 Ventriculoperitoneal shunt
- **Representation:** set desc(4107114 Ventriculoperitoneal shunt, device) and desc(4188466 Ventriculoperitoneal
  shunt, procedure), plus 4003037 Creation of cerebrospinal fluid shunt and 40492327 Drainage of cerebrospinal
  fluid, both on their own. 3558896 Hydrocephalic shunt catheter in situ maps to 1340204 plus 4003037, and Z98.2
  maps to 1340204 plus 40492327.
- **Main risk:** a non-peritoneal CSF shunt is counted, which is rare.
- **Confidence:** medium-high.
