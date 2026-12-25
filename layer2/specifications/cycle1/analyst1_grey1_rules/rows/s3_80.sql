-- s3_80 Site of infection Pulmonary (item 45 = 1): site row (S1, status 32890) in desc 4175297 Lower respiratory tract infection, 4028389, 255848 Pneumonia, or 4170143 Respiratory tract infection (exact: its descendants include ENT)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4175297, 4028389, 255848)
  union
  select 4170143
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
