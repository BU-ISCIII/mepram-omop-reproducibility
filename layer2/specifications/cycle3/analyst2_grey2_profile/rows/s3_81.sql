with roots(r, c) as (values
  ('s3_79',81902),
  ('s3_80',4028389),('s3_80',4175297),('s3_80',255848),
  ('s3_81',432250),('s3_81',4327875),('s3_81',4328373),
  ('s3_82',4028062),('s3_82',196152),
  ('s3_83',3655135),('s3_83',4231827),('s3_83',195856),
  ('s3_84',4029043),('s3_84',4320030),('s3_84',201093),
  ('s3_85',4181811),('s3_85',4258835),('s3_85',4149606),('s3_85',1077006),('s3_85',4326841),
  ('s3_86',4181583),('s3_86',4044878),
  ('s3_87',4028265),
  ('s3_88',4193176),('s3_88',72410),('s3_88',4262590),
  ('s3_89',4028070),
  ('s3_90',4193182),('s3_90',4193988),('s3_90',4129391),('s3_90',199067),('s3_90',4200518),('s3_90',4021397)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
  union all
  select t.c, t.r, 0 from roots t
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_81'
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
