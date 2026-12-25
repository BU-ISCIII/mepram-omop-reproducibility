select distinct c.person_id
from @cdm.condition_occurrence c
where c.visit_occurrence_id is null
  and c.condition_status_concept_id is null
  and not (c.condition_concept_id = 4327875 and c.condition_source_value is null)
