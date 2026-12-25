-- s3_84 Site of infection Skin and soft tissue (item 45 = 6): site row (S1, status 32890) in desc 4320030 Soft tissue infection, 201093 Infection of skin and/or subcutaneous tissue
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4320030, 201093)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
