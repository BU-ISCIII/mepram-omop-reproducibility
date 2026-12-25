# Materials of the analysts

| File | Content | Given to |
|---|---|---|
| `BRIEF.md` | Common instructions: role, rules of the exercise, study, what to compute, what to deliver and tools | All |
| `expert_practice.md` | Eleven expert practices for the analysis of OMOP-CDM data | All |
| `inputs/rows.csv` | Definition of the 105 rows of S3-S5 Table | All |
| `inputs/table_shells.md` | Empty shells of the three tables | All |
| `inputs/S1_Table_data_dictionary.txt` | Codebook of the eCRF (S1 Table), as first submitted with the article. The materials of the analysts call it data dictionary | All |
| `inputs_rules/ETL_basic_rules.md` | Basic rules of the ETL (corresponds to S4 File of the article) | Grey boxes R and B |
| `profile_reduced/` | Reduced version of the aggregated profile | Grey boxes P and B received the full version |
| `prompts/` | First message for each level, reply to continue and message with the result of the compilation. `{FOLDER}` stands for the folder of the analyst | |
| `vocabulary_md5.txt` | md5 of the vocabulary extract given to all analysts, which can be generated with `../engine/extract_vocabulary.R`. The queries do not fix the order of the rows, so a new extract may have the same rows and another md5 | |
| `frozen_md5.txt` | md5 of the materials frozen before the series | |

The definitions in `rows.csv` and the codebook are those used in the five cycles. In the corrected S1 Table, the codes of the answers quoted in rows s3_36 and s3_43 are 6 (metastatic) and 3 (moderate or severe) instead of 3 and 2.

## Reduced profile

The analysts received the output of `../engine/profile_achilles.R`: the default analyses of OHDSI Achilles 1.8 and six aggregated tables for what Achilles does not cover, with cells of five persons or fewer removed. That version is not distributed. In this one:

- cells with fewer than 10 persons or records were removed, as in S8 Table, together with every count of a concept present in fewer than 10 persons;
- all counts were rounded to the nearest 10, so that a removed cell cannot be obtained by subtraction;
- analyses by date, age or year of birth, those that cross sex with other variables, the cumulative counts of records per person and the running times of Achilles were removed;
- the file of distributions was removed, because it gives minimum and maximum values.

| File | Content |
|---|---|
| `achilles_results.csv` | One row per analysis and strata |
| `ext01_specimen.csv` | SPECIMEN records by concept, type and anatomic site |
| `ext02_event_links.csv` | MEASUREMENT and OBSERVATION records with an event field, and the linked record |
| `ext03_fact_relationship.csv` | FACT_RELATIONSHIP rows by domain, concepts and relationship |
| `ext04_episode_events.csv` | EPISODE_EVENT links by episode and concept of the linked record |
| `ext05_visit_linkage.csv` | Records by table and concept, with and without `visit_occurrence_id` |
| `ext06_source_to_standard.csv` | Records by table, standard concept and source concept |

The profile describes the instance used in the series, before the correction of the concept of pregnancy.
