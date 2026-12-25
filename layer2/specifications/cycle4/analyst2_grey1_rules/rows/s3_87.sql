with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4028265, 4119460)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4181811, 4149606, 42537216, 42537043, 1077006, 4326841, 43021262)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
