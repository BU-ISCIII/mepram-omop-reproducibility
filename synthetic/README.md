# Running the code on the synthetic dataset

The REDCap export and the OMOP instance of the cohort are not public. The synthetic demonstration dataset (100 synthetic patients, https://doi.org/10.5281/zenodo.25181117) allows the code of both layers to be run without them, and `expected/` gives the results that it must return.

This checks the software, not the reproducibility of the article. The results on this dataset are compared only with each other, never with those of the cohort, whose values the dataset does not reproduce. It has no positive blood culture with a fungus and no positive blood culture before admission, the two situations that made several analysts classify patients in the wrong clinical group. Agreement between specifications on this dataset therefore says nothing about their agreement on the cohort.

## Database

Follow HOW TO LOAD in the README of the dataset. The expected results were obtained with:

- PostgreSQL 16 and the tables of the OHDSI CommonDataModel DDL, release v5.4.2 (`inst/ddl/5.4/postgresql`), after replacing `@cdmDatabaseSchema` with the name of the schema (`cdm`);
- the Athena vocabularies, version v5.0 27-AUG-25. The queries use the concept hierarchy, so another version may change some results. `select vocabulary_version from cdm.vocabulary where vocabulary_id = 'None'` gives the version loaded;
- version 1.0 of the dataset (md5 of its `MD5SUMS.txt`: c1623b96322de9917bf0170206d531f1).

## Usage

Set `OMOP_DB`, `OMOP_USER` and `OMOP_PASSWORD` (and, if needed, `OMOP_HOST`, `OMOP_PORT` and `OMOP_SCHEMA`). From the folder of the package:

```
Rscript synthetic/run_synthetic.R output/synthetic
Rscript synthetic/run_synthetic.R output/synthetic cycle1/analyst1_black cycle1/vote_black
Rscript synthetic/run_synthetic.R output/synthetic all
```

The first command runs the first layer and the white box, the second two other specifications and the third all 51. The program ends with `RESULT: as expected` if every cell is the same as in `expected/`.

It runs the engine with `MEPRAM_REFERENCE=omop`: without the export, each specification is compared with the OMOP translation of the first layer on the same database. The programs can also be run one by one:

- `layer2/engine/engine.R`, with `MEPRAM_REFERENCE=omop`;
- `layer2/engine/compile_check.R`, which checks that the queries compile, with no other setting;

Do not use `layer1/run_all.R` to check this dataset: it is written for the cohort, compares the results with the values of the cohort and ends with `omop NO` and exit status 1.

`make_white_box.R` and `make_vote.R` need no database: they write again the queries of `layer2/specifications/white_box` and of the votes.

## Expected results

| File | Content |
|---|---|
| `expected/layer1_cells.csv` | The 1043 cells of S3-S5 Table computed by the first layer: exact value and value as printed |
| `expected/layer2_cells.csv` | The same cells, as printed, for each of the 51 specifications |
| `expected/layer2_summary.csv` | For each specification, figures (of 942) and p-values (of 101) equal to those of the first layer |
