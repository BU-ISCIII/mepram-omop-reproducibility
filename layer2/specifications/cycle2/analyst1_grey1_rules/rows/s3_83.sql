with ss as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3655135, 195856, 192956)
  union select unnest(array[3655135, 195856, 192956])
)
select distinct c.person_id
from @cdm.condition_occurrence c
where c.condition_status_concept_id = 32890
  and c.condition_concept_id in (select concept_id from ss)
