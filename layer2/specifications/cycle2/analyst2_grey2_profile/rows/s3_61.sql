with inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 4258835, 4181811)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (132797, 196236, 439727, 4267414, 194984, 438112, 4280828)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and co.condition_concept_id in (select concept_id from inf)
