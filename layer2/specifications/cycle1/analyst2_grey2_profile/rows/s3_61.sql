with inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 196152, 195856, 435613, 441589, 435785,
                                4226263, 4283893, 372328)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (196236, 132797, 132736, 439727, 4291005, 4012113, 194984, 4280828)
  union
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 201901
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from inf)
  and co.visit_occurrence_id is null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
