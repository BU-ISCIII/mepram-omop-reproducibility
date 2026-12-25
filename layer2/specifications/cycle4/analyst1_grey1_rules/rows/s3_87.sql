with cs as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4028265, 4119460, 441589)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4258835, 4181811, 4149606, 43021261, 763164, 763165)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890 and co.condition_concept_id in (select c from cs)
