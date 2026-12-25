with roots(r, c) as (values
  ('s3_63',4214115),('s3_67',36715149),('s3_76',4227418),
  ('s3_77',4188466),('s3_73',4145884),('s3_64',37204303)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_76'
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340204
  and o.value_as_concept_id in (select concept_id from cs)
