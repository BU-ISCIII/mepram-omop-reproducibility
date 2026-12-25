select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and co.condition_source_value is not null
  and trim(co.condition_source_value) <> ''
