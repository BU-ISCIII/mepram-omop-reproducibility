# MePRAM-Cohort: analytical reproducibility from the OMOP-CDM v5.4 instance

Code and materials of the analytical reproducibility assessment of the MePRAM-Cohort article (S1 File). The assessment asks whether the 942 figures and 101 p-values printed in S3-S5 Table, obtained from the REDCap export of the cohort, can be recomputed from its OMOP-CDM v5.4 instance. S1 Reproducibility check of the article describes the methods and the results.

| Folder | Content |
|---|---|
| `layer1/` | First layer. R code that applies the rule of each row of S3-S5 Table to the REDCap export and, translated to the CDM, to the OMOP instance, and compares the two. The rules are in `layer1/reference/rules.csv` |
| `layer2/protocol/` | Design, measures and acceptance criterion of the second layer (`design.md`) and the voting procedure (`vote.md`) |
| `layer2/materials/` | What the analysts received: brief, prompts, expert practices, row definitions, codebook of the eCRF (S1 Table), basic rules of the ETL and a reduced version of the aggregated profile |
| `layer2/specifications/` | The 51 specifications (one white box, 15 black boxes, five majority votes and 30 grey boxes), each with 83 SQL queries, and the notes in which the analysts justify them |
| `layer2/engine/` | Engine that runs a specification and evaluates it, and the other programs of the second layer |
| `layer2/audits/` | Isolation audit of the 45 analysts |
| `layer2/results/` | Aggregated results of each specification and of the series |
| `layer2/failure_causes/` | Cause of every figure lost by the black-box analysts |
| `synthetic/` | How to run the code of both layers on the public synthetic dataset, and the results that it must return |

Each folder has its own README, except `layer2/protocol/`.

## Data

This package contains no patient-level data. The REDCap export and the OMOP instance hold pseudonymised patient-level data and are not publicly available. Access is subject to the conditions given in the Data availability statement of the article. The code can be run without them on the synthetic demonstration dataset of the article (https://doi.org/10.5281/zenodo.25181117), as explained in `synthetic/README.md`. The results are aggregates: counts, percentages, statistics and p-values.

## Requirements

- R with data.table, and DBI and RPostgres for the OMOP instance. The verified run used R 4.5.2, data.table 1.17.8, DBI 1.3.0 and RPostgres 1.4.10.
- Read access to a PostgreSQL OMOP-CDM v5.4 database. Queries run in read-only transactions.
- `transcribe_blocks.R` and `audit_isolation.R` also need jsonlite; `profile_achilles.R` needs Achilles 1.8, DatabaseConnector, Java and the PostgreSQL JDBC driver, which `DatabaseConnector::downloadJdbcDrivers("postgresql")` downloads to the folder given in `DATABASECONNECTOR_JAR_FOLDER`.

## Usage

Without the REDCap export and the OMOP instance of the cohort, use the synthetic dataset and start from `synthetic/README.md`: its program runs both layers and checks the results. The commands below are for the data of the cohort.

Set the environment variables listed in `layer1/config/environment.example` (`MEPRAM_RAW_CSV`, `OMOP_DB`, `OMOP_USER`, `OMOP_PASSWORD` and, if needed, `OMOP_HOST`, `OMOP_PORT` and `OMOP_SCHEMA`). Then, from this folder:

```
Rscript layer1/run_all.R
Rscript layer2/engine/engine.R layer2/specifications/white_box output/white_box
Rscript layer2/engine/engine.R layer2/specifications/cycle1/analyst1_black output/cycle1/analyst1_black
```

The first command runs the first layer. The others run one specification each and write the same files as `layer2/results/`.

The engine takes the REDCap export as the reference. With `MEPRAM_REFERENCE=omop` it takes the OMOP translation of the first layer on the same database, which needs no export. The published results were obtained with the export.

## Notes on this version

- The analyst specifications are the frozen ones, and their md5 are in the `*_md5.txt` file next to each. Of the files with notes of the grey boxes, 24 differ from their md5, as stated in those `*_md5.txt` files, because counts below 10 quoted from the aggregated profile, and the totals from which they could be derived, were masked.
- The grey boxes of cycles 2 to 5 were run after the black-box series had been completed; `layer2/protocol/design.md` ends with a dated note on them.
- The programs were written with comments, messages and output names in Spanish and translated for publication. The calculations did not change: run on the instance, the translated engine gave the same results as the original for the white box, one black box and one majority vote.
- The vote and white-box queries were regenerated with the translated programs. They differ from the ones that were run only in comments and in names internal to the queries, so their md5 differ from those in `execution.csv`.

## Licence

GNU General Public License v3.0 (`LICENSE`).
