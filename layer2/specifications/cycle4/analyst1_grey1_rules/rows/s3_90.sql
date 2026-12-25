with cs as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4129391, 199067, 436180, 4021397, 4062133, 4102318, 4302765, 4060296, 4034154, 74434, 4063697)
  union select 4193988
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890 and co.condition_concept_id in (select c from cs)
