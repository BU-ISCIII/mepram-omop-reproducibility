with hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select 1340204
),
fs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1242869
  union select unnest(array[1242869, 37204304])
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from fs)
