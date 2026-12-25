# Method

## 1. Objective

The descriptive characterisation of MePRAM-Cohort (S3-S5 Table of the article) is obtained from the REDCap export of the cohort by applying a set of rules, one for each row of the tables, and the statistical tests stated in the footnotes of the tables. The check asks whether the same descriptive is obtained from the OMOP-CDM v5.4 instance of the cohort when the same rules, translated to the CDM, are applied to it. Reproducibility is understood in this sense: the same data, captured once in REDCap and transformed by the ETL into the CDM, and the same rules must give the same results.

## 2. What is compared

Every printed cell of the three tables is in `reference/appendix_tables.csv`: 1043 cells, of which 942 are figures (counts, percentages, medians, interquartile range limits, means and standard deviations) and 101 are p-values. The file gives the layout of the cells, the value printed in the article (`printed`) and the format in which the code prints each p-value (`p_format`): with the decimals of the value given there or, when a threshold is given, as below that threshold or, if the p-value is above it, with two significant digits.

| Appendix | Content | Rows | Figures | p-values |
|---|---|---|---|---|
| 3 | Characteristics of the study population by clinical group | 81 | 810 | 81 |
| 4 | Aetiology of the blood-culture isolates | 9 | 51 | 7 |
| 5 | Resistance phenotypes of the blood-culture isolates | 15 | 81 | 13 |

S3 Table has five columns (Overall and the four clinical groups Sepsis+/BC+, Sepsis+/BC-, Sepsis-/BC+, Sepsis-/BC-). S4 and S5 Table have three (Overall and the two groups with a positive blood culture, Sepsis+/BC+ and Sepsis-/BC+). Rows without a p-value (Total isolates and Total patients with bacteraemia) print "-".

## 3. Sources

- The REDCap export of MePRAM-Cohort: 3855 patients, with one record per patient and one record per instance of each repeating form. The md5 of the file used for the verified run is in `expected/provenance.csv`.
- The OMOP-CDM v5.4 instance of MePRAM-Cohort (PostgreSQL), loaded from that export by the MePRAM-Cohort ETL, whose basic rules are part of the supporting information of the article. Each patient is one person with one visit_occurrence (the emergency department visit), and `person.person_source_value` is the REDCap `record_id`.

Both sources hold pseudonymised patient-level data and are not distributed with this repository.

## 4. Design

The rules are applied to the REDCap export (column `rule_raw` of `reference/rules.csv`) and, translated to the CDM (column `rule_omop`), to the OMOP instance. The code computes every cell of the three tables from each source (`tables.csv`) and compares the two sources cell by cell and person by person (section 9). Each source is also compared with the values printed in the article, for information.

A rule may not depend on the order in which the ETL loaded the records. The CDM does not keep the REDCap instance number of a repeating form, so a rule such as "the first record of the form" could only be translated as "the first record inserted", which depends on load order. None of the rules does.

## 5. Equivalence criteria

- Counts must be identical.
- A figure with decimals (percentage, median, mean, standard deviation or limit of the interquartile range) matches if it equals the printed value when rounded half up to the printed number of decimals.
- A p-value printed as a value matches if it equals the printed value when rounded half up to the printed decimals. A difference of one unit in the last printed decimal is not a match.
- A p-value printed as a threshold ("<0.0001") matches if the computed value is below the threshold.

As a secondary measure for p-values, the output says whether the computed and the printed value lie on the same side of 0.05.

## 6. Statistical tests

The tests are those stated in the footnotes of the three tables.

| Rows | Test |
|---|---|
| Patients (S3 Table) | Chi-squared goodness-of-fit test of the four group sizes against equal sizes |
| Age, Charlson index, SOFA (S3 Table) | Kruskal-Wallis test across the four groups, on the non-missing values |
| Binary rows (S3 Table) | Pearson chi-squared test without continuity correction, 2x4 table (yes/no by group) |
| Aetiologies (S4 Table) | Pearson chi-squared test without continuity correction, 2x2 table (this aetiology vs the other isolates, Sepsis+/BC+ vs Sepsis-/BC+) |
| Resistance phenotypes (S5 Table) | Pearson chi-squared test without continuity correction among multidrug-resistant isolates, 2x2 table (phenotype yes/no, Sepsis+/BC+ vs Sepsis-/BC+) |
| Total MDRO isolates (S5 Table) | Pearson chi-squared test without continuity correction among all isolates, 2x2 table (MDRO yes/no, Sepsis+/BC+ vs Sepsis-/BC+) |

Medians and interquartile ranges use type 6 percentiles (the definition used by SPSS). Rounding is half up. Percentages are computed over all patients of the column in S3 Table, over all isolates of the column in S4 Table and over the multidrug-resistant isolates of the column in S5 Table.

## 7. Shared definitions

