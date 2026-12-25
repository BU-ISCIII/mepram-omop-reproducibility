with ss as (
  (select ca.descendant_concept_id as concept_id
   from @cdm.concept_ancestor ca
   where ca.ancestor_concept_id in (4193182, 4129391, 199067, 4102318, 436180, 4021397, 4302765, 4239651, 45768620)
   union select unnest(array[4193182, 4129391, 199067, 4102318, 436180, 4021397, 4302765, 4239651, 45768620, 4193988]))
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id = 81902
)
select distinct c.person_id
from @cdm.condition_occurrence c
where c.condition_status_concept_id = 32890
  and c.condition_concept_id in (select concept_id from ss)
