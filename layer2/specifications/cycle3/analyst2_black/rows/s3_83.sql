with idx as (
  select p.person_id,
         coalesce(v.visit_start_date, op.d) as index_date,
         v.visit_occurrence_id as ed_visit_id
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
roots(r, c, d) as (values
  ('s3_80',4175297,1),('s3_80',255848,1),
  ('s3_82',4028062,1),('s3_82',196152,1),
  ('s3_83',3655135,1),('s3_83',4231827,1),('s3_83',195856,1),
  ('s3_79',81902,1),
  ('s3_87',4028265,1),
  ('s3_84',4320030,1),('s3_84',201093,1),
  ('s3_89',4028070,1),
  ('s3_85',4258835,1),('s3_85',4181811,1),('s3_85',4149606,1),('s3_85',1077006,1),('s3_85',4326841,1),
  ('s3_86',4181583,1),('s3_86',4044878,1),
  ('s3_88',72410,1),('s3_88',4262590,1),
  ('s3_90',4193988,1),('s3_90',4129391,1),('s3_90',4193182,1),('s3_90',199067,1),('s3_90',4200518,1),('s3_90',4021397,1)),
cls as (
  select ca.descendant_concept_id as c, t.r, ca.min_levels_of_separation as lvl
  from roots t join @cdm.concept_ancestor ca on ca.ancestor_concept_id = t.c
  where t.d = 1
),
cs as (
  select c as concept_id
  from (select c, r, rank() over (partition by c order by lvl) as k from cls) z
  where k = 1 and r = 's3_83'
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (194984, 439727, 4186898, 4063381, 438112, 4280828)
),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
ac(concept_id) as (values (3027027),(4234469),(46234706),(46234708),(46234710),(46234711),(4206460),(37158808),(4303401)),
ev as (
  select co.person_id, co.visit_occurrence_id as vid, co.condition_start_date as dt
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from cs)
    and coalesce(co.condition_status_concept_id, 0) <> 32906
  union all
  select o.person_id, o.visit_occurrence_id, o.observation_date
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from cs)
         or (o.observation_concept_id in (select concept_id from ac)
             and o.value_as_concept_id in (select concept_id from cs)))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
)
select distinct e.person_id
from ev e
join idx i on i.person_id = e.person_id
where coalesce(e.vid = i.ed_visit_id and e.dt >= i.index_date - 1, false)
   or coalesce(e.vid is null and e.dt between i.index_date and i.index_date + 1, false)
