with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (435371, 3661548)
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.visit_occurrence_id is not null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
