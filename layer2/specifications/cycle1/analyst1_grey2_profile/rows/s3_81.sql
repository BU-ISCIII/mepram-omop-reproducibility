-- s3_81 Site of infection Unknown (item 45 = 12): exact concepts 432250 Infectious disease and 432545 Bacterial infectious disease; index-episode site = condition with condition_status_concept_id 32890 Admission diagnosis (G2 revised; E1, E10)
with cs(concept_id) as (
  values (432250), (432545)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
