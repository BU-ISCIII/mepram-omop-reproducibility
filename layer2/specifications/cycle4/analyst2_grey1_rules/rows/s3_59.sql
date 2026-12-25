with adm as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (8715, 4205408)
  union select 9201
  union select 262
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.observation_concept_id not in (1340216, 1340217, 1340221, 1340223)
  and o.value_as_concept_id in (select concept_id from adm)
  and not exists (select 1 from @cdm.observation n
                  where n.person_id = o.person_id
                    and n.observation_concept_id = 4166732
                    and n.value_as_concept_id in (select concept_id from adm))
