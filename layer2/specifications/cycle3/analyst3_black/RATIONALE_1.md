# RATIONALE, part 1: global files and rows s3_06 to s3_32

Each entry gives: representation; alternatives covered or rejected; basis; main risk; confidence. "A1"-"A13" refer to spec/ASSUMPTIONS.md, "E1"-"E11" to expert_practice.md, and "CDM" to the OMOP CDM v5.4 documentation and conventions (ohdsi.github.io/CommonDataModel). Concept names are those of the instance vocabulary (v5.0 27-AUG-25).

## 0. Shared building blocks

- **IDX (index date).** Earliest VISIT_OCCURRENCE.visit_start_date with visit_concept_id 9203 Emergency Room Visit or 262 Emergency Room and Inpatient Visit. If there is none, the earliest visit of any type; if there is none, the earliest observation_period_start_date. Basis: BRIEF section 3 (item 2, one ED episode per patient), CDM VISIT_OCCURRENCE, A2. 8870 is absent from the vocabulary, so it is not used.
- **EV / LK (index episode).** EV is the set of the person's visits starting on or after index_date. LK records, per table, whether the table uses visit_occurrence_id at all. Basis: E10, E8, A3.
- **NEG.** The negative or unknown answers listed in A5 (No, Absent, Negative, Not detected, None, Not present, False, Unknown, Not applicable, No growth; SNOMED and LOINC answer forms).
- **G-O (OBSERVATION guard).** A row is excluded when any of these holds:
  - value_as_concept_id or qualifier_concept_id is in NEG;
  - value_as_number = 0 and there is no value concept;
  - value_as_string is a negative word.

  **G-M** is the same guard for MEASUREMENT, without the qualifier and string tests. Basis: E3, E5.
- **T-SYM (symptoms and signs).** The concept set cs (descendants via CONCEPT_ANCESTOR) is searched in three places, with no time or visit restriction:
  - CONDITION_OCCURRENCE.condition_concept_id (a row means present: the CDM user guide says the table records observed conditions);
  - OBSERVATION.observation_concept_id with G-O;
  - MEASUREMENT.measurement_concept_id with G-M.

  Basis: E1, E5, A4(a); the CDM routes a concept to the table of its domain, and the two neighbouring tables cover ETLs that load eCRF answers as rows of the item concept. No history branch: symptoms and signs belong to the episode (A4(b)). No time restriction: in this eCRF these concepts can only come from item 33 or the sign items (A3).

  Rejected alternatives, shared by every T-SYM row:
  - A "presenting complaint" or question attribute with the symptom as value (E3: the value is not asserted unless the attribute says so; no such standard attribute is expected; E7).
  - Text or source-value matching (E1 last resort, E7).
  - Deriving signs from vital signs (A11).
- **LNK (link graph).** Pairs from measurement_event_id with meas_event_field_concept_id, observation_event_id with obs_event_field_concept_id, and FACT_RELATIONSHIP. Table tags come from the concept name of the field or domain concept, and each pair is stored in both directions. Basis: E8, A10.

## cohort.sql

- **Representation.**
  - One row per PERSON (A1).
  - index_date = IDX.
  - sepsis = 1 when the person has a CONDITION_OCCURRENCE row, or an OBSERVATION row passing G-O, whose concept is in SEP. SEP is the descendants of 132797 Sepsis minus the descendants of:
    - 196236 Septic shock;
    - the nine 'Septic shock co-occurrent with acute organ dysfunction due to/caused by ...' concepts (46269939, 46269940, 46269941, 46270042, 46270043, 46270045, 46270046, 46273475, 46274080);
    - the site- or device-precoordinated sepsis concepts 1076394 Sepsis caused by central venous catheter in situ, 763165 Sepsis associated with internal vascular access, 37395591 Line sepsis associated with dialysis catheter, 36715430 Sepsis due to urinary tract infection, 44805136 Biliary sepsis and 45768767 Sepsis due to oral infection.

    No time window.
  - bc_positive = 1 when the person has at least one isolate built exactly as in isolates.sql (same CTEs).
