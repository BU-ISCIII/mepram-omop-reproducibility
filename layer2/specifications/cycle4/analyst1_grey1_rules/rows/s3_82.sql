with cs as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4028062, 196152)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3655135, 195856, 192956, 81902, 4129391, 199067, 4302765, 436180, 4021397, 4102318, 4060296)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890 and co.condition_concept_id in (select c from cs)
