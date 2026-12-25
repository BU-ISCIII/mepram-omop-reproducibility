# Design of the second layer

Design, measures and acceptance criterion, fixed before any analyst specification was run. Translated from the Spanish original. How the series was conducted is described in S1 Reproducibility check of the article.

## Levels

- White box: one specification, written with knowledge of the ETL from the OMOP rules of the first layer. It is the positive control of the engine and must give 942 figures and 101 p-values. Otherwise the assessment stops before any analyst specification is run.
- Black box: three analysts (1, 2 and 3) with only the CDM, the OHDSI conventions, the vocabulary of the instance, the public codebook of the eCRF (S1 Table), the definition of each row and the expert practices (`../materials/expert_practice.md`). Their specifications are combined by a two-out-of-three vote (`vote.md`).
- Grey box: two analysts (1 and 2) with three materials each: the basic rules of the ETL (`grey1_rules`, R in the article), the aggregated profile of the instance (`grey2_profile`, P) or both (`grey3_rules_profile`, B). Each grey box starts from the frozen black box of the same analyst and is done by a new agent.

## Series of five cycles

- The black box is done in five independent cycles, each with three new analysts and their vote: 15 black-box specifications and five votes. Grey boxes are done only in cycle 1, with its analysts 1 and 2.
- The five cycles share a single freeze, made before the first analyst is launched: the same instance, instructions, materials, vocabulary extract, voting procedure and engine. The md5 of everything frozen is checked before each cycle and before each run of the engine.
- The five cycles are reported whatever their results. No cycle is repeated or replaced. If an analyst or a cycle cannot be completed, it is reported as an incident with its cause.

## Analysts

- The analysts are new read-only agents of the Opus model. They receive neither the memory nor the instructions of the project.
- They start in an empty folder and work in a folder that holds only their materials. Before each batch, temporary files of earlier sessions are moved away and a test agent checks what context a new agent receives.
- They do not see any result. They are told only whether each query compiles (`../engine/compile_check.R`), and can correct those that do not.
- Any read outside the folder of the analyst is treated as an incident by the isolation audit (`../engine/audit_isolation.R`).

## When a figure counts as reproduced

Each specification is run on the instance by the engine. S3-S5 Table are computed with the same functions from the specification and from the REDCap export, and a figure is reproduced when both print the same. There are 942 figures and 101 p-values, reported separately. The criterion uses the end-to-end measure, with the sepsis and blood culture groups of the specification itself. The measure with the groups of the source is also reported.

## Acceptance criterion

Each black-box specification and each vote must reproduce at least 801 of the 942 figures end to end (85%). The threshold applies to the figures, not to the p-values. Grey boxes have no threshold, and neither does the series as a whole, which is summarised descriptively.

The 2 x 2 table of sepsis and positive blood culture is also checked: the four groups of the white box must agree with the source patient by patient, and for each specification the matrix against the source, the kappa of each axis and the number of misclassified patients are reported.

## What is reported

For each specification: figures end to end and with the groups of the source, p-values, matrix of sepsis and blood culture, rows and groups of rows, isolation audit and compilation rounds.

For the series, for the 15 black boxes and, separately, the five votes:

- mean, standard deviation, median, minimum and maximum of the figures reproduced end to end, with the 95% confidence interval of the mean (Student's t);
- number of specifications that meet the criterion, with its exact 95% confidence interval (Clopper-Pearson);
- the same for the p-values, without a criterion;
- for each figure, how many of the 15 black boxes and of the five votes reproduce it. A figure missed by 12 or more of the 15 is a systematic failure, which points to the instance, its documentation or the definition of the row; one missed by 1 to 4 is occasional, specific to the analyst;
- for each group of rows, mean and standard deviation of the percentage of figures reproduced;
- number of specifications that classify the 3855 patients exactly in the matrix of sepsis and blood culture.

## Note added on 25 December 2026

The design above is unchanged. After the black-box series had been completed, the frozen black-box specifications of analysts 1 and 2 of cycles 2 to 5 were also revised in the three grey boxes (24 December 2026), with the same materials and model, and the results are reported with the series as a single test of 51 specifications. By then the instance had been reloaded with the concept for pregnancy corrected, which no row of the tables uses, and four files of the first layer read by the engine (p-value formatting and the reference table) had been revised. The reload left the results of the white box and of the 26 specifications of the series unchanged, and the revised engine gave the same result, cell by cell, for the white box and the 14 specifications against which it was checked.
