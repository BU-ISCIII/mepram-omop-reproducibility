with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 443392
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4189640, 4212328, 4147164, 4173971, 432571, 317510, 437233, 443743, 4175485)
),
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from cs)
