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
edv as (
  select vo.visit_occurrence_id
  from @cdm.visit_occurrence vo
  join ed on ed.person_id = vo.person_id
  where vo.visit_start_date >= ed.index_date
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
pos as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('positive', 'detected', 'present', 'yes', 'growth', 'bacteria identified',
                                'organism identified', 'isolated')
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except
  select unnest(array[37017134, 45770553, 37118023])
),
hc as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1340204, 4280828)
),
bsp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4001225
  except
  select unnest(array[762635, 4002219, 764128])
),
btest as (
  select concept_id_1 as concept_id from @cdm.concept_relationship
  where relationship_id = 'Has system' and invalid_reason is null
    and concept_id_2 in (1029919, 1012572, 1029928, 1029929, 1029931, 1029932, 1029933)
  union
  select concept_id_1 from @cdm.concept_relationship
  where relationship_id = 'Has specimen' and invalid_reason is null
    and concept_id_2 in (select concept_id from bsp)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4107893, 46273413)
),
mtest as (
  select concept_id_1 as concept_id from @cdm.concept_relationship
  where relationship_id = 'Has method' and invalid_reason is null
    and concept_id_2 in (1028950, 1028852, 1028871, 1028872, 1029180, 1029343, 1018625, 1018626, 1029097)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4189544, 46273413)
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
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O'
                    when 'condition_occurrence' then 'C' else 'S' end as t2,
         m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence', 'specimen')
  union
  select 'O', o.observation_id::bigint,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O'
                    when 'condition_occurrence' then 'C' else 'S' end,
         o.observation_event_id::bigint
  from @cdm.observation o
  join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence', 'specimen')
  union
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' when 19 then 'C' else 'S' end,
         fr.fact_id_1::bigint,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' when 19 then 'C' else 'S' end,
         fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (19, 21, 27, 36) and fr.domain_concept_id_2 in (19, 21, 27, 36)
),
lk as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
rl as (
  select t1, id1, t2, id2 from lk where t1 <> 'S' and t2 <> 'S'
),
bspl as (
  select lk.t1 as t, lk.id1 as rid, lk.id2 as specimen_id
  from lk
  join @cdm.specimen s on s.specimen_id = lk.id2
  where lk.t2 = 'S' and lk.t1 in ('M', 'O')
    and s.specimen_concept_id in (select concept_id from bsp)
),
cm as (
  select m.measurement_id::bigint as rid, m.person_id, m.measurement_date as d,
         case when m.value_as_concept_id in (select concept_id from org) then m.value_as_concept_id end as own_org
  from @cdm.measurement m
  join ed on ed.person_id = m.person_id
  where (m.value_as_concept_id in (select concept_id from org)
         or (m.measurement_concept_id in (select concept_id from mtest)
             and (m.value_as_concept_id in (select concept_id from pos)
                  or (m.measurement_concept_id = 46273413
                      and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)))))
    and (m.measurement_concept_id in (select concept_id from btest)
         or m.measurement_id in (select rid from bspl where t = 'M'))
    and (m.visit_occurrence_id in (select visit_occurrence_id from edv)
         or (m.visit_occurrence_id is null and m.measurement_date >= ed.index_date))
),
co as (
  select o.observation_id::bigint as rid, o.person_id, o.observation_date as d,
         o.visit_occurrence_id as vid,
         case when o.observation_concept_id in (select concept_id from org) then o.observation_concept_id
              else o.value_as_concept_id end as own_org
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from org)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
     or (o.value_as_concept_id in (select concept_id from org)
         and o.observation_concept_id not in (select concept_id from hc))
),
solo as (
  select co.rid, co.person_id, co.d, co.own_org
  from co
  join ed on ed.person_id = co.person_id
  where co.rid in (select rid from bspl where t = 'O')
    and (co.vid in (select visit_occurrence_id from edv)
         or (co.vid is null and co.d >= ed.index_date))
    and not exists (select 1 from rl join cm on cm.rid = rl.id2
                    where rl.t1 = 'O' and rl.id1 = co.rid and rl.t2 = 'M')
),
anc as (
  select c.rid, c.person_id, c.d, c.own_org
  from cm c
  where c.own_org is null
     or not exists (select 1 from rl join cm b on b.rid = rl.id2 and b.own_org is null
                    where rl.t1 = 'M' and rl.id1 = c.rid and rl.t2 = 'M')
),
lorg as (
  select a.rid, m2.value_as_concept_id as org_id, 'M' as mt, m2.measurement_id::bigint as mid
  from anc a
  join rl on rl.t1 = 'M' and rl.id1 = a.rid and rl.t2 = 'M'
  join @cdm.measurement m2 on m2.measurement_id = rl.id2
  where a.own_org is null and m2.value_as_concept_id in (select concept_id from org)
  union
  select a.rid, co.own_org, 'O', co.rid
  from anc a
  join rl on rl.t1 = 'M' and rl.id1 = a.rid and rl.t2 = 'O'
  join co on co.rid = rl.id2
  where a.own_org is null
),
iso as (
  select 'M' || a.rid as isolate_id, a.person_id, a.own_org as organism_concept_id, 'M' as t, a.rid, a.d
  from anc a
  where a.own_org is not null
  union
  select 'M' || a.rid || '-' || l.org_id, a.person_id, l.org_id, 'M', a.rid, a.d
  from anc a
  join lorg l on l.rid = a.rid
  union
  select 'M' || a.rid, a.person_id, null::integer, 'M', a.rid, a.d
  from anc a
  where a.own_org is null and not exists (select 1 from lorg l where l.rid = a.rid)
  union
  select 'O' || s.rid, s.person_id, s.own_org, 'O', s.rid, s.d
  from solo s
),
iso2 as (
  select i.*
  from iso i
  where i.organism_concept_id is not null
     or not exists (
          select 1 from iso j
          where j.person_id = i.person_id and j.organism_concept_id is not null
            and (j.d = i.d
                 or exists (select 1 from bspl s1
                            join bspl s2 on s2.specimen_id = s1.specimen_id
                            where s1.t = i.t and s1.rid = i.rid and s2.t = j.t and s2.rid = j.rid)))
),
mem as (
  select isolate_id, t, rid from iso2
  union
  select i.isolate_id, l.mt, l.mid
  from iso2 i
  join lorg l on i.t = 'M' and l.rid = i.rid and l.org_id = i.organism_concept_id
),
nb1 as (
  select m.isolate_id, rl.t2 as t, rl.id2 as rid
  from mem m
  join rl on rl.t1 = m.t and rl.id1 = m.rid
),
nb2 as (
  select n.isolate_id, rl.t2 as t, rl.id2 as rid
  from nb1 n
  join rl on rl.t1 = n.t and rl.id1 = n.rid
  where not (n.t = 'M' and n.rid in (select rid from cm))
    and not (n.t = 'O' and n.rid in (select rid from co))
),
isp as (
  select distinct i.isolate_id, b.specimen_id
  from iso2 i
  join bspl b on b.t = i.t and b.rid = i.rid
),
spn as (
  select isp.isolate_id, lk.t1 as t, lk.id1 as rid
  from isp
  join lk on lk.t2 = 'S' and lk.id2 = isp.specimen_id and lk.t1 <> 'S'
  where isp.specimen_id in (select specimen_id from isp group by specimen_id having count(*) = 1)
),
nb as (
  select isolate_id, t, rid from nb1
  union
  select isolate_id, t, rid from nb2
  union
  select isolate_id, t, rid from spn
  except
  select isolate_id, t, rid from mem
),
rec as (
  select 'M' as t, m.measurement_id::bigint as rid, m.measurement_concept_id as cid,
         m.value_as_concept_id as vid, m.value_as_number as num,
         lower(coalesce(m.value_source_value, '')) as vs,
         concat_ws(' ', m.measurement_source_value, m.value_source_value) as src
  from @cdm.measurement m
  where m.measurement_id in (select rid from nb where t = 'M')
  union all
  select 'O', o.observation_id::bigint, o.observation_concept_id, o.value_as_concept_id, o.value_as_number,
         lower(coalesce(o.value_as_string, '')),
         concat_ws(' ', o.observation_source_value, o.value_as_string, o.value_source_value)
  from @cdm.observation o
  where o.observation_id in (select rid from nb where t = 'O')
  union all
  select 'C', c.condition_occurrence_id::bigint, c.condition_concept_id, null::integer, null::numeric,
         '', c.condition_source_value
  from @cdm.condition_occurrence c
  where c.condition_occurrence_id in (select rid from nb where t = 'C')
),
rtx as (
  select nb.isolate_id, r.vid, r.num, r.vs,
         lower(concat_ws(' ', c1.concept_name, c2.concept_name, r.src)) as txt,
         lower(coalesce(c2.concept_name, '')) as vname
  from nb
  join rec r on r.t = nb.t and r.rid = nb.rid
  left join @cdm.concept c1 on c1.concept_id = r.cid
  left join @cdm.concept c2 on c2.concept_id = r.vid
),
res as (
  select isolate_id, txt
  from rtx
  where coalesce(vid, 0) not in (select concept_id from neg)
    and vname not in ('susceptible', 'sensitive', 'intermediate', 'susceptible-dose dependent')
    and coalesce(num, 1) <> 0
    and vs not in ('no', 'n', '0', 'false', 's', 'i', 'susceptible', 'sensitive', 'sensible', 'intermediate')
    and (vname in ('resistant', 'positive', 'yes', 'present', 'detected', 'true')
         or vs in ('r', 'resistant', 'resistente', 'yes', 'si', 'sí', '1')
         or txt ~ 'resist')
),
ph as (
  select isolate_id, 1 as phenotype from res
  where (txt ~ 'ampicil' and txt !~ 'sulbact') or txt ~ 'penicil'
  union
  select isolate_id, 2 from res where txt ~ '(meticil|methicil|oxacil)'
  union
  select isolate_id, 3 from res where txt ~ 'vancom'
  union
  select isolate_id, 4 from res where txt ~ '(amoxicil|clavul)'
  union
  select isolate_id, 5 from res where txt ~ 'piperacil' or (txt ~ 'tazobact' and txt !~ 'ceftoloz')
  union
  select isolate_id, 6 from res where txt ~ '(ceftriax|cefotax)'
  union
  select isolate_id, 7 from res where txt ~ 'cefepim'
  union
  select isolate_id, 8 from res where txt ~ 'ceftazid' and txt !~ 'avibact'
  union
  select isolate_id, 9 from res where txt ~ '(ciproflox|fluoroquinol)'
  union
  select isolate_id, 10 from res where txt ~ '(meropen|carbapen)'
  union
  select isolate_id, 11 from res where txt ~ 'ceftoloz'
  union
  select isolate_id, 12 from res where txt ~ 'avibact'
)
select ph.isolate_id, ph.phenotype
from ph
where ph.isolate_id in (select isolate_id from iso2)
