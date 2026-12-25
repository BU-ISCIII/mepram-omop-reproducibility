with ap as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4155973, 4004517)
  union select 4322976
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340216, 1340223, 1340221, 1340217, 1340204)
  and o.value_as_concept_id in (select concept_id from ap)
