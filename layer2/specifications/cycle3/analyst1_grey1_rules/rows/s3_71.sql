with icu as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4138933, 32037)
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340218, 1340204)
  and o.value_as_concept_id in (select concept_id from icu)
