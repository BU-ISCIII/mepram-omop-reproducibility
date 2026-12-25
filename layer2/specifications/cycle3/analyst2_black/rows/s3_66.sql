with idx as (
  select p.person_id, coalesce(v.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_start_date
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
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
fld as (
  select concept_id, split_part(concept_name, '.', 1) as tbl
  from @cdm.concept
  where vocabulary_id = 'CDM' and concept_class_id = 'Field'
    and concept_name in ('measurement.measurement_id', 'observation.observation_id', 'specimen.specimen_id',
                         'condition_occurrence.condition_occurrence_id')
),
dom(domain_concept_id, tbl) as (values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence')),
bct as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3023368, 3005745, 3006673, 1091433, 4107893, 4016944)
),
gct as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3002619, 3024461, 3013867, 3033740, 3042936, 3000494, 4189544, 4016945)
),
ep as (
  select ee.episode_id, f.tbl, ee.event_id::bigint as id
  from @cdm.episode_event ee
  join fld f on f.concept_id = ee.episode_event_field_concept_id
),
epa as (
  select e.episode_id
  from ep e
  left join @cdm.measurement m
    on e.tbl = 'measurement' and m.measurement_id = e.id
   and (m.measurement_concept_id in (select concept_id from bct)
        or m.measurement_concept_id in (select concept_id from gct))
  group by e.episode_id
  having count(m.measurement_id) <= 1
     and count(*) filter (where e.tbl = 'specimen') <= 1
),
lk0 as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1, f.tbl as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  union all
  select 'observation'::text, o.observation_id::bigint, f.tbl, o.observation_event_id::bigint
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  union all
  select d1.tbl, fr.fact_id_1::bigint, d2.tbl, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.domain_concept_id = fr.domain_concept_id_1
  join dom d2 on d2.domain_concept_id = fr.domain_concept_id_2
  union all
  select a.tbl, a.id, b.tbl, b.id
  from ep a
  join epa x on x.episode_id = a.episode_id
  join ep b on b.episode_id = a.episode_id and not (a.tbl = b.tbl and a.id = b.id)
),
lnk as (
  select t1, id1, t2, id2 from lk0
  union
  select t2, id2, t1, id1 from lk0
),
lnk2 as (
  select t1, id1, t2, id2 from lnk where t1 <> 'specimen' and t2 <> 'specimen'
  union
  select a.t1, a.id1, b.t1, b.id1
  from lnk a join lnk b on b.t2 = 'specimen' and b.id2 = a.id2
  where a.t2 = 'specimen' and a.t1 <> 'specimen' and b.t1 <> 'specimen'
    and not (a.t1 = b.t1 and a.id1 = b.id1)
),
car as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828),
mdi as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37016308, 4249827)
),
mdr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 45770553, 37016308, 36307673, 1621092, 21491103, 1988251, 3032808, 3034634, 3035240)
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select v.concept_id from (values (3001062),(3027027),(4234469),(46234706),(46234708),(46234710),
    (46234711),(4206460),(37158808),(4303401)) as v(concept_id)
),
carx as (
  select 'observation'::text as t, o.observation_id::bigint as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
     or o.value_as_concept_id in (select concept_id from car)
  union all
  select 'condition_occurrence'::text, co.condition_occurrence_id::bigint
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from car)
),
near as (
  select t, id from carx
  union
  select l.t2, l.id2 from lnk2 l join carx c on c.t = l.t1 and c.id = l.id1
),
bad as (
  select t, id from near
  union
  select l.t2, l.id2 from lnk2 l join near n on n.t = l.t1 and n.id = l.id1
  union
  select 'measurement'::text, m.measurement_id::bigint
  from @cdm.measurement m where m.measurement_concept_id in (select concept_id from bct)
  union
  select l.t2, l.id2
  from lnk2 l join @cdm.measurement m on l.t1 = 'measurement' and l.id1 = m.measurement_id
  where m.measurement_concept_id in (select concept_id from bct)
),
mfl as (
  select 'observation'::text as t, o.observation_id::bigint as id, o.person_id, o.observation_date as d
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdr)
         or o.value_as_concept_id in (select concept_id from mdr))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
  union all
  select 'measurement'::text, m.measurement_id::bigint, m.person_id, m.measurement_date
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdr)
         or m.value_as_concept_id in (select concept_id from mdr))
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
)
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from mdi)
  and co.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where (o.observation_concept_id in (select concept_id from mdi)
       or (o.observation_concept_id in (select concept_id from att)
           and o.value_as_concept_id in (select concept_id from mdi)))
  and o.observation_date < i.index_date
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
union
select f.person_id
from mfl f
join idx i on i.person_id = f.person_id
where f.d < i.index_date
  and not exists (select 1 from bad b where b.t = f.t and b.id = f.id)
