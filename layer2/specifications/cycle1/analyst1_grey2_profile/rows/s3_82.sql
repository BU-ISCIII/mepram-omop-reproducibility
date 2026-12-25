-- s3_82 Site of infection Intra-abdominal (item 45 = 2): 4028062 Infectious disease of abdomen + desc, minus desc of urinary, biliary, OB-GYN and venous catheter sets and 4291005 Viral hepatitis, minus 4258835; index-episode site = condition with condition_status_concept_id 32890 Admission diagnosis (G2 revised; E10)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4028062)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 195588, 3655135, 195856, 4193182, 4129391, 433823,
                                   4181811, 1077006, 4326841, 4291005)
  except
  select c.concept_id from @cdm.concept c where c.concept_id = 4258835
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
