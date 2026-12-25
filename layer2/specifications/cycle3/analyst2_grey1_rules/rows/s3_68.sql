with roots(r, c, d) as (values
  ('s3_70',4301351,1),
  ('s3_68',37204304,1),('s3_68',4287998,1),('s3_68',40481840,1),('s3_68',4165384,1),
  ('s3_65',4155973,1),('s3_65',4004517,1),('s3_65',4322976,0),
  ('abs',4188466,1),('abs',4287375,1),('abs',40492327,1),('abs',4146536,1),('abs',4324124,1),('abs',4164278,1)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
  where t.d = 1
  union all
  select t.c, t.r, 0 from roots t where t.d = 0
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_68'
),
w12 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340218
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340216
)
select distinct o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from w12)
       and o.value_as_concept_id in (select concept_id from cs))
   or (o.observation_concept_id = 1340204
       and o.value_as_concept_id in (37204304, 4287998, 40481840))
