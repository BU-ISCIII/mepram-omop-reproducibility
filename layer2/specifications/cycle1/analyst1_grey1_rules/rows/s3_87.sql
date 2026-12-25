-- s3_87 Site of infection Cardiovascular (item 45 = 5): site row (S1, status 32890) in desc 4028265 Infectious disease of cardiovascular system or desc 441589 Endocarditis, minus the venous catheter set (4181811, 1077006, 4326841, 1076394, 4258835)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4028265, 441589)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 1077006, 4326841, 1076394)
  except
  select 4258835
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
