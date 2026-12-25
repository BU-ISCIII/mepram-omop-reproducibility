-- s3_85 Site of infection Venous catheter (item 45 = 8): 4181811 Infection of vascular catheter, 1077006, 4326841 + desc; 4258835 Infection associated with catheter (exact); index-episode site = condition with condition_status_concept_id 32890 Admission diagnosis (G2 revised; E10)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 1077006, 4326841)
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 4258835
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
