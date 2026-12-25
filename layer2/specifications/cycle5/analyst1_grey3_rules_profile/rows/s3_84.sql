/* s3_84 Site of infection Skin and soft tissue (item 45 = 6), revised: status 32890 (S1), concept 4029043 Infection of skin (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4029043
