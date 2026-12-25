with pd as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4324124, 40482357)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                   where ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select concept_id from pd)
