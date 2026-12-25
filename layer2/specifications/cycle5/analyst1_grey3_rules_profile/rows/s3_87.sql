/* s3_87 Site of infection Cardiovascular (item 45 = 5), revised: status 32890 (S1), concept 4028265 Infectious disease of cardiovascular system (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4028265
