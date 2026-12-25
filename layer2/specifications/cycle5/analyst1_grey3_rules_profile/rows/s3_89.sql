/* s3_89 Site of infection Central Nervous System (item 45 = 7), revised: status 32890 (S1), concept 4028070 Infectious disease of central nervous system (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4028070
