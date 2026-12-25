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
hist as (
  select generate_series(1340204, 1340226) as concept_id
  union all
  select unnest(array[4214956, 4215685, 4207283, 3021806, 3027619, 40770405, 3002660, 3035885,
    4160039, 4160001, 46234706])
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
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4280828
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4259632
),
colo as (
  select co.person_id, co.condition_start_date as d from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from car)
  union all
  select x.person_id, x.d from mo x
  where x.c in (select concept_id from car)
    and coalesce(x.v, 0) not in (select concept_id from neg)
    and coalesce(x.q, 0) not in (select concept_id from neg)
    and coalesce(x.vn, 1) <> 0
    and lower(trim(coalesce(x.vs, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'negativo',
        'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
  union all
  select x.person_id, x.d from mo x
  where x.v in (select concept_id from car)
    and x.c in (select concept_id from hist)
    and coalesce(x.q, 0) not in (select concept_id from neg)
  union all
  select x.person_id, x.d from mo x
  join lnk l on l.d1 = x.dom and l.f1 = x.rid
  join mo y on y.dom = l.d2 and y.rid = l.f2
  where x.c in (select concept_id from car)
    and y.v in (select concept_id from org)
)
select distinct c.person_id
from colo c join idx i on i.person_id = c.person_id
where c.d between i.index_date - 365 and i.index_date
