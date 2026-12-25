-- s3_81 Site of infection Unknown (item 45 = 12), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1) and exact concept 432250 Infectious disease or 432545 Bacterial infectious disease (no descendants, which name a site or agent)
with cs(concept_id) as (
  values (432250), (432545)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
