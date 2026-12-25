-- s3_61 Infection < last 12 months (form Previous infection, item 75 filled), revised: CONDITION_OCCURRENCE without visit and without condition status (L1, P5, S1), excluding the empty syndrome loaded as 4327875 Infection of uncertain etiology with condition_source_value NULL (L1), no date restriction
select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and co.condition_status_concept_id is null
  and not (co.condition_concept_id = 4327875 and co.condition_source_value is null)
