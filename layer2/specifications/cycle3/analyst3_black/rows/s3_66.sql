with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)
         ) as index_date
  from @cdm.person p
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
),
mi as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 37016308
),
mcs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (45770553, 37017134, 37016308, 37017452)
  union
  select concept_id from @cdm.concept where concept_id in (36307673, 1621092, 1988251, 21491103)
),
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4280828, 4084877)
),
lnk0 as (
  select 'measurement'::varchar as t1, m.measurement_id::bigint as id1,
         lower(c.concept_name)::varchar as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join @cdm.concept c on c.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation', o.observation_id::bigint, lower(c.concept_name), o.observation_event_id::bigint
  from @cdm.observation o
  join @cdm.concept c on c.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select lower(c1.concept_name), f.fact_id_1::bigint, lower(c2.concept_name), f.fact_id_2::bigint
  from @cdm.fact_relationship f
  join @cdm.concept c1 on c1.concept_id = f.domain_concept_id_1
  join @cdm.concept c2 on c2.concept_id = f.domain_concept_id_2
),
lnk1 as (
  select case when t1 like 'measurement%' then 'M' when t1 like 'observation%' then 'O'
              when t1 like 'specimen%' then 'S' when t1 like 'condition%' then 'C' else 'X' end as t1,
         id1,
         case when t2 like 'measurement%' then 'M' when t2 like 'observation%' then 'O'
              when t2 like 'specimen%' then 'S' when t2 like 'condition%' then 'C' else 'X' end as t2,
         id2
  from lnk0
),
lnk as (
  select t1, id1, t2, id2 from lnk1
  union
  select t2, id2, t1, id1 from lnk1
),
crow as (
  select 'O'::text as t, o.observation_id::bigint as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
     or o.value_as_concept_id in (select concept_id from car)
),
mrow as (
  select 'O'::text as t, o.observation_id::bigint as id, o.person_id, o.observation_date as d
  from @cdm.observation o
  where o.observation_concept_id not in (select concept_id from car)
    and (o.value_as_concept_id in (select concept_id from mcs)
         or (o.observation_concept_id in (select concept_id from mcs)
             and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
             and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
             and not (coalesce(o.value_as_concept_id, 0) = 0 and coalesce(o.value_as_number, 1) = 0)
             and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative', 'none')))
  union all
  select 'M'::text, m.measurement_id::bigint, m.person_id, m.measurement_date
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from mcs)
     or (m.measurement_concept_id in (select concept_id from mcs)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and not (coalesce(m.value_as_concept_id, 0) = 0 and coalesce(m.value_as_number, 1) = 0))
)
select c.person_id
from @cdm.condition_occurrence c
join idx i on i.person_id = c.person_id
where c.condition_concept_id in (select concept_id from mi)
  and c.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from mi)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and not (coalesce(o.value_as_concept_id, 0) = 0 and coalesce(o.value_as_number, 1) = 0)
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative', 'none')
  and o.observation_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from mi)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date < i.index_date
union
select r.person_id
from mrow r
join idx i on i.person_id = r.person_id
where r.d < i.index_date
  and not exists (select 1 from lnk l
                  join crow c on c.t = l.t2 and c.id = l.id2
                  where l.t1 = r.t and l.id1 = r.id)
  and not exists (select 1 from lnk l1
                  join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
                  join crow c on c.t = l2.t2 and c.id = l2.id2
                  where l1.t1 = r.t and l1.id1 = r.id)