| | REDCap export | OMOP instance |
|---|---|---|
| Patient | the record without a repeating instrument | the person, with its visit_occurrence |
| Sepsis | field `sepsis` = 1 | condition_occurrence 132797 (Sepsis) |
| Positive blood culture | any instance of the form `hemocultivo_de_urgencias` with `hemo_positivo_si_no` = 1 | culture measurement (section 8) whose event (field 1147049, specimen.specimen_id) is a specimen 4001225 (Blood specimen), with value 9191 (Positive) |
| Admission date | `fecha_ingreso_urgencias` | `visit_start_date` |
| Age | field `edad` | completed years between `birth_datetime` and `visit_start_date` |
| Isolate | positive instance of `hemocultivo_de_urgencias` | organism observation whose event (field 1147138, measurement.measurement_id) is a blood-culture measurement |
| Organism | SNOMED code in `microorganismo` | `observation_concept_id` of the organism observation (`value_source_value` keeps the source code) |
| Multidrug-resistant isolate | `bmr_etiologia` = 1 | observation 37017134 (Multidrug-resistant bacteria) with value 9191 (Positive) whose event (field 1147165, observation.observation_id) is the isolate |
| Resistance phenotype k | `fenotipo_resistencia___k` = 1 | susceptibility measurement attached (field 1147165) to the organism observation of the isolate, whose concept maps to phenotype k (`R/source_omop.R`) |

Aetiology groups (S4 Table): the five species named in the table by their SNOMED code; Other Enterobacterales, any descendant of SNOMED 417937002 (Enterobacterales); Other bacteria, the rest. In the REDCap export the taxonomy comes from `reference/organism_taxonomy_snomed.csv`; in the OMOP instance, from its own CONCEPT_ANCESTOR table.

The rule of every row, in both sources, is in `reference/rules.csv`, and the concepts used are listed in `reference/omop_concepts.csv`.

## 8. ETL conventions that shape the translation

- The CDM keeps no REDCap instance number (section 4).
- When the infectious syndrome of a prior infection is missing, the ETL assigns concept 4327875 (Infection of uncertain etiology). Whether the syndrome was filled in is only visible in `condition_source_value` (NULL when it was not), so the translation of "Infection < last 12 months" requires it to be filled in.
- Prior antibiotic treatments are loaded as drug_exposure without `visit_occurrence_id`. Treatments without a date get a start date 90 days before admission, so the rule of "Antibiotics < last 3 months", which keeps undated records, keeps them in both sources.
- Prior infections and colonisations are linked to their organism observation by fact_relationship 44818768 (Has causative agent). Undated colonisations get a carrier observation dated 365 days before admission, so in the instance the rule of "MDRO colonisation < last 12 months" also requires a linked organism.
- Each culture is a measurement whose event (field 1147049) is its specimen. It carries the LOINC test that names the specimen and the kingdom of the organism found: for blood, 600-7 Bacteria, 601-5 Fungus and 5883-4 Virus identified in Blood by Culture, 38401-6 Protozoa identified in Specimen for a protozoon and 11475-1 Microorganism identified in Specimen by Culture for a record without organism. A negative culture carries the bacteria test. Blood cultures are therefore told apart by their specimen.
- Event fields point to the primary key of the linked table: 1147049 specimen.specimen_id, 1147138 measurement.measurement_id and 1147165 observation.observation_id.
- The resistance phenotypes hang from the organism observation and are loaded only for MDRO isolates.
- The MDRO observation is loaded with value 9191 (Positive) when the field is 1 and with value 9189 (Negative) when it is 0, so the rules require value 9191.
- All concepts are standard in the vocabulary of the instance. Diabetes without complication is 201820 (Diabetes mellitus). Tenesmus, whose concept 4149860 has no standard equivalent, is loaded with concept 0 and keeps 4149860 as `condition_source_concept_id`. Pollakiuria (4012368 Increased frequency of urination) is in the Observation domain and is loaded as an observation with no value.

## 9. Comparisons

- The REDCap export and the OMOP instance are compared cell by cell, by printed value and by exact value (a relative difference of at most 1e-9 counts as the same value) (`raw_vs_omop_cells.csv`). `tables.csv` gives every cell as each source prints it, next to the value printed in the article.
- For information, each source is compared with the values printed in the article (`cells_vs_tables.csv`, summarised in `summary_vs_tables.csv`).
- They are also compared person by person, linking `record_id` to `person_source_value`. For every binary row the output gives the number of patients counted in both sources, only in one of them or in neither. For age, Charlson index and SOFA it gives the number of equal and different values. For the isolates it gives the number of patients with the same organisms (with multiplicity), the same number of MDRO isolates and the same counts of each phenotype. Only these counts are written.
- Each source is compared with `expected/cells.csv`, the values of the verified run. Every cell must print the same, and the exact value must agree where it was stored exactly.