- **Alternatives covered or rejected.**
  - Sepsis is searched in CONDITION_OCCURRENCE and in OBSERVATION (an eCRF Yes/No loaded as an OBSERVATION of the item concept).
  - No history branch: item 46 is an episode diagnosis.
  - Septic shock is removed because item 47 is a separate item that is not used for the groups (BRIEF section 3). The co-occurrent concepts are septic shock.
  - The site- and device-precoordinated sepsis concepts are removed because in this eCRF they could only come from combining item 46 with the site or device items (45, 68). That would make the group depend on how another item was mapped (E7, A9).
  - The value pattern (a diagnosis attribute with Sepsis as value) is rejected by E3.
- **Basis.** BRIEF section 3; E1, E3, E5, A9; CDM CONDITION_OCCURRENCE.
- **Main risk.**
  - An ETL that maps item 46 to a site-precoordinated sepsis concept: those patients would be lost.
  - An ETL that stores item 46 = No as a CONDITION row with a negation in condition_status: not handled, because CONDITION_OCCURRENCE is treated as presence.
  - For bc_positive, the episode rule of A3 loses blood cultures dated before index_date when MEASUREMENT has no visit links. The brief counts them "whatever its date"; the rule is kept so that previous-infection and colonisation cultures taken from blood (items 76, 83) are not counted.
- **Confidence.** sepsis: medium-high. bc_positive: medium.

## age.sql

- **Representation.** Item 4 when it is stored: OBSERVATION or MEASUREMENT with concept 3022304 Age (LOINC 30525-0) or 4265453 Age (SNOMED), taking value_as_number, the record nearest to index_date. Otherwise the completed years between the PERSON birth date and index_date, using:
  - birth_datetime;
  - otherwise year, month and day of birth;
  - otherwise the year difference.

  The result is numeric.
- **Alternatives.** Computing only from PERSON was rejected as the first choice, because item 4 is the reference (E11) and ETLs often shift or partially fill birth dates. Computing only from item 4 was rejected because item 4 may not be loaded (E6 does not forbid computing from a recorded attribute).
- **Basis.** E11 (item 4 is the definition), CDM PERSON (birth fields), A11.
- **Main risk.** If only year_of_birth is filled, the year difference can be one year too high.
- **Confidence.** High.

## charlson.sql

- **Representation.** value_as_number of MEASUREMENT or OBSERVATION with 42538860 Charlson Comorbidity Index (preference 1) or 715970 Age-adjusted Charlson comorbidity Index (preference 2). One value per person, chosen in this order: preference, then the record nearest to index_date, then the larger value.
- **Alternatives.** Recomputing the index from comorbidity rows was rejected: item 28 is recorded (E7, E11), and recomputation would not reproduce the investigators' scoring. The age-adjusted concept is accepted only when the plain index is absent for that person.
- **Basis.** A4(c), E11, E6 (no value means no row).
- **Main risk.** The ETL stores item 28 under another concept (for example a custom or 0 concept with source value), or uses the age-adjusted concept for the plain index.
- **Confidence.** Medium-high.

## sofa.sql

- **Representation.** value_as_number of MEASUREMENT or OBSERVATION with 1616852 SOFA Total Score (LOINC 96790-1, preference 1), 36684937 Sequential Organ Failure Assessment (SNOMED, preference 2) or 1616328 Sequential Organ Failure Assessment SOFA (LOINC 96789-3 panel, preference 3). One value per person, chosen as in charlson.sql.
- **Alternatives.** Summing the components (1616907, 1616439, 1617534, 1617043, 1616896, 1616355) was rejected: item 48 is the reference. The row excludes patients without a value (E6, E11). 37156961 maps to 36684937, so it is covered by the standard concept (E2).
- **Basis.** A4(c), E2, E6, E11.
- **Main risk.** The total is stored under a component or a custom concept.
- **Confidence.** Medium-high.

## isolates.sql

