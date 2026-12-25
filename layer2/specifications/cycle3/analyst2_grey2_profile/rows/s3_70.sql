with roots(r, c, d) as (values
  ('s3_70',4301351,1),
  ('s3_68',37204304,1),('s3_68',4287998,1),('s3_68',40481840,1),('s3_68',4165384,1),
  ('s3_65',4155973,1),('s3_65',4004517,1),('s3_65',4322976,0),
  ('abs',4188466,1),('abs',40492327,1),('abs',4146536,1),('abs',4324124,1),('abs',4164278,1)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
  where t.d = 1
  union all
  select t.c, t.r, 0 from roots t where t.d = 0
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_70'
),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
wa(concept_id) as (values (1340216),(1340217),(1340218),(1340220),(1340221),(1340222),(1340223),(1340226))
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from wa)
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
