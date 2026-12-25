-- s3_43 Liver disease (item 25 = 1 or 2), revised: history OBSERVATION (1340204 + desc, H2) with value in 194984 Disease of liver + desc (levels and item 26 types, H4) minus neoplasms 438112 + desc (item 21 code C22 maps under 194984, V2), excluding persons with the item 25 No row 40481925 + 194984 (H3, E5)
with hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 194984
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 438112
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from cs)
  and not exists (
    select 1
    from @cdm.observation n
    where n.person_id = o.person_id
      and n.observation_concept_id = 40481925
      and n.value_as_concept_id = 194984)
