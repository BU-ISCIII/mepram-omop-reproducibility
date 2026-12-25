with er as (
  select distinct descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id in (9203, 262)
),
vis as (
  select vo.person_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when er.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join er on er.concept_id = vo.visit_concept_id
),
ed as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join vis v on v.person_id = p.person_id and v.rn = 1
  left join (select person_id, min(observation_period_start_date) as op_start
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 4258835, 4181811)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (132797, 196236, 439727, 4267414, 194984, 438112, 4280828)
),
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
cul as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4189544, 46273413)
  union
  select 3002619
),
fld as (
  select concept_id, split_part(concept_name, '.', 1) as tbl
  from @cdm.concept
  where vocabulary_id = 'CDM' and concept_class_id = 'Field'
),
lnk as (
  select 'M' as t1, m.measurement_id::bigint as id1,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O' else 'C' end as t2,
         m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence')
  union
  select 'O', o.observation_id::bigint,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O' else 'C' end,
         o.observation_event_id::bigint
  from @cdm.observation o
  join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence')
  union
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' else 'C' end,
         fr.fact_id_1::bigint,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' else 'C' end,
         fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (19, 21, 27) and fr.domain_concept_id_2 in (19, 21, 27)
),
rl as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
recs as (
  select 'O' as t, o.observation_id::bigint as rid, o.person_id, o.observation_date as d,
         o.observation_concept_id as cid, o.value_as_concept_id as vid, o.value_as_number as num,
         lower(coalesce(o.value_as_string, o.value_source_value, '')) as vs,
         concat_ws(' ', o.observation_source_value, o.value_as_string, o.value_source_value) as src
  from @cdm.observation o
  union all
  select 'M', m.measurement_id::bigint, m.person_id, m.measurement_date, m.measurement_concept_id,
         m.value_as_concept_id, m.value_as_number, lower(coalesce(m.value_source_value, '')),
         concat_ws(' ', m.measurement_source_value, m.value_source_value)
  from @cdm.measurement m
  union all
  select 'C', c.condition_occurrence_id::bigint, c.person_id, c.condition_start_date, c.condition_concept_id,
         null::integer, null::numeric, '', c.condition_source_value
  from @cdm.condition_occurrence c
),
rtx as (
  select r.t, r.rid, r.person_id, r.d, r.cid, r.vid, r.num, r.vs,
         lower(concat_ws(' ', c1.concept_name, c2.concept_name, r.src)) as txt
  from recs r
  left join @cdm.concept c1 on c1.concept_id = r.cid
  left join @cdm.concept c2 on c2.concept_id = r.vid
),
flag as (
  select t, rid, person_id, d, cid, vid
  from rtx
  where txt ~ '(multi[- ]?drug|multiple[- ]drug|multi[- ]?resist|multirres|\mmdro\M|\mbmr\M)'
    and txt !~ '(\mnon[- ]?multi|\mnot multi|\mno multi|\mnon[- ]?mdro)'
    and coalesce(vid, 0) not in (select concept_id from neg)
    and coalesce(num, 1) <> 0
    and vs not in ('no', 'n', '0', 'false')
),
hop1 as (
  select f.t as ft, f.rid as frid, rl.t2 as t, rl.id2 as rid
  from flag f
  join rl on rl.t1 = f.t and rl.id1 = f.rid
),
hop as (
  select ft, frid, t, rid from hop1
  union
  select h.ft, h.frid, rl.t2, rl.id2
  from hop1 h
  join rl on rl.t1 = h.t and rl.id1 = h.rid
  where not (rl.t2 = h.ft and rl.id2 = h.frid)
),
ep as (
  select ee.episode_id,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O' else 'C' end as t,
         ee.event_id::bigint as rid
  from @cdm.episode_event ee
  join fld f on f.concept_id = ee.episode_event_field_concept_id
  where f.tbl in ('measurement', 'observation', 'condition_occurrence')
),
epn as (
  select f.t as ft, f.rid as frid, e2.t, e2.rid
  from flag f
  join ep e1 on e1.t = f.t and e1.rid = f.rid
  join ep e2 on e2.episode_id = e1.episode_id
),
isinf as (
  select 'C' as t, c.condition_occurrence_id::bigint as rid
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from inf)
  union all
  select 'O', o.observation_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from inf)
     or o.value_as_concept_id in (select concept_id from inf)
     or o.observation_concept_id in (select concept_id from org)
     or o.value_as_concept_id in (select concept_id from org)
  union all
  select 'M', m.measurement_id::bigint
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from cul)
     or m.value_as_concept_id in (select concept_id from org)
),
iscar as (
  select 'C' as t, c.condition_occurrence_id::bigint as rid
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from car)
  union all
  select 'O', o.observation_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
     or o.value_as_concept_id in (select concept_id from car)
)
select distinct f.person_id
from flag f
join ed on ed.person_id = f.person_id
where f.d < ed.index_date
  and f.cid not in (select concept_id from car)
  and coalesce(f.vid, 0) not in (select concept_id from car)
  and not exists (select 1 from hop h join iscar x on x.t = h.t and x.rid = h.rid
                  where h.ft = f.t and h.frid = f.rid)
  and (f.cid in (select concept_id from inf)
       or coalesce(f.vid, 0) in (select concept_id from inf)
       or exists (select 1 from hop h join isinf x on x.t = h.t and x.rid = h.rid
                  where h.ft = f.t and h.frid = f.rid)
       or exists (select 1 from epn e join isinf x on x.t = e.t and x.rid = e.rid
                  where e.ft = f.t and e.frid = f.rid))
