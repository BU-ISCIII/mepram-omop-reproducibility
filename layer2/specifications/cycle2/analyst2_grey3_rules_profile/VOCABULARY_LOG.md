# Vocabulary log

Source: the instance vocabulary files in vocabulary/ (release v5.0 27-AUG-25): concept.tsv, concept_relationship.tsv, concept_ancestor_direct.tsv (direct parent–child pairs only), concept_synonym.tsv, domain.tsv, relationship.tsv, vocabulary.tsv. They were searched with grep and never read whole.

The queries rely on the full @cdm.concept_ancestor of the instance. Locally, hierarchies were checked by walking concept_ancestor_direct step by step.

Web: ohdsi.github.io only.
- CDM v5.4 specification: event_id fields, FACT_RELATIONSHIP symmetry, EPISODE_EVENT, "rule out diagnoses should not be recorded".
- Themis convention pages (index, condition_occurrence, observation, tag pages). No microbiology or negation convention was found there.

| # | Search (grep pattern / relation) | Finding used |
|---|---|---|
| 1 | Visit concepts 9201, 9202, 9203, 262 | ER = 9203, ER+IP = 262; their descendants define the index visit |
| 2 | "History of" SNOMED concepts, 'Maps to' / 'Maps to value' | They map to 1340204 *History of event* plus the condition as value, e.g. 4214956, 4215685, 4207283 → 1340204; 4163874 → 1340204 + 4329847 |
| 3 | Descendants of 1340204 | Two chains: "within" (1340219 > 1340225 > 1340224 > 1340218 > 1340226 > 1340222 > 1340220 > 1340216 > 1340223 > 1340221 > 1340217) and "longer than" (1340206 and below) |
| 4 | "No history of" / negated findings | 1243831, 45763843 are standard but sit outside the finding hierarchies; qualifiers 4032324, 4030249 |
| 5 | Answer names: no, absent, negative, not detected, known absent, none, no growth | 4188540, 4132135, 9189, 9190, 4253629, 4124462, 4139623; many vocabularies have a "No" concept, hence matching on the exact lower-case name |
| 6 | Positive answers and interpretations | 9191 Positive, 4126681 Detected, 4181412 Present, 4188539 Yes; High 4328749, Above 4084765, Abnormally high 4155142; Low 4267416, Below 4083207, Abnormally low 4155143 |
| 7 | Susceptibility values | 4148441 Resistant, 4038110 Susceptible, 4043352 Intermediate, 4307105 Sensitive; LOINC answers 45878594, 36210475, 45881795, 45884178, 1472220 |
| 8 | Sepsis / septic shock | 132797 *Sepsis*; 196236 *Septic shock* is not under 132797; some "septic shock co-occurrent…" concepts are |
| 9 | Symptoms (item 33) | 437663 Fever; 4328373 PUO; 312437 Dyspnea; 254761 Cough; 200219 Abdominal pain, with 4167250 Renal pain under it; 4152353 Loin pain; 4090433 Flank pain; 4010657 Renal angle tenderness; 441408 Vomiting; 197684 Dysuria; 196523 Diarrhea; 77074 Pain of joint; 31967 Nausea; 4316083 Skin lesion; 378253 Headache; 4182327 Rib pain; 4012368 Increased frequency of urination (synonym Pollakiuria), 200843; 4077967 Lesion of mucosa, 4318379 |
| 10 | Tenesmus | 4149860 *Tenesmus* is deprecated and has no 'Maps to'; standard 4120294 *Anorectal tenesmus*, 37205044 *Tenesmus of urinary bladder*; source concepts 4279274, 35211337, 45602017, 45908185, 45914541 |
| 11 | Signs (items 36–44, 59) | 444070, 437390, 4306572, 40493512 (Measurement domain), 317002, 37162916 Hyperthermia (under 4166729 → 4178904, not under Fever), 4178904 is the parent of 437663, 317376, 436222 (Observation domain), 3661548 ⊃ 435371 |
| 12 | Vital-sign tests | 3027018, 4301868; 3016502, 40762499, 4020553; 3004249, 3012888, 3027598, 4152194, 4239021, 4298391, 4326744, 37168599, 4108290; 3020891, 4302666; 3024171, 4313591, 4108446 |
| 13 | Comorbidities | 201820; 4242843, 4153516 (Observation), 433740; AIDS 4267414 under secondary immunodeficiency; HIV 439727; 438112 vs 443392; haematological branches 4189640, 4212328, 4147164, 4173971, 432571, 317510, 437233, 443743, 4175485; 46271022, 198185; 316139; 4186898, 255573; 381591; 321052; 4182210; 194984, 4212540; 4329847 ⊃ 314666; 255334; 4027663; 374022 |
| 14 | Scores | qSOFA 1616732 (LOINC 96791-9), 506600; SOFA 1616852 (96790-1), 36684937, 1616328 (96789-3 panel); Charlson 42538860, 715970 (age-adjusted) |
| 15 | Age | 3022304 (LOINC Age, Observation domain), 4314456, 4265453; unit 9448 year |
| 16 | Admissions | 8715 *Hospital admission* (Observation domain); 4205408, 4214577, 45884746; ICU 4138933 (not under 8715), 45877945 |
| 17 | Surgery and procedures | 4301351 *Surgical procedure*; 1242869, 40481840; 37204304 *Implantation procedure* (Z97 mapping target together with 1340204); 4004517 *Ambulatory surgery*; 4155973 *Outpatient procedure*; "Invasive procedure" → 4044378 *Open approach*; transplants 4300185, 4120445, 37154552, 4322471 |
| 18 | Devices and insertion procedures | 4124377, 4121349, 4214115, 4322380; 4070667, 4257824 ⊃ 4250000; 4063122, 4227418 (parent 4140528); 4122288, 4188466, 40492327 (Z98.2 target); 4102679, 4014682, 42538119 (Z95.2 target), 4145119, 4165384; generic devices 4169265, 4223622, 4205702, 4060422, 4306146, 4139147 |
| 19 | Dialysis | 4120120, 46273700, 40480136, 4019967 (Z99.2 target), 4146536, 4032243, 45876925, 36310349; 4324124, 40482357, 45880237 |
| 20 | ATC J | 21602795 (ATC 1st); 2nd level J01 21602796, J02 21603071, J04 21603089, J05 21603126, J06 21601245, J07 21601278. The whole of J is kept because item 89 is "direct coding to ATC J hierarchy" |
| 21 | Infection hierarchy and sites | 432250 *Infectious disease*; site ancestors in RATIONALE_3 template S; 132736 *Bacteremia*, 4331670 *Infection of bloodstream*; 4311853 upper UTI and biliary infection both under 4028062 |
| 22 | Carrier / colonisation | 4280828 *Carrier of infectious organism* (Observation domain) |
| 23 | Organisms | root 4259632 *Organism*; 4011683, 4209452, 4149419, 4198675, 4321152 match the SNOMED codes in rows.csv; 4166716 *Enterobacterales*; 4019195 MRSA (a separate concept); 37017134, 37118023 (under 4249826) and 45770553 are generic resistance-class "organisms" |
| 24 | Blood specimen and culture tests | 4001225 *Blood specimen* (excluded 762635, 4002219, 764128); LOINC 'Has system' 1029919, 1029928, 1029929, 1029931, 1029932, 1029933, 1012572; 'Has method' 1028950, 1028852, 1028871, 1028872, 1029180, 1029343, 1018625, 1018626, 1029097; 3002619 (6463-4), 3023368 (600-7); 4107893, 46273413, 4189544; SNOMED 'Has specimen' |
| 25 | MDRO concepts | 37016308, 4249827, 37017134, 45770553, 36307673, 1621092, 1988251, 21491103 |
| 26 | Susceptibility tests (LOINC) | 3035366, 3022324, 3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628, 3009403, 3025242, 3004705, 3009016, 3014271 |
| 27 | CDM field concepts | 1147049 / 1147822 specimen_id; 1147138 / 1147729 measurement_id; 1147165 / 1147762 observation_id; 1147127 / 1147663 condition_occurrence_id; 1147082 / 1147810 procedure; 1147094 / 1147707 drug; 1147115 / 1147693 device; 1147070 / 1147869 visit; 756290 / 798885 episode. Domain ids for FACT_RELATIONSHIP: Condition 19, Measurement 21, Observation 27, Specimen 36, Procedure 10, Drug 13, Device 17 |
| 28 | Checked after delivery | 4029048 is *Quetiapine fumarate*, cited by mistake in RATIONALE_2 (see the erratum in RATIONALE_3); *Disorder of skin* is 4317258 |
