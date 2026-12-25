/* s3_83 Site of infection Biliary (item 45 = 3), revised: status 32890 (S1), concept 3655135 Infection of biliary tract (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 3655135
