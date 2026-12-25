select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id = 4028062
  and co.condition_status_concept_id = 32890
