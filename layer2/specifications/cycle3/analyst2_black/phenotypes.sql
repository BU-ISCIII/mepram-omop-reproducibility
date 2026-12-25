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
lnk2 as (
  select t1, id1, t2, id2 from lnk
  union
  select a.t1, a.id1, b.t2, b.id2
  from lnk a
  join lnk b on a.t2 = 'specimen' and b.t1 = 'specimen' and b.id1 = a.id2
  where not (a.t1 = b.t2 and a.id1 = b.id2)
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
  select b.mid, b.person_id, b.measurement_date,
         case when b.value_as_concept_id in (select concept_id from org) then b.value_as_concept_id end as oc
  from bcr b
  where b.value_as_concept_id in (select concept_id from org)
     or b.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994)
     or b.vs in ('positive', 'positivo', 'pos', 'yes', 'si', '1')
),
iso_p as (
  select p.mid
  from bcp p
  where p.oc is null
    and not exists (
      select 1 from bcp q
      where q.oc is not null
        and q.person_id = p.person_id
        and (q.measurement_date = p.measurement_date
             or exists (select 1 from lnk2 l
                        where l.t1 = 'measurement' and l.id1 = p.mid
                          and l.t2 = 'measurement' and l.id2 = q.mid)))
),
iso as (
  select b.mid as isolate_id from bcp b where b.oc is not null
  union
  select mid from iso_p
),
h1 as (
  select l.id1 as isolate_id, l.t2 as tbl, l.id2 as id
  from lnk2 l
  where l.t1 = 'measurement' and l.id1 in (select isolate_id from iso)
),
h2 as (
  select h.isolate_id, l.t2 as tbl, l.id2 as id
  from h1 h
  join lnk2 l on l.t1 = h.tbl and l.id1 = h.id
  where not (h.tbl = 'measurement' and h.id in (select isolate_id from iso))
),
reach as (
  select r.isolate_id, r.tbl, r.id
  from (
    select isolate_id, 'measurement'::text as tbl, isolate_id as id from iso
    union select isolate_id, tbl, id from h1
    union select isolate_id, tbl, id from h2
  ) r
  where not (r.tbl = 'measurement' and r.id <> r.isolate_id and r.id in (select isolate_id from iso))
),
sus(code, comp) as (values
  (1, 'ampicillin'), (1, 'amoxicillin'), (1, 'penicillin'), (1, 'penicillin g'), (1, 'penicillin v'),
  (2, 'methicillin'), (2, 'oxacillin'), (2, 'cefoxitin'),
  (3, 'vancomycin'),
  (4, 'amoxicillin+clavulanate'),
  (5, 'piperacillin+tazobactam'),
  (6, 'ceftriaxone'), (6, 'cefotaxime'),
  (7, 'cefepime'),
  (8, 'ceftazidime'),
  (9, 'ciprofloxacin'),
  (10, 'meropenem'),
  (11, 'ceftolozane+tazobactam'),
  (12, 'ceftazidime+avibactam')),
stc as (
  select c.concept_id, s.code
  from @cdm.concept c
  join sus s on lower(split_part(c.concept_name, ' [Susceptibility]', 1)) = s.comp
  where c.vocabulary_id = 'LOINC'
    and c.concept_name like '%[Susceptibility]%'
),
pa as (
  select r.isolate_id, t.code
  from reach r
  join @cdm.measurement m on r.tbl = 'measurement' and m.measurement_id = r.id
  join stc t on t.concept_id = m.measurement_concept_id
  where m.value_as_concept_id in (4148441, 45878594)
     or lower(trim(coalesce(m.value_source_value, ''))) in ('r', 'resistant', 'resistente')
  union
  select r.isolate_id, t.code
  from reach r
  join @cdm.observation o on r.tbl = 'observation' and o.observation_id = r.id
  join stc t on t.concept_id = o.observation_concept_id
  where o.value_as_concept_id in (4148441, 45878594)
     or lower(trim(coalesce(o.value_as_string, ''))) in ('r', 'resistant', 'resistente')
),
rph(code, c) as (values
  (1, 4253018), (1, 37118023),
  (2, 4019195), (2, 36716392), (2, 37017617), (2, 605510), (2, 37079272), (2, 44806672), (2, 440940),
  (3, 4034133), (3, 4225532), (3, 4249133), (3, 3654770), (3, 44806675), (3, 4228938), (3, 4229404)),
rpc as (
  select r.code, ca.descendant_concept_id as concept_id
  from rph r
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = r.c
  union
  select code, c from rph
),
pb as (
  select r.isolate_id, p.code
  from reach r
  join @cdm.measurement m on r.tbl = 'measurement' and m.measurement_id = r.id
  join rpc p on p.concept_id in (m.measurement_concept_id, m.value_as_concept_id)
  where coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
    and lower(trim(coalesce(m.value_source_value, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
  union
  select r.isolate_id, p.code
  from reach r
  join @cdm.observation o on r.tbl = 'observation' and o.observation_id = r.id
  join rpc p on p.concept_id in (o.observation_concept_id, o.value_as_concept_id)
  where coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
  union
  select r.isolate_id, p.code
  from reach r
  join @cdm.condition_occurrence co on r.tbl = 'condition_occurrence' and co.condition_occurrence_id = r.id
  join rpc p on p.concept_id = co.condition_concept_id
)
select distinct z.isolate_id, z.code as phenotype
from (
  select isolate_id, code from pa
  union
  select isolate_id, code from pb
) z
