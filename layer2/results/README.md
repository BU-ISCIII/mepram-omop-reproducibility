# Results

Aggregated results of each specification, with the folder names of `../specifications/`, as written by the engine when the series was run. Column names and labels were translated from Spanish.

| File | Content |
|---|---|
| `cells.csv` | Every cell of S3-S5 Table from the export (`shown_raw`, `value_raw`) and from the specification (`shown_omop`, `value_omop`), and whether they are the same as printed and exactly |
| `cell_summary.csv` | Number of equal cells by table (0 = all) and type |
| `rows.csv` | Cells reproduced in each row |
| `patients_binary_rows.csv` | For each binary row, patients counted in both sources, in one or in neither |
| `groups.csv` | Clinical group of the patients in each source |
| `continuous.csv` | Patients with equal and different age, Charlson index and SOFA |
| `isolates.csv` | Comparison of the isolates |
| `execution.csv` | Rows returned, running time, error and md5 of each query |
| `provenance.csv` | Specification, md5 of the export and checks of the specification |

In `mode`, `end_to_end` uses the clinical groups of the specification (the measure of the criterion) and `source_groups` those of the export.

`series/` summarises the 51 specifications of the test:

| File | Content |
|---|---|
| `specifications.csv` | One row per specification |
| `grey_box_pairs.csv` | Each grey box against the black box it revised: figures, figures recovered, figures still missed (inherited) and new errors |
| `series.csv` | Summary of the 15 black boxes and of the five votes |
| `figures.csv` | For each figure, how many analysts and votes reproduce it |
| `systematic_failures.csv` | Figures missed by at least 12 of the 15 analysts, by row |
| `sections.csv` | Figures reproduced by section of the tables, for each specification |

In `series/`, `c<N>_black<A>` is analyst A of cycle N, `c<N>_vote` its vote and `c<N>_grey<G>_<A>` grey box G (1, R; 2, P; 3, B) of analyst A of cycle N.
