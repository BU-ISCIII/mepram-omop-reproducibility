with sg as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4301351
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id in (37204304, 40481840, 4287998, 4004517, 4155973, 4164278, 4145119))
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340218
  and o.value_as_concept_id in (select concept_id from sg)
