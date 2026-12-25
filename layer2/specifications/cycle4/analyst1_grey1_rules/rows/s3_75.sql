with v as (select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4324124, 40482357, 4177685, 37397621, 37156340))
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select c from v)
