with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4253629,
    45878588, 4124462, 45878582, 4272339, 45880729, 4139623, 42530718, 4129922, 45877986, 4301433,
    45878559, 4294169, 45882470, 4069590, 45884153, 4189457, 40481925, 4166732, 4030249, 4032324,
    4038110, 36210475]) as concept_id
),
histp as (
  select generate_series(1340204, 1340226) as concept_id
  union all
  select unnest(array[4214956, 3002660])
),
fd (field_id, dom) as (
  values (1147138, 21), (1147729, 21), (1147165, 27), (1147762, 27), (1147049, 36), (1147822, 36),
         (1147127, 19), (1147663, 19), (1147082, 10), (1147810, 10), (1147094, 13), (1147707, 13),
         (1147115, 17), (1147693, 17)
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1::bigint as f1,
         fr.domain_concept_id_2 as d2, fr.fact_id_2::bigint as f2
  from @cdm.fact_relationship fr
  union all
  select 21, m.measurement_id::bigint, fd.dom, m.measurement_event_id::bigint
  from @cdm.measurement m join fd on fd.field_id = m.meas_event_field_concept_id
  union all
  select fd.dom, m.measurement_event_id::bigint, 21, m.measurement_id::bigint
  from @cdm.measurement m join fd on fd.field_id = m.meas_event_field_concept_id
  union all
  select 27, o.observation_id::bigint, fd.dom, o.observation_event_id::bigint
  from @cdm.observation o join fd on fd.field_id = o.obs_event_field_concept_id
  union all
  select fd.dom, o.observation_event_id::bigint, 27, o.observation_id::bigint
  from @cdm.observation o join fd on fd.field_id = o.obs_event_field_concept_id
),
mo as (
  select 21 as dom, m.measurement_id::bigint as rid, m.person_id, m.measurement_date as d,
         m.measurement_concept_id as c, m.value_as_concept_id as v, m.value_as_number as vn,
         cast(null as integer) as q, m.value_source_value::varchar as vs
  from @cdm.measurement m
  union all
  select 27, o.observation_id::bigint, o.person_id, o.observation_date, o.observation_concept_id,
         o.value_as_concept_id, o.value_as_number, o.qualifier_concept_id, o.value_as_string::varchar
  from @cdm.observation o
),
inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 255848, 4175297, 4028062, 196152, 4195847, 3655135, 195856,
    192956, 81902, 4028265, 4119460, 201093, 4320030, 435613, 4029043, 443600, 4028070, 435785,
    4147498, 4181811, 4149606, 42537216, 42537043, 1077006, 4326841, 43021262, 4044878, 4181583,
    257011, 4226263, 4283893, 372328, 72410, 4262590, 141663, 80482, 4129391, 4193988, 4200518,
    199067, 4328373, 37016308)
  union
  select 4170143
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (194984, 439727, 4267414, 132736, 4202922, 132797, 196236)
),
mdr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 37018321, 37018324, 37016308, 40761210)
),
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4280828
),
pinf as (
  select 19 as dom, co.condition_occurrence_id::bigint as rid, co.person_id, co.condition_concept_id as c
  from @cdm.condition_occurrence co join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf)
    and co.condition_start_date < i.index_date
  union all
  select 27, x.rid, x.person_id, x.c
  from mo x join idx i on i.person_id = x.person_id
  where x.dom = 27 and x.c in (select concept_id from inf)
    and x.d < i.index_date
    and coalesce(x.v, 0) not in (select concept_id from neg)
    and coalesce(x.q, 0) not in (select concept_id from neg)
    and coalesce(x.vn, 1) <> 0
    and lower(trim(coalesce(x.vs, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'negativo',
        'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
  union all
  select 27, x.rid, x.person_id, x.v
  from mo x join idx i on i.person_id = x.person_id
  where x.dom = 27 and x.v in (select concept_id from inf)
    and x.c in (select concept_id from histp)
    and coalesce(x.q, 0) not in (select concept_id from neg)
    and x.d < i.index_date
),
mrow as (
  select x.dom, x.rid, x.person_id, x.d
  from mo x
  where x.v in (select concept_id from mdr)
     or (x.c in (select concept_id from mdr)
         and coalesce(x.v, 0) not in (select concept_id from neg)
         and coalesce(x.q, 0) not in (select concept_id from neg)
         and coalesce(x.vn, 1) <> 0
         and lower(trim(coalesce(x.vs, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'negativo',
             'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido'))
  union all
  select 19, co.condition_occurrence_id::bigint, co.person_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from mdr)
)
select p.person_id from pinf p
where p.c in (select concept_id from mdr)
union
select p.person_id from pinf p
join lnk l on l.d1 = p.dom and l.f1 = p.rid
join mrow r on r.dom = l.d2 and r.rid = l.f2
union
select p.person_id from pinf p
join lnk l1 on l1.d1 = p.dom and l1.f1 = p.rid
join lnk l2 on l2.d1 = l1.d2 and l2.f1 = l1.f2
join mrow r on r.dom = l2.d2 and r.rid = l2.f2
union
select r.person_id from mrow r
join idx i on i.person_id = r.person_id
where r.d < i.index_date
  and not exists (select 1 from lnk l where l.d1 = r.dom and l.f1 = r.rid)
  and exists (select 1 from pinf p where p.person_id = r.person_id)
  and not exists (select 1 from mo z where z.person_id = r.person_id
                  and (z.c in (select concept_id from car) or z.v in (select concept_id from car)))
  and not exists (select 1 from @cdm.condition_occurrence z where z.person_id = r.person_id
                  and z.condition_concept_id in (select concept_id from car))
