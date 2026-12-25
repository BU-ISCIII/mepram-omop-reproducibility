with hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca
    where ca.ancestor_concept_id = 4287375
    union
    select 40492327)
