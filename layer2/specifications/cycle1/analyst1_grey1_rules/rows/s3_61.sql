-- s3_61 Infection < last 12 months (form 'Previous infection', item 75 filled): CONDITION_OCCURRENCE with visit_occurrence_id NULL and no condition status (L1, P5), except the empty-syndrome placeholder 4327875 with condition_source_value NULL (L1, G4); no date restriction (rows.csv)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and co.condition_status_concept_id is null
  and not (co.condition_concept_id = 4327875 and co.condition_source_value is null)
