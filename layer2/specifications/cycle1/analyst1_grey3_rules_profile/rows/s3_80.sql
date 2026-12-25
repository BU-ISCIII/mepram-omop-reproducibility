-- s3_80 Site of infection Pulmonary (item 45 = 1), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1) and concept in 4175297 Lower respiratory tract infection, 4028389 Infectious disease of lung, 255848 Pneumonia + desc
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4175297, 4028389, 255848)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
