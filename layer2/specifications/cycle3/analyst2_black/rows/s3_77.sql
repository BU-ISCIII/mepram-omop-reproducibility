with roots(r, c, d) as (values
  ('s3_63',4124377,1),('s3_63',4179206,1),('s3_63',4121349,1),
  ('s3_67',4070667,1),('s3_67',4035421,1),('s3_67',4145603,1),
  ('s3_76',4063122,1),
  ('s3_77',4107114,1),('s3_77',4188466,1),('s3_77',40492327,0),
  ('s3_73',4102679,1),('s3_73',4014682,1),('s3_73',42538119,1),
  ('s3_64',4169265,0),('s3_64',4223622,1),('s3_64',4205702,1),('s3_64',4280677,1),
  ('s3_64',4139147,1),('s3_64',4306146,1),('s3_64',4060422,1),('s3_64',3968760,0)),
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
  where k = 1 and r = 's3_77'
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4205953, 4326824, 618883)
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select v.concept_id from (values (3001062),(40770405),(3027027),(4234469),(46234706),(46234708),(46234710),
    (46234711),(4206460),(37158808),(4303401)) as v(concept_id)
),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696))
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from cs)
union
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or (o.observation_concept_id in (select concept_id from att)
           and o.value_as_concept_id in (select concept_id from cs)))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
