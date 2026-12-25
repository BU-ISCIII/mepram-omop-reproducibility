-- s3_85 Site of infection Venous catheter (item 45 = 8): site row (S1, status 32890) in desc 4181811 Infection of vascular catheter (includes 42537216 CRBSI), 1077006, 4326841, 1076394 Sepsis caused by central venous catheter in situ, or 4258835 (exact)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 1077006, 4326841, 1076394)
  union
  select 4258835
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
