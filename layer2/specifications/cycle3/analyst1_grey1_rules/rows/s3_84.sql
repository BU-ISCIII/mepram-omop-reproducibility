with vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4258835, 4149606, 42537043)
  union select 1076394
  union select 1077006
  union select 37395591
),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4320030, 201093, 4029043, 435613)
    and ca.descendant_concept_id not in (select concept_id from vc)
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
