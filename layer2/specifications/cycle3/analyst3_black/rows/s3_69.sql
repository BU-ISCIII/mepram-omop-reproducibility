with org as (
  select concept_id from @cdm.concept
  where vocabulary_id = 'SNOMED' and concept_class_id = 'Organism'
),
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4280828, 4084877)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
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
orow as (
  select 'O'::text as t, o.observation_id::bigint as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
     or o.value_as_concept_id in (select concept_id from org)
  union all
  select 'M'::text, m.measurement_id::bigint
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from car)
  and (o.value_as_concept_id in (select concept_id from org)
       or o.observation_concept_id not in (4280828, 4084877)
       or exists (select 1 from lnk l
                  join orow r on r.t = l.t2 and r.id = l.id2
                  where l.t1 = 'O' and l.id1 = o.observation_id))
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from car)
  and o.value_as_concept_id not in (4280828, 4084877)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
