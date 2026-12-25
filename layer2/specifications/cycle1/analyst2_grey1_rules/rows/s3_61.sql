select co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and co.condition_status_concept_id is null
  and co.condition_source_value is not null
