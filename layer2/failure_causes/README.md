# Causes of the figures not reproduced

After the series, further instances of the same family of models traced every figure lost by the 15 black-box analysts to the element of the query that was wrong. The categories had been fixed beforehand. A cause was confirmed when correcting only that element in a copy of the query gave the result of the white box.

`causes.csv` has one row per analyst, row of the tables and cause:

| Column | Content |
|---|---|
| `analyst` | `c<N>_black<A>`, analyst A of cycle N |
| `row_id` | Row in `../materials/inputs/rows.csv`; `cohort`, error in the clinical groups |
| `figures_lost` | Figures lost, with the groups of the source for the rows and end to end minus source groups for the cohort |
| `p_only` | Only the p-value differs |
| `category` | Category of the cause (below) |
| `cause` | What was wrong |
| `etl_rule` | Rule of `../materials/inputs_rules/ETL_basic_rules.md` that the query needed |
| `rule_documented` | Whether those rules state what was needed: yes, partly or no |
| `confirmed` | Whether the correction was confirmed |
| `main_cause` | Main cause of the failure of that analyst in that row |

| Category | Meaning |
|---|---|
| Simple event | Table, concepts and descendants, value, status or type of a single record |
| Event with qualifier | "History of" and negation patterns, with the event as a value |
| Explicit link | Event fields, FACT_RELATIONSHIP, EPISODE and EPISODE_EVENT, or specimen |
| Relation to the index episode | Index date, time windows and visit |
| Calculation | Counting unit, denominators, formula or test |
| Propagated from the cohort | Consequence of an error of the same analyst in the cohort, not a separate cause |

`exposure.csv` gives, for each category, the figures whose rule needs it and the percentage lost by the analysts.
