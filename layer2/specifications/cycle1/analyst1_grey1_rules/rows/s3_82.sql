-- s3_82 Site of infection Intra-abdominal (item 45 = 2): site row (S1, status 32890) in desc 4028062 Infectious disease of abdomen or desc 196152 Peritonitis, minus the urinary, biliary, obstetric-gynaecological and venous catheter sets, 4291005 Viral hepatitis and 4258835
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4028062, 196152)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 195588, 3655135, 195856, 4193182, 4129391, 433823,
                                   4181811, 1077006, 4326841, 1076394, 4291005)
  except
  select 4258835
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
