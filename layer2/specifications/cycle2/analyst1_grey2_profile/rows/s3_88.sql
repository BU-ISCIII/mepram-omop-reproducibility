with ss as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4193176, 72410, 141663, 4262590, 4180167, 4308690)
  union select unnest(array[4193176, 72410, 141663, 4262590, 4180167, 4308690])
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id = 4320030
),
epi as (
  select ee.event_id as condition_occurrence_id
  from @cdm.episode_event ee
  where ee.episode_event_field_concept_id = 1147127
)
select distinct c.person_id
from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from ss)
  and (c.condition_status_concept_id = 32890
       or c.condition_occurrence_id in (select condition_occurrence_id from epi))
