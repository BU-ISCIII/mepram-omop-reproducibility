/* s3_82 Site of infection Intra-abdominal (item 45 = 2), revised: status 32890 (S1), concept 4028062 Infectious disease of abdomen (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4028062
