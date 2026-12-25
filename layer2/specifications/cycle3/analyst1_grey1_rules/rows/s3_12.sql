with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 200219
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id in (4167250, 4152353, 4090433, 4010657))
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.visit_occurrence_id is not null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and o.visit_occurrence_id is not null
