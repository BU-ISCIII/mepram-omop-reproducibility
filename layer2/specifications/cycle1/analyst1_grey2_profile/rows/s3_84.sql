-- s3_84 Site of infection Skin and soft tissue (item 45 = 6): 4320030 Soft tissue infection, 201093 Infection of skin and/or subcutaneous tissue + desc (includes 4029043 Infection of skin); index-episode site = condition with condition_status_concept_id 32890 Admission diagnosis (G2 revised; E10)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4320030, 201093)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
