with ss as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4193182, 4129391, 199067, 4102318, 436180, 4021397, 4302765, 4239651, 45768620)
  union select unnest(array[4193182, 4129391, 199067, 4102318, 436180, 4021397, 4302765, 4239651, 45768620])
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id = 81902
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
