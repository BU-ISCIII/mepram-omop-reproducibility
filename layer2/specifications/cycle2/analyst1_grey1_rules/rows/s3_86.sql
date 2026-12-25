with ss as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4044878, 4181583)
  union
  (select a.descendant_concept_id from @cdm.concept_ancestor a
   where a.ancestor_concept_id in (4283893, 4226263, 4234533, 372328, 374655, 440751, 4214374, 24969)
   intersect
   select b.descendant_concept_id from @cdm.concept_ancestor b where b.ancestor_concept_id = 432250)
  union select unnest(array[4044878, 4181583, 4283893, 4226263, 4234533, 372328, 374655, 440751, 4214374])
)
select distinct c.person_id
from @cdm.condition_occurrence c
where c.condition_status_concept_id = 32890
  and c.condition_concept_id in (select concept_id from ss)
