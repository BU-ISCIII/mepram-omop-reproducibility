with roots(r, c) as (values
  ('s3_74',40480136),('s3_74',4019967),('s3_74',4120120),('s3_74',46273700),('s3_74',4146536),
  ('s3_75',40482357),('s3_75',4324124)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_74'
),
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and o.value_as_concept_id in (select concept_id from cs)
