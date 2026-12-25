# Two-out-of-three vote of the black box

The procedure was fixed and frozen before any black-box result was computed. Translated from the Spanish original.

## What it is

The vote is a fourth specification built from the three frozen specifications of a cycle without changing any of their queries. Each file includes the three queries of the same file as materialized subqueries (`vote_a1`, `vote_a2` and `vote_a3`) and decides by majority. It returns the interface of the brief, so it is compiled and run like any other specification. It is written by `../engine/make_vote.R`, which first checks the md5 of the three specifications.

Before voting, the output of each analyst is reduced in the same way as the engine reduces it, so that the vote starts from what each specification really counts.

## Rules

Binary rows. A person counts if returned by at least two of the three queries. The engine then restricts the row to the cohort of the vote.

Cohort. A person enters if present in at least two of the three cohorts. For each analyst, one row per person is taken, with the maximum of `sepsis` and of `bc_positive`; each is 1 in the vote if at least two analysts set it. For a person present in only two cohorts, both must agree. `index_date` is the lower median of the available dates; the engine does not use it.

Age, Charlson index and SOFA. Median of the available values. Each analyst contributes one value per person, the mean of the distinct values. A person has a value if any analyst gives one.

Isolates (S4 and S5 Table). The `isolate_id` of each analyst is arbitrary, so the common key is person and aetiology, one of the seven fixed categories of the brief. For each analyst and key, the isolates (n) and the MDRO isolates (m) are counted; the vote takes the median of each, with 0 for an analyst without the key. With one isolate per key, the usual case, an isolate exists if at least two analysts have it and is MDRO if at least two mark it so. The vote generates n isolates per key, the first m of them MDRO, with the most frequent `organism_concept_id` of the key.

Phenotypes (S5 Table). The key is person, aetiology and phenotype, with MDRO and non-MDRO isolates counted separately, because S5 Table gives percentages over MDRO isolates. The vote takes the median of each count and assigns the phenotype to the first MDRO and the first non-MDRO isolates of the key. Phenotypes of an `isolate_id` that is not among the isolates of the same analyst, and codes outside 1 to 12, are ignored, as in the engine.

## Limitations

- All vote isolates of a key carry the same `organism_concept_id`. This affects only the diagnostic count of patients with the same organisms in `isolates.csv`, not any figure.
- If a query returned the same `isolate_id` with different values, the engine would keep the first row received and the vote one chosen deterministically.

## Validation of the generator

The generator was validated before the freeze, with none of the materials of the series. The vote of three copies of the white box gave 942 figures and 101 p-values, and so did the vote of the white box and two grey-box specifications written during development.
