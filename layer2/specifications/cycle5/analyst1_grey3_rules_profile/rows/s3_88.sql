/* s3_88 Site of infection Osteoarticular (item 45 = 10), revised: status 32890 (S1), concept 4193176 Musculoskeletal infective
   disorder (ext05, 31 persons). 4193176 descends from none of the osteoarticular roots of spec_start, only from 432250. */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4193176
