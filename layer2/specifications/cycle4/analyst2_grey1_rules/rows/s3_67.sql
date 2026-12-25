with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (36715149, 4070667, 4145603, 4250000, 4076762, 4222407)
  union select 4042840
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from cs)
