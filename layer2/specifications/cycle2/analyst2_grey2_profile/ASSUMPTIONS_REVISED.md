# Global decisions revised with the aggregated profile

These decisions replace the corresponding parts of ASSUMPTIONS.md (G1, G2, G8, G9, G11) for the files listed in CHANGES.md. Unchanged files keep the spec_start rules. I checked them against the profile (R8).

## R1. Index visit (replaces G1 in changed files)
- Every person has exactly one VISIT_OCCURRENCE, an Emergency Room Visit 9203 (AR 200/201: 3855 persons, 3855 records; AR 203: one visit concept per person).
- index_date is its visit_start_date. The fallbacks of G1 can never fire. Unchanged files keep them; they give the same date.

## R2. ED episode versus history (replaces the date-based rules of G2)
- The visit link decides what belongs to the presenting episode (E10):
  - symptoms, signs, sepsis, septic shock, site of infection, empirical antibiotics, ED cultures and their organisms carry the ED visit (ext05; AR 226);
  - previous infections (conditions), previous antibiotics (drugs) and the microbiology of previous infections and colonisations carry none.
- ext04 confirms it: one Disease Episode (32533, object 432250) per person groups only visit-linked records.
- Dates are used only where a row defines a window (s3_60, s3_66, s3_72).

## R3. Site of infection (replaces template S)
- Item 45 is a CONDITION_OCCURRENCE with condition_status_concept_id 32890 *Admission diagnosis* (AR 414/416: 3855 records, one per person).
- Each of the 12 concepts maps one-to-one to an item-45 code (ext05). Exact ids are used.

## R4. Microbiology structure (replaces G8/G9 in cohort, isolates, phenotypes, s3_66, s3_69)
- **Specimens** (ext01):
  - 4001225 *Blood specimen* = item 96 (ED blood culture form only);
  - 4048506 *Specimen* = items 76, 83 and 101;
  - 4046280 *Urine specimen* = item 100 = 1.
- **Links** (ext02):
  - culture MEASUREMENT → SPECIMEN (field 1147049);
  - organism OBSERVATION (observation_concept_id = organism) → culture MEASUREMENT (field 1147138);
  - MDRO flag OBSERVATION 37017134 (value 9191 Positive / 9189 Negative) → organism (field 1147165);
  - susceptibility MEASUREMENT (value 45878594 Resistant) → organism (field 1147165).
- **Blood-culture record** = a measurement linked to a blood specimen. Its value 9191/9189 is item 95 (AR 1822).
- **Previous infection vs colonisation** (ext03): the organism is linked through FACT_RELATIONSHIP either to the item-75 condition (*Has causative agent*) or to the carrier observation 4280828.

## R5. Yes/No history items and their negations (confirms G6/G7)
- **Yes answers** (AR 822):
  - comorbidities and items 66–73 = 1340204 + value;
  - items 60, 62, 63, 64 = 1340218 + value;
  - items 61, 65 = 1340216 + value.
- **No answers** use sibling attributes: 40481925 (findings), 4166732 (procedures), 4189457 (altered mental status, hypoxaemia) and 4168192 (vasopressors).
- Vocabulary check: these sit under 4086921 *Situation with explicit context* and are not descendants of 1340204, so the history branches of spec_start never accept them.
- Every Yes/No pair adds up to 3855 records, except liver disease (3893) and the admission pair (6653 for items 60 and 61 together).
- The "No" answers of the sign items are normal-finding conditions (4297303, 4049362, 4065875, 4337838), outside every concept set.

## R6. Value maps read from the profile
| Item | Value | Concept |
|---|---|---|
| 73 | Yes | 37204303 |
| 69 | Yes | 36715149 |
| 64 | Yes | 37204304 (under 1340218) |
| 8 | Yes | 4010349 |
| 99 | codes 1–12 | the 12 LOINC susceptibility concepts listed in CHANGES.md |

## R7. Text matching (G11)
No longer used in cohort.sql, isolates.sql, phenotypes.sql or s3_66.sql. Concept ids and links read from the profile replace it.

## R8. Unchanged files, checked against the profile
- **Symptoms** (CONDITION_OCCURRENCE): 437663, 312437, 254761, 200219, 441408, 197684, 196523, 4012551, 77074, 31967, 4316083, 378253, 4182327, 4077967; OBSERVATION 4012368; tenesmus = concept 0 with source 4149860.
  - The spec_start concept sets catch each of them.
  - The subtractions in s3_09 (4328373) and s3_12 (4012551 under 4167250) are needed. Vocabulary: 4012551 descends from 200219 and 4167250; 4328373 descends from 437663.
- **Signs**: 444070, 437390, 317002, 4178904 (item 36 = 2), 317376, 435371, observation 436222.
  - Item 36 = 4178904 / 435371 / 4337838, adding up to 3855. The symptom fever is 437663.
- **Comorbidities**: values 201820, 4242843, 443392/432851 plus item-21 types, 46271022, 319835, 255573, 381316, 321052, 4182210, 194984, 4329847, 432571, 317510, 255334, 4027663, 4267414, 374022.
  - Each is a descendant of its row's set.
  - The only crossing found was 4246127 under 194984, fixed in s3_43. Skin-cancer values under 4316083 are already removed in s3_19.
- **Risk factors**:
  - s3_59: 1340218 + 8715;
  - s3_62: 1340216 + 8715;
  - s3_63: 4214115;
  - s3_65: 1340216 + 4004517;
  - s3_68: 1340218 + 37204304;
  - s3_70: 1340218 + 4301351. Vocabulary: 4145884, 4188466, 4208341 and 4004517 descend from 4301351 but are removed by its exclusions;
  - s3_71: 1340218 + 4138933;
  - s3_72: carrier date;
  - s3_73: 4145884 (under 4145119);
  - s3_74: 4120120;
  - s3_75: 4324124;
  - s3_76: 4227418;
  - s3_77: 4188466.
- **Scores**: 42538860, 1616732 and 1616852 are MEASUREMENTs with value_as_number (AR 1815).
- **Age**: the instance holds no recorded age (AR 800/1800), so age.sql keeps the computation from PERSON.
- **Inert branches**: there are no DEVICE_EXPOSURE records, and PROCEDURE_OCCURRENCE holds only 3655896 (AR 600). The device and procedure branches of unchanged files add nothing.
