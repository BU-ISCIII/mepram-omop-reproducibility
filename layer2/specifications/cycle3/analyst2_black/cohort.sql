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
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
ac(concept_id) as (values (3027027),(4234469),(46234706),(46234708),(46234710),(46234711),(4206460),(37158808),(4303401)),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  union select 132797
),
sepsis_p as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from sep)
         or (o.observation_concept_id in (select concept_id from ac)
             and o.value_as_concept_id in (select concept_id from sep)))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
),
bct as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3023368, 3005745, 3006673, 1091433, 4107893, 4016944)
  union select c from (values (3023368),(3005745),(3006673),(1091433),(4107893),(4016944)) v(c)
),
gct as (
  select g.concept_id from (
    select descendant_concept_id as concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (3002619, 3024461, 3013867, 3033740, 3042936, 3000494, 4189544, 4016945)
    union select c from (values (3002619),(3024461),(3013867),(3033740),(3042936),(3000494),(4189544),(4016945)) v(c)
  ) g
  except select concept_id from bct
),
ct as (select concept_id from bct union select concept_id from gct),
bsp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4001225
  union select 4001225
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
fld as (
  select concept_id as fid, split_part(concept_name, '.', 1) as tbl
  from @cdm.concept
  where vocabulary_id = 'CDM' and concept_class_id = 'Field'
    and concept_name in ('measurement.measurement_id', 'observation.observation_id',
                         'specimen.specimen_id', 'condition_occurrence.condition_occurrence_id')
),
dom(did, tbl) as (values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence')),
ep as (
  select ee.episode_id, f.tbl, ee.event_id::bigint as id
  from @cdm.episode_event ee
  join fld f on f.fid = ee.episode_event_field_concept_id
),
epa as (
  select ep.episode_id
  from ep
  left join @cdm.measurement m on ep.tbl = 'measurement' and m.measurement_id = ep.id
  left join ct on ct.concept_id = m.measurement_concept_id
  group by ep.episode_id
  having count(distinct case when ct.concept_id is not null then ep.id end) <= 1
     and count(distinct case when ep.tbl = 'specimen' then ep.id end) <= 1
),
lk0 as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1, f.tbl as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join fld f on f.fid = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 'observation'::text, o.observation_id::bigint, f.tbl, o.observation_event_id::bigint
  from @cdm.observation o
  join fld f on f.fid = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select d1.tbl, fr.fact_id_1::bigint, d2.tbl, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.did = fr.domain_concept_id_1
  join dom d2 on d2.did = fr.domain_concept_id_2
  union
  select a.tbl, a.id, b.tbl, b.id
  from ep a
  join ep b on b.episode_id = a.episode_id and (a.tbl <> b.tbl or a.id <> b.id)
  where a.episode_id in (select episode_id from epa)
),
lnk as (
  select t1, id1, t2, id2 from lk0
  union
  select t2, id2, t1, id1 from lk0
),
bcr as (
  select m.measurement_id::bigint as mid, m.person_id, m.measurement_date, m.value_as_concept_id,
         lower(trim(coalesce(m.value_source_value, ''))) as vs
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  where m.measurement_concept_id in (select concept_id from bct)
     or (m.measurement_concept_id in (select concept_id from gct)
         and (m.measurement_date >= i.index_date - 1 or m.visit_occurrence_id = i.ed_visit_id)
         and exists (
           select 1
           from lnk l
           join @cdm.specimen s on s.specimen_id = l.id2
           where l.t1 = 'measurement' and l.id1 = m.measurement_id
             and l.t2 = 'specimen'
             and s.specimen_concept_id in (select concept_id from bsp)))
),
bcp as (
  select b.mid, b.person_id
  from bcr b
  where b.value_as_concept_id in (select concept_id from org)
     or b.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994)
     or b.vs in ('positive', 'positivo', 'pos', 'yes', 'si', '1')
)
select i.person_id,
       i.index_date::date as index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcp b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
