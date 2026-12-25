# First layer: S3-S5 Table from the REDCap export and from the OMOP instance

This folder holds the R code of the reproducibility check of S3-S5 Table of the MePRAM-Cohort article. The tables give the descriptive characterisation of the cohort, obtained from its REDCap export by applying one rule to each row and the tests stated in their footnotes.

The check applies the same rules to the REDCap export and, translated to the CDM, to the OMOP-CDM v5.4 instance loaded from it by the MePRAM-Cohort ETL. It computes every cell of the three tables from each source and requires the two sources to agree, cell by cell and person by person. The values printed in the article are reported next to them for information.

The method is described in `docs/method.md`, and the rule of every row in both sources is in `reference/rules.csv`.

## Data

It contains no patient data. The REDCap export and the OMOP instance hold pseudonymised patient-level data and are not publicly available. Access is subject to the conditions given in the Data availability statement of the article. The code writes only aggregates: counts, statistics and p-values.

## Results of the verified run

| Comparison of the OMOP instance with the REDCap export | Figures | p-values |
|---|---|---|
| Same printed value | 942 of 942 | 101 of 101 |
| Same exact value | 942 of 942 | 100 of 101 |

The p-value whose exact value differs is that of age (Kruskal-Wallis test, 2.157e-30 in the export and 2.149e-30 in the instance; both are printed as <0.0001). Age in the instance is the number of completed years between `birth_datetime` and `visit_start_date`, and it differs from the age field of the export in 3 of the 3855 patients.

Person by person, the 3855 patients are linked between the two sources by their record identifier. The two sources classify every patient in the same way in each of the 77 binary rows, and they give the same clinical group, Charlson index and SOFA score to every patient (SOFA is missing in both sources for 761 patients). The same 1826 patients have isolates in both sources, and each of them has the same organisms, the same number of MDRO isolates and the same counts of phenotypes 1 to 12.

The values of that run are in `expected/cells.csv`, and `expected/provenance.csv` gives the md5 of the export, the OMOP instance and the software versions. `run_all.R` reports whether a new run gives the same values.

## Requirements

- R, with the package data.table. The verified run used R 4.5.2 and data.table 1.17.8.
- For the OMOP instance, the packages DBI and RPostgres (verified with DBI 1.3.0 and RPostgres 1.4.10) and read access to a PostgreSQL OMOP-CDM v5.4 database. The queries in `sql/` only read.

## Usage

The sources are given by environment variables. Each source is used if its variables are set, so the code can run with either source or with both. Only with both does it compare the two sources.

| Variable | Meaning |
|---|---|
| `MEPRAM_RAW_CSV` | Path to the REDCap export |
| `OMOP_DB` | Name of the PostgreSQL database that holds the OMOP instance |
| `OMOP_USER`, `OMOP_PASSWORD` | Credentials for that database |
| `OMOP_HOST`, `OMOP_PORT` | Server (defaults: `localhost` and `5432`) |
| `OMOP_SCHEMA` | Schema of the CDM tables (default: `cdm`) |
| `MEPRAM_OUTPUT` | Output folder (default: `output/` in this folder) |

`config/environment.example` lists the same variables. They can be set in the shell session or in a file `.Renviron` in this folder, which git ignores. The password is better typed in the session than stored in a file. Then, from this folder:

```
Rscript run_all.R
```

The code reads the credentials from the environment and never writes or prints them.

## Output

| File | Content |
|---|---|
| `tables.csv` | Every cell as each source prints it, next to the value printed in the article |
| `cells_vs_tables.csv`, `summary_vs_tables.csv` | Each cell of each source against the value printed in the article, and the summary by appendix (for information) |
| `raw_vs_omop_cells.csv`, `summary_raw_vs_omop.csv` | The two sources cell by cell |
| `concordance_binary_rows.csv`, `concordance_continuous.csv`, `concordance_isolates.csv` | The two sources person by person (counts of patients only) |
| `omop_metadata.csv` | CDM and vocabulary versions and row counts of the OMOP instance |
| `differences_from_expected_*.csv` | Only if a source does not give the values of `expected/cells.csv` |
| `session_info.txt` | R session information |

## Contents

| Path | Content |
|---|---|
| `run_all.R` | Entry point |
| `R/utils.R` | Constants, rounding, statistical tests and equivalence criteria |
| `R/source_raw.R` | Reads the REDCap export and applies the rules |
| `R/source_omop.R` | Reads the OMOP instance and applies the OMOP translation of the rules |
| `R/tables.R` | Computes every cell of the three tables from either source |
| `R/compare.R` | Comparisons with the tables, between sources and person by person |
| `sql/` | Queries to the OMOP instance (`@cdm` stands for the schema) |
| `reference/appendix_tables.csv` | The printed tables, one row per cell, and the format in which the code prints each p-value |
| `reference/rules.csv` | The rule of every row in each source and its test |
| `reference/omop_concepts.csv` | OMOP concepts used by the rules |
| `reference/organism_taxonomy_snomed.csv` | Taxonomic group of each organism code of the export |
| `expected/` | Values of the verified run and their provenance |
| `docs/method.md` | Method |

## Licence

GNU General Public License v3.0 (`../LICENSE`).
