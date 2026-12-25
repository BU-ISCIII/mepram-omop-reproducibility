with v as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 194984
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 438112
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select c from v)
