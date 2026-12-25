/* s3_86 Site of infection ENT (item 45 = 9), revised: status 32890 (S1), concept 4181583 Upper respiratory infection (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4181583