- **Representation.** An isolate is one result row of a blood culture of the index episode.
  - **bcm.** A MEASUREMENT row is a blood-culture row when either:
    - its test concept is a descendant of a blood-culture LOINC or SNOMED concept: 3023368 Bacteria identified in Blood by Culture, 3053320 Bacteria # 2 ..., 3049876 Bacteria # 3 ..., 3005745 Bacteria identified in Blood by Aerobe culture (and the # 2 to # 6 variants 3027095, 3017348, 3017879, 3004730, 3007827), 3006673 Bacteria identified in Blood by Anaerobe culture (and # 2 and # 3: 3027759, 3024543), 3009171 Fungus identified in Blood by Culture, 1470017 and 1469621 Fungus # 2 and # 3 identified in Blood by Culture, or 4107893 Blood culture (SNOMED); or
    - it is linked (LNK) to a SPECIMEN whose specimen_concept_id is a descendant of 4001225 Blood specimen (E9).

    The row must also belong to the index episode (A3).
  - **iso_m.** A bcm row whose value_as_concept_id is a SNOMED concept of class Organism. Generic resistance pseudo-organisms are excluded from org: 37017134 Multidrug-resistant bacteria, 45770553 Multidrug resistant organism and 4249826 Resistant bacteria.
  - **iso_o.** An OBSERVATION whose concept or value is an organism and whose value is not in NEG. It must either be linked to a bcm row, or be a blood-culture observation (blood test concept or linked blood SPECIMEN) of the index episode. It is used only for persons without iso_m.
  - **iso_p.** A bcm row whose value is Positive, Detected, Present or Yes, with a blood or generic culture test: the gct list adds 3002619 Bacteria identified in Specimen by Culture, 3024461 Microorganism identified in Specimen by Culture, 3042936, 3013867, 3011298, 3024447, 3000494, 3000372, 3036944 and 0. It is used only for persons without iso_m or iso_o, and its organism is null.
  - **aetiology.** Exact 4011683 Escherichia coli, 4209452 Klebsiella pneumoniae, 4149419 Staphylococcus aureus, 4198675 Pseudomonas aeruginosa and 4321152 Streptococcus pneumoniae. Descendants of 4166716 Enterobacterales (SNOMED 417937002) are Other Enterobacterales. Everything else, including a null organism, is Other bacteria.
  - **mdro = 1** when any of these holds:
    - the organism is a descendant of 45770553 or 37017134 (for example 37017619 Multiple drug-resistant Escherichia coli);
    - the test concept is an MDRO concept;
    - a row linked to the isolate (LNK) carries an MDRO marker, that is a row whose value is in MCS, or whose concept is in MCS with a non-negative value. MCS is the descendants of 45770553, 37017134, 37016308 Infection caused by multi drug resistant bacteria and 37017452 Drug resistance to antibacterial agent, plus 36307673 Multidrug-resistant organism (MDRO) [LOINC answer], 1621092 Multi-resistant [LOINC answer], 1988251 Multidrug resistant gram-negative organism classification and 21491103 Multiple drug resistant gram negative organism [Identifier] in Specimen by Culture.
- **Alternatives.**
  - The isolate key is the result row; one row per organism matches "one record per isolated organism" (BRIEF section 3).
  - OBSERVATION isolates are covered because ETLs often load organisms as Observation-domain concepts (SNOMED organisms have domain Observation).
  - Positive-without-organism rows are covered so that BC+ is not lost when item 97 is empty (E6: the organism stays unknown, so the aetiology is Other bacteria).
  - Joining by date or person to the specimen or to the MDRO flag was rejected (E8).
  - EPISODE co-membership was rejected (A10).
  - The five species are matched exactly, because the rows say "organism is SNOMED CT ..." (E11). Their descendants, for example MRSA 4019195 under S. aureus, fall into Other bacteria unless they are Enterobacterales. Since 37017619 MDR E. coli is under Enterobacterales, it is Other Enterobacterales.
