with adm as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (8715, 4205408, 4214577, 4138933)
),
inv as (
  select 4322976 as concept_id
  union
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4155973, 4004517)
)
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (1340216, 1340217, 1340221, 1340223)
       and coalesce(o.value_as_concept_id, 0) not in (select concept_id from adm))
   or (o.observation_concept_id = 1340204
       and o.value_as_concept_id in (select concept_id from inv))
