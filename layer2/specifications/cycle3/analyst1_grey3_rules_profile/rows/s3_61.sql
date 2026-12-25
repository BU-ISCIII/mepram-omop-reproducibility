select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
  and not (co.condition_concept_id = 4327875 and co.condition_source_value is null)
