with roots(r, c) as (values
  ('s3_80',4028389),('s3_82',4028062),('s3_83',3655135),('s3_79',81902),
  ('s3_87',4028265),('s3_84',4029043),('s3_89',4028070),('s3_85',4181811),
  ('s3_86',4181583),('s3_88',4193176),('s3_90',4193182)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_83'
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
