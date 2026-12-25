-- s3_88 Site of infection Osteoarticular (item 45 = 10), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1) and concept in 4193176 Musculoskeletal infective disorder, 72410 Infection of bone, 4262590 Infective arthritis + desc minus the skin and soft tissue set (set unchanged)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4193176, 72410, 4262590)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4320030, 201093)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
