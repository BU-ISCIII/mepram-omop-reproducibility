with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (194984, 4212540)
),
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from cs)
  and not exists (select 1 from @cdm.observation n
                  where n.person_id = o.person_id
                    and n.observation_concept_id = 40481925
                    and n.value_as_concept_id in (select concept_id from cs))
