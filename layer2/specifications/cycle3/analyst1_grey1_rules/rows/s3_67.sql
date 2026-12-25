with dv as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (36715149, 4023112)
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340204
  and o.value_as_concept_id in (select concept_id from dv)
