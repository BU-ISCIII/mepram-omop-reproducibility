/* s3_81 Site of infection Unknown (item 45 = 12), revised: status 32890 (S1), concept 432250 Infectious disease. S1: an empty
   site is loaded as the answer Unknown with the same concept, so the complement branch of spec_start is removed. */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 432250
