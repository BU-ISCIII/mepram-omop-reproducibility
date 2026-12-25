-- s3_72 'MDRO colonisation' < last 12 months (colonisation date item 81 within 0 to 365 days before the index date; MDRO item 86 not used, E11): colonisation records of s3_69, each dated by its own date (carrier observation, history observation or linked organism record)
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
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
),
car as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4280828)
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4259632)
),
dom(dom_id, tbl) as (
  values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence'),
         (10, 'procedure_occurrence'), (13, 'drug_exposure'), (17, 'device_exposure'),
         (8, 'visit_occurrence'), (32527, 'episode')
),
lnk as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1,
         lower(split_part(fc.concept_name, '.', 1)) as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join @cdm.concept fc on fc.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation'::text, o.observation_id::bigint,
         lower(split_part(fc.concept_name, '.', 1)), o.observation_event_id::bigint
  from @cdm.observation o
  join @cdm.concept fc on fc.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select d1.tbl::text, fr.fact_id_1::bigint, d2.tbl::text, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.dom_id = fr.domain_concept_id_1
  join dom d2 on d2.dom_id = fr.domain_concept_id_2
),
lnk2 as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
org_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id, m.person_id, m.measurement_date as d
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union
  select 'observation'::text, o.observation_id::bigint, o.person_id, o.observation_date
  from @cdm.observation o
  where (o.value_as_concept_id in (select concept_id from org)
         or o.observation_concept_id in (select concept_id from org))
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
cobs as (
  select o.observation_id::bigint as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
),
h1 as (
  select r.person_id, r.d, l.t2 as t, l.id2 as id
  from org_rec r
  join lnk2 l on l.t1 = r.t and l.id1 = r.id
  where l.t2 <> 'visit_occurrence'
),
col as (
  select o.person_id, o.observation_date as d
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
  union all
  select o.person_id, o.observation_date
  from @cdm.observation o
  where o.observation_concept_id in (1340204, 40770405)
    and o.value_as_concept_id in (select concept_id from car)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  union all
  select h1.person_id, h1.d
  from h1
  join cobs cb on h1.t = 'observation' and cb.id = h1.id
  union all
  select h1.person_id, h1.d
  from h1
  join lnk2 l on l.t1 = h1.t and l.id1 = h1.id
  join cobs cb on l.t2 = 'observation' and cb.id = l.id2
)
select distinct c.person_id
from col c
join idx i on i.person_id = c.person_id
where c.d between i.index_date - 365 and i.index_date
