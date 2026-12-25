with cs as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 4149606, 1077006, 4326841, 43021261, 43021262, 42537043, 42537216, 42537495, 42537497, 42537540, 764914, 764921, 764924, 37395728, 4201197, 40487398, 763164, 763165)
  union select 4258835
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 4028062, 196152, 4330222, 43021985, 4126450, 4128368, 4198021, 765865, 763528, 46271136, 43021260, 43021343, 37169696, 4159655, 45763849)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890 and co.condition_concept_id in (select c from cs)
