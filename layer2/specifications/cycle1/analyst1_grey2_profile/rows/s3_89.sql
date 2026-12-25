-- s3_89 Site of infection Central nervous system (item 45 = 7): 4028070 Infectious disease of central nervous system + desc; index-episode site = condition with condition_status_concept_id 32890 Admission diagnosis (G2 revised; E10)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4028070)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
