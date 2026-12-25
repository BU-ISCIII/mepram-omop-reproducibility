-- s3_87 Site of infection Cardiovascular (item 45 = 5), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1) and concept in 4028265 Infectious disease of cardiovascular system + desc minus the venous catheter set and 4258835 (set unchanged)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4028265)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 1077006, 4326841)
  except
  select c.concept_id from @cdm.concept c where c.concept_id = 4258835
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
