with hx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
),
hd as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (40480136, 4120120)
  union select 4019967
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from hd)
