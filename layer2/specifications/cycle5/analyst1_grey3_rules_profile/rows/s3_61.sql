/* s3_61 Infection in the last 12 months (items 74-75), revised: previous-infection record = CONDITION_OCCURRENCE with
   visit_occurrence_id NULL and condition_status_concept_id NULL (L1, P5: ED findings carry the ED visit, the site of
   infection also has status 32890, S1). Item 75 filled: the rows written for an empty syndrome, 4327875 Infection of
   uncertain etiology with condition_source_value NULL (L1), are excluded. No date restriction (rows.csv, E11). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.visit_occurrence_id is null
  and co.condition_status_concept_id is null
  and not (co.condition_concept_id = 4327875 and co.condition_source_value is null)
