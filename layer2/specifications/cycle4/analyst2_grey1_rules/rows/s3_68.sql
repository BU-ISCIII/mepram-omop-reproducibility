with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1242869, 40481840, 4152780)
  union select 37204304
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from cs)
