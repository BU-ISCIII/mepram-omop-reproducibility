-- s3_45 Lymphoma (item 22 Yes), revised: history OBSERVATION (1340204 + desc, H2) with value in 432571 Malignant lymphoma + desc, excluding persons with the item 22 No row 40481925 + 432571 (H3, E5: item 21 lymphoma codes are descendants, V2)
with hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 432571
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
      and n.value_as_concept_id = 432571)
