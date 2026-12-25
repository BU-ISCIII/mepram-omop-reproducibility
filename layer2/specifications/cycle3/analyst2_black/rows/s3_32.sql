with roots(r, c, d) as (values
  ('s3_09',437663,1),('s3_09',45878866,0),
  ('s3_10',312437,1),('s3_10',45882679,0),('s3_10',21498684,0),
  ('s3_11',254761,1),('s3_11',1989721,0),
  ('s3_12',200219,1),('s3_12',45877062,0),
  ('s3_13',441408,1),('s3_13',45876723,0),
  ('s3_14',197684,1),('s3_14',21499235,0),
  ('s3_15',196523,1),('s3_15',45884747,0),
  ('s3_16',4167250,1),('s3_16',4152353,1),('s3_16',4090433,1),('s3_16',4012551,1),('s3_16',4010657,1),
  ('s3_17',77074,1),
  ('s3_18',31967,1),('s3_18',45882288,0),
  ('s3_19',4316083,1),
  ('s3_20',378253,1),('s3_20',45883730,0),
  ('s3_21',4182327,1),
  ('s3_22',4012368,1),
  ('s3_23',4318379,1),('s3_23',442121,1),('s3_23',37016130,1),
  ('s3_24',4120294,1),('s3_24',37205044,1),
  ('s3_26',444070,1),('s3_26',45877481,0),
  ('s3_27',437390,1),('s3_27',4306572,1),('s3_27',40493512,1),('s3_27',45883922,0),
  ('s3_28',317002,1),('s3_28',45876625,0),
  ('s3_29',4178904,1),('s3_29',37162916,1),('s3_29',4141062,0),('s3_29',45879562,0),
  ('s3_30',317376,1),('s3_30',45879564,0),
  ('s3_31',436222,1),('s3_31',45883054,0),
  ('s3_32',3661548,1),('s3_32',45884826,0)),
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
  where k = 1 and r = 's3_32'
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 438112, 4328373, 201820, 4242843, 433740, 46271022, 316139,
    4186898, 255573, 4063381, 381591, 321052, 4182210, 194984, 4329847, 255334, 4027663, 374022)
),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
ac(concept_id) as (values (3027027),(4234469),(46234706),(46234708),(46234710),(46234711),(4206460),(37158808),(4303401))
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from cs)
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(m.value_as_number, 1) <> 0
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (3020891, 3006322, 3025085, 3022060, 3025163, 3025704, 3025926,
                                   46235152, 4302666, 4174894, 4188706, 4215364, 4218834)
  and (m.value_as_concept_id in (4267416, 45881666, 4155143)
       or m.value_as_concept_id in (select concept_id from cs))
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or (o.observation_concept_id in (select concept_id from ac)
           and o.value_as_concept_id in (select concept_id from cs)))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
