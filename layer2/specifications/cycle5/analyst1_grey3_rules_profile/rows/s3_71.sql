/* s3_71 ICU admission in the last 12 months (item 62 Yes), revised: history OBSERVATION with an attribute in
   desc(1340204) (H2) and value in desc(4138933 Admission to intensive care unit). achilles 822: 1340218 + 4138933
   (181 records). The ICU-visit branch is dropped (P2: the only visit is the ED visit). */
with
hist as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
),
icu as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4138933
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from icu)
