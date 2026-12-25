with roots(r, c) as (values ('s3_70',4301351),('s3_68',37204304),('s3_65',4004517)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_68'
),
wa(concept_id) as (values (1340216),(1340217),(1340218),(1340220),(1340221),(1340222),(1340223),(1340226))
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from wa)
  and o.value_as_concept_id in (select concept_id from cs)
