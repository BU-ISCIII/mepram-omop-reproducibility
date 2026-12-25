-- s3_79 Site of infection Urinary (item 45 = 4), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 Admission diagnosis (S1, only site rows carry it) and concept in 81902 Urinary tract infectious disease, 195588 Cystitis + desc
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 195588)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
