with ss as (
  (select a.descendant_concept_id as concept_id from @cdm.concept_ancestor a where a.ancestor_concept_id = 4258835
   intersect
   select b.descendant_concept_id from @cdm.concept_ancestor b where b.ancestor_concept_id = 43021283)
  union
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 42537043, 42537216, 763164, 763165, 1076394, 37395591)
  union select unnest(array[4181811, 42537043, 42537216, 763164, 763165, 1076394, 37395591, 4179072, 4258835, 43021283])
)
select distinct c.person_id
from @cdm.condition_occurrence c
where c.condition_status_concept_id = 32890
  and c.condition_concept_id in (select concept_id from ss)
