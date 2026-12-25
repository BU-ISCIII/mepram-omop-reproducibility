with ss as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4320030, 201093, 435613, 4299470)
  union select unnest(array[4320030, 201093, 435613, 4299470])
  except
  (select a.descendant_concept_id from @cdm.concept_ancestor a where a.ancestor_concept_id = 4258835
   intersect
   select b.descendant_concept_id from @cdm.concept_ancestor b where b.ancestor_concept_id = 43021283)
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (4181811, 42537043, 42537216, 763164, 763165, 1076394, 37395591)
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