- **Basis.** BRIEF section 3 (isolate definition), E1, E6, E8, E9, E11, A4(d), A10.
- **Main risk.**
  - The species-level rule sends sub-species or resistant variants (MRSA, MDR E. coli) out of their species column. That follows the row text literally.
  - The MDRO flag is lost if item 98 is not linked to the isolate.
  - Isolates are lost if the blood specimen is neither in the test concept nor in a linked SPECIMEN.
  - Isolates dated before index_date are lost when MEASUREMENT has no visit links.
- **Confidence.** Isolates and aetiology: medium. mdro: medium-low.

## phenotypes.sql

- **Representation.** The isolates are built as in isolates.sql. A phenotype row is a MEASUREMENT or OBSERVATION linked to the isolate (LNK) whose concept is a LOINC '[Susceptibility]' test, with this name-to-code mapping:
  - 1: ampicillin or penicillin (G, V);
  - 2: oxacillin or methicillin;
  - 3: vancomycin;
  - 4: amoxicillin+clavulanate;
  - 5: piperacillin+tazobactam;
  - 6: ceftriaxone or cefotaxime;
  - 7: cefepime;
  - 8: ceftazidime;
  - 9: ciprofloxacin;
  - 10: meropenem;
  - 11: ceftolozane+tazobactam;
  - 12: ceftazidime+avibactam.

  The value must be Resistant (4148441, 45878594), Yes, Positive, Present or Detected, or missing.
- **Alternatives.** Item 99 is a checkbox of resistance phenotypes, so a marked box is expected as one susceptibility row per drug with Resistant or no value (a missing value is accepted because the row itself states the mark). Susceptible and Intermediate (4038110, 36210475, 4307105, 45884178, 4043352, 45881795) are excluded by not being listed (E5). The name pattern is anchored to the start of the LOINC name followed by ' [susceptibility]', so 'ceftazidime' does not catch 'ceftazidime+avibactam' (E1 last resort, stated). Links rebuilt by date are rejected (E8).
- **Basis.** BRIEF section 3, E1, E5, E8.
- **Main risk.**
  - Phenotypes stored as custom concepts, or as values of a single 'resistance phenotype' attribute, are not found.
  - True AST results with only a MIC (no interpretation) would count as resistant.
  - Unlinked phenotype rows are lost.
- **Confidence.** Medium-low.

## Rows

### s3_06 Over 65
- **Representation.** Age as in age.sql; floor(age) >= 66.
- **Alternatives.** Item 8 (Over 65 Yes/No) as a stored item was rejected: the row definition says 66 or more completed years (E11), and age is available.
- **Basis.** E11, A11.
- **Main risk.** Partial birth dates (see age.sql).
- **Confidence.** High.

### s3_07 Men
- **Representation.** PERSON.gender_concept_id = 8507 MALE.
- **Alternatives.** None needed: the CDM stores sex only in PERSON.
- **Basis.** CDM PERSON.
- **Main risk.** None material.
- **Confidence.** High.

### s3_09 Fever (symptom, item 33 = 1)
- **Representation.** T-SYM with the descendants of 437663 Fever, minus the descendants of:
  - 4328373 Pyrexia of unknown origin (a previous-infection syndrome, item 75 = 14);
  - 4141062 Fever greater than 100.4 Fahrenheit (a temperature finding of item 36);
  - 4260205 Hyperpyrexia (temperature-defined).
- **Alternatives.** The removed concepts belong to other items (A9). Hyperthermia 37162916 is not under Fever.
- **Basis.** E1, A9, T-SYM.
- **Main risk.** If the ETL maps both symptom Fever and sign hyperthermia (item 36 = 2) to 437663, this row also counts the sign. The two cannot then be separated.
- **Confidence.** Medium.

### s3_10 Shortness of breath (item 33 = 3)
- **Representation.** T-SYM with the descendants of 312437 Dyspnea, minus the descendants of 317376 Tachypnea (item 40) and 437390 Hypoxemia (item 44).
- **Alternatives.** Breathlessness synonyms are all under 312437.
- **Basis.** E1, A9.
- **Main risk.** Low.
- **Confidence.** High.

