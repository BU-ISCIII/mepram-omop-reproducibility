with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4004517, 4155973)
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
join @cdm.concept c on c.concept_id = o.value_as_concept_id
where o.observation_concept_id in (1340216, 1340217, 1340221, 1340223)
  and c.domain_id = 'Procedure'
