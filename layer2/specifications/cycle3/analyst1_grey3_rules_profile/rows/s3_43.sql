with hx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union
  select 1340204
),
liv as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 194984
  union
  select 194984
),
neo as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 438112
  union
  select 438112
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from liv)
  and o.value_as_concept_id not in (select concept_id from neo)
  and not exists (
        select 1
        from @cdm.observation n
        where n.person_id = o.person_id
          and n.observation_concept_id = 40481925
          and n.value_as_concept_id = 194984)
