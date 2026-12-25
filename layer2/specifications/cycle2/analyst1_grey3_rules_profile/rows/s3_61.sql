select distinct c.person_id
from @cdm.condition_occurrence c
where c.visit_occurrence_id is null
  and coalesce(c.condition_status_concept_id, 0) <> 32890
  and not (c.condition_concept_id = 4327875
           and nullif(trim(c.condition_source_value), '') is null)
