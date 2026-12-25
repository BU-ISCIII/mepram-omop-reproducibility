-- s3_83 Site of infection Biliary (item 45 = 3), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1) and concept in 3655135 Infection of biliary tract, 195856 Cholangitis + desc
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3655135, 195856)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
