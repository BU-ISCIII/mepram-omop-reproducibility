with fs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (194984, 4163735)
  union select unnest(array[194984, 4163735])
  except
  select x.descendant_concept_id
  from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (201901, 438112)
),
att as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from att)
  and o.value_as_concept_id in (select concept_id from fs)