### s3_11 Cough (item 33 = 2)
- **Representation.** T-SYM, descendants of 254761 Cough.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_12 Abdominal pain (item 33 = 11)
- **Representation.** T-SYM with the descendants of 200219 Abdominal pain, minus the descendants of 4167250 Renal pain, 4152353 Loin pain and 4090433 Flank pain (the s3_16 set). Renal pain is a child of Abdominal pain.
- **Basis.** E1, A9.
- **Main risk.** A renal-fossa pain mapped to a generic abdominal concept would be counted here.
- **Confidence.** High.

### s3_13 Vomiting (item 33 = 10)
- **Representation.** T-SYM, descendants of 441408 Vomiting. These include 27674 Nausea and vomiting, which is also counted in s3_18; this is intended.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_14 Dysuria (item 33 = 5)
- **Representation.** T-SYM, descendants of 197684 Dysuria.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_15 Diarrhoea (item 33 = 12)
- **Representation.** T-SYM, descendants of 196523 Diarrhea.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_16 Pain in the renal fossa (item 33 = 8)
- **Representation.** T-SYM, descendants of 4167250 Renal pain (which includes 4012551 Renal angle pain), 4152353 Loin pain and 4090433 Flank pain.
- **Alternatives.** Abdominal pain was rejected (it is item 33 = 11).
- **Basis.** E1, A9.
- **Main risk.** The ETL's choice among these three is unknown; all three are covered.
- **Confidence.** Medium-high.

### s3_17 Joint pain (item 33 = 16)
- **Representation.** T-SYM, descendants of 77074 Pain of joint.
- **Basis.** E1.
- **Main risk.** Mapping to Arthralgia-like concepts outside 77074 (none found).
- **Confidence.** High.

### s3_18 Nausea (item 33 = 9)
- **Representation.** T-SYM, descendants of 31967 Nausea, which include 27674 Nausea and vomiting.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_19 Skin lesions (item 33 = 13)
- **Representation.** T-SYM with the descendants of 4316083 Skin lesion (including 140214 Eruption), minus the descendants of:
  - 201093 Infection of skin and/or subcutaneous tissue, 4320030 Soft tissue infection and 4029043 Infection of skin (site of infection, item 45 = 6);
  - 4077967 Lesion of mucosa and 4318379 Disorder of mucous membrane (s3_23).
- **Alternatives.** Rash concepts outside 4316083 were rejected (E7).
- **Basis.** E1, A9.
- **Main risk.** The ETL maps item 33 = 13 to a concept outside Skin lesion (for example a generic 'Skin finding').
- **Confidence.** Medium.

### s3_20 Cephalalgia (item 33 = 15)
- **Representation.** T-SYM, descendants of 378253 Headache.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_21 Rib pain (item 33 = 4)
- **Representation.** T-SYM, descendants of 4182327 Rib pain.
- **Alternatives.** Chest pain was rejected (broader; E1 precise ancestor).
- **Basis.** E1.
- **Main risk.** The ETL uses Chest wall pain or Chest pain.
- **Confidence.** Medium.

### s3_22 Pollakiuria (item 33 = 6)
- **Representation.** T-SYM, descendants of 4012368 Increased frequency of urination (synonym pollakiuria; Observation domain).
- **Basis.** E1, vocabulary synonym.
- **Main risk.** Low.
- **Confidence.** High.

### s3_23 Mucous membranes lesions (item 33 = 14)
- **Representation.** T-SYM with the descendants of 4077967 Lesion of mucosa and 37016130 Lesion of oral mucosa, plus 4318379 Disorder of mucous membrane (exact: its descendants include many non-lesion disorders).
- **Basis.** E1, E7.
- **Main risk.** The ETL's concept choice is unknown.
- **Confidence.** Medium.

### s3_24 Tenesmus (item 33 = 7)
- **Representation.** T-SYM, descendants of 4120294 Anorectal tenesmus and 37205044 Tenesmus of urinary bladder. The eCRF lists it among urinary and abdominal symptoms, so both forms are kept.
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** Medium-high.

