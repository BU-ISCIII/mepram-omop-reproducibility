with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4242843, 433740, 4153516, 4157007)
  union
  select v.concept_id from (values (36032707)) as v(concept_id)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 438112)
),
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from cs)
