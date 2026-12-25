with inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373)
  union select unnest(array[432250, 4328373])
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (132797, 196236, 439727, 4291005, 4280828)
)
select distinct c.person_id
from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from inf)
  and coalesce(c.condition_status_concept_id, 0) <> 32890
  and not exists (select 1
                  from @cdm.episode_event ee
                  where ee.episode_event_field_concept_id = 1147127
                    and ee.event_id = c.condition_occurrence_id)