### s3_26 Tachycardia (item 38)
- **Representation.** T-SYM, descendants of 444070 Tachycardia.
- **Alternatives.** Deriving from heart rate was rejected (A11, E7).
- **Basis.** E1, E11.
- **Main risk.** The ETL stores only heart rate.
- **Confidence.** High.

### s3_27 Hypoxaemia (item 44)
- **Representation.** T-SYM, descendants of 437390 Hypoxemia.
- **Alternatives.** Deriving from SpO2 or PaO2 was rejected (A11).
- **Basis.** E1, E11.
- **Main risk.** Low.
- **Confidence.** High.

### s3_28 Hypotension (item 42)
- **Representation.** T-SYM with the descendants of 317002 Low blood pressure, minus the descendants of 201965 Shock (septic shock is item 47).
- **Alternatives.** Deriving from blood pressure was rejected (A11).
- **Basis.** E1, A9.
- **Main risk.** Low.
- **Confidence.** High.

### s3_29 Fever (sign, item 36 = 2, > 38 C)
- **Representation.** Three parts:
  - **Primary.** T-SYM with the descendants of 37162916 Hyperthermia and 4141062 Fever greater than 100.4 Fahrenheit, plus 4178904 Body temperature above reference range and 4260205 Hyperpyrexia (exact).
  - **Value form.** A temperature record (descendants of 3020891 Body temperature, 4302666 Body temperature, 3006322 and 4218834 Oral temperature, 3025163 Tympanic membrane temperature, 3025085 Axillary temperature, 3022060 Rectal temperature, 4174894 Core body temperature) in MEASUREMENT or OBSERVATION whose value_as_concept_id is 45879562 Hyperthermia (LOINC answer), 45878866 Fever (LOINC answer), 37162916, 4178904, 437663, 4141062 or 4260205.
  - **Fallback (A12).** Used only if the whole instance holds no primary or value-form record: the person's temperature record nearest to index_date (item 35), with value_as_number > 38.
- **Alternatives.**
  - Fever 437663 as an event concept was rejected (it is the symptom row s3_09).
  - The fallback rests on items 35 and 36, which share the threshold in the item label (E11). It cannot add records when item 36 is stored.
- **Basis.** E1, E3 (a temperature attribute with a hyperthermia value asserts it), E11, A12.
- **Main risk.** The ETL maps item 36 = 2 to 437663 Fever. Then the row finds only the fallback, and only if item 35 was loaded. Temperatures in Fahrenheit are not handled (A13).
- **Confidence.** Medium-low.

### s3_30 Tachypnoea (item 40)
- **Representation.** T-SYM, descendants of 317376 Tachypnea.
- **Alternatives.** Deriving from respiratory rate was rejected (A11).
- **Basis.** E1.
- **Main risk.** Low.
- **Confidence.** High.

### s3_31 Altered mental status (item 59)
- **Representation.** T-SYM, descendants of 436222 Altered mental status (Observation domain). Its children are 4162499 Transient altered mental status and 4027314 Mental health impairment (one child only).
- **Alternatives.** Confusion or delirium concepts outside 436222, and the qSOFA mentation component, were rejected (E7). Deriving from GCS was rejected (A11).
- **Basis.** E1, E7.
- **Main risk.** The ETL uses a 'Confusion' or 'Decreased level of consciousness' concept.
- **Confidence.** Medium.

### s3_32 Hypothermia (item 36 = 1, < 36 C)
- **Representation.** Three parts:
  - **Primary.** T-SYM with the descendants of 435371 Hypothermia, plus 3661548 Body temperature below reference range (exact).
  - **Value form.** A temperature record whose value is 45884826 Hypothermia (LOINC answer), 435371 or 3661548.
  - **Fallback (A12).** Used only if the instance holds no primary or value-form record: the temperature record nearest to index_date with value_as_number < 36.
- **Basis.** E1, E3, E11, A12.
- **Main risk.** As in s3_29: item 36 coded only as a number or as a source value.
- **Confidence.** Medium.
