with hx as (
  select descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id = 1340204
),
uc as (
  select descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id = 36715149
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from uc)
