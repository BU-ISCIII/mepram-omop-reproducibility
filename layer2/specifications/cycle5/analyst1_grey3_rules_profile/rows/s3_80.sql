/* s3_80 Site of infection Pulmonary (item 45 = 1), revised: status 32890 (S1), concept 4028389 Infectious disease of lung (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4028389
