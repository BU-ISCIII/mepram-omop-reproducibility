with inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 196152, 195856)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (132797, 196236, 132736, 4280828, 439727, 4267414, 194984, 4291005,
                                4186898, 4063381, 438112)
)
select co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
  and co.condition_concept_id in (select concept_id from inf)
