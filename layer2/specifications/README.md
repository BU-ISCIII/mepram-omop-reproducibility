# Specifications

| Folder | Specification | Name in the article |
|---|---|---|
| `white_box/` | Written by the authors with knowledge of the ETL (`../engine/make_white_box.R`) | White box |
| `cycle<N>/analyst<A>_black/` | Analyst A of cycle N | Black box |
| `cycle<N>/vote_black/` | Two-out-of-three vote of the three black boxes of cycle N (`../engine/make_vote.R`) | Majority vote |
| `cycle<N>/analyst<A>_grey1_rules/` | Black box of analyst 1 or 2 of cycle N revised with the basic rules of the ETL | Grey box R |
| `cycle<N>/analyst<A>_grey2_profile/` | Revised with the aggregated profile | Grey box P |
| `cycle<N>/analyst<A>_grey3_rules_profile/` | Revised with both | Grey box B |

Each folder holds 83 queries: `cohort.sql`, `age.sql`, `charlson.sql`, `sofa.sql`, `isolates.sql`, `phenotypes.sql` and one file per binary row of S3 Table in `rows/`. `@cdm` stands for the schema of the CDM tables. The interface of each file is in section 5 of `../materials/BRIEF.md`.

The analysts also wrote their assumptions (`ASSUMPTIONS.md`), the reasons for each query (`RATIONALE*.md`), the searches in the vocabulary (`VOCABULARY_LOG.md`) and, in the grey boxes, the changes made to the black box (`CHANGES.md`, `ASSUMPTIONS_REVISED.md`). The files of the analysts were not corrected or edited, except for the masked counts explained in the main README.
