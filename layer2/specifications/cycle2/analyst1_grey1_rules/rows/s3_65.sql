with hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select 1340204
),
w1 as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340216
  union select 1340216
),
amb as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4004517
  union select unnest(array[4004517, 4155973, 4322976])
),
adm as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (8715, 4205408, 4138933)
  union select unnest(array[8715, 4205408, 4138933])
  union select c.concept_id from @cdm.concept c where c.domain_id = 'Visit'
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from amb)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from w1)
  and o.value_as_concept_id is not null
  and o.value_as_concept_id not in (select concept_id from adm)
