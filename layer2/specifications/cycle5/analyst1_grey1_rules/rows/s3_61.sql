/* s3_61 Previous infection with syndrome filled (items 74-75). L1/P5/S1: previous infections are the CONDITION_OCCURRENCE rows without visit and without status; an empty syndrome is 4327875 with condition_source_value NULL (L1), excluded. No date restriction (E11) */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
  and not (co.condition_concept_id = 4327875 and co.condition_source_value is null)
