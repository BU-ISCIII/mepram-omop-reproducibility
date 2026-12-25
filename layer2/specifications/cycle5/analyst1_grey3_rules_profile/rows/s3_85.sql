/* s3_85 Site of infection Venous catheter (item 45 = 8), revised: status 32890 (S1), concept 4181811 Infection of vascular catheter (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4181811
