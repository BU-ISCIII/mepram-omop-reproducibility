with hosp as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (8715, 4205408)
  union select unnest(array[8715, 4205408])
),
w1 as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340216
  union select 1340216
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from w1)
  and o.value_as_concept_id in (select concept_id from hosp)
