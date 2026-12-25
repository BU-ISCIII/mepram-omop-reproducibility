-- s3_66 MDRO infection < last 12 months (item 79 Yes, item 74 before the index date): previous-infection record (s3_61 set) dated before the index date that is, or is linked to (event fields, FACT_RELATIONSHIP, EPISODE_EVENT; up to two hops, not through a visit), an MDRO record dated before the index date (G10); or 37016308 Infection caused by multi drug resistant bacteria + desc dated before the index date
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
pos(concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4188539), (45877994), (4181412), (45879438), (45877737)
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4259632)
),
mdro_val as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
  union
  select c.concept_id from @cdm.concept c where c.concept_id in (36307673, 1621092)
),
mdro_attr as (
  select concept_id from mdro_val
  union
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (1988251, 21491103, 3032808, 3034634, 3035240)
),
mdr_inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37016308)
),
inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373, 195588, 198199, 195856)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (132797, 196236, 4291005, 439727, 4267414)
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
ee as (
  select e.episode_id, lower(split_part(fc.concept_name, '.', 1)) as t, e.event_id::bigint as id
  from @cdm.episode_event e
  join @cdm.concept fc on fc.concept_id = e.episode_event_field_concept_id
),
lk as (
  select t1, id1, t2, id2 from lnk2
  union
  select a.t, a.id, b.t, b.id
  from ee a
  join ee b on b.episode_id = a.episode_id
  where not (a.t = b.t and a.id = b.id)
),
mdro_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  where (m.value_as_concept_id in (select concept_id from mdro_val)
         or (m.measurement_concept_id in (select concept_id from mdro_attr)
             and (m.value_as_concept_id in (select concept_id from pos)
                  or m.value_as_concept_id in (select concept_id from org))))
    and m.measurement_date < i.index_date
  union
  select 'observation'::text, o.observation_id::bigint
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where (o.value_as_concept_id in (select concept_id from mdro_val)
         or (o.observation_concept_id in (select concept_id from mdro_attr)
             and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
             and coalesce(o.value_as_number, 1) <> 0))
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and o.observation_date < i.index_date
),
pinf as (
  select 'condition_occurrence'::text as t, co.condition_occurrence_id::bigint as id, co.person_id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf)
    and co.condition_start_date < i.index_date
  union
  select 'observation'::text, o.observation_id::bigint, o.person_id
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where (o.observation_concept_id in (select concept_id from inf)
         or (o.observation_concept_id in (1340204, 40770405)
             and o.value_as_concept_id in (select concept_id from inf)))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and o.observation_date < i.index_date
),
m1 as (
  select l.t2 as t, l.id2 as id
  from mdro_rec m
  join lk l on l.t1 = m.t and l.id1 = m.id
  where l.t2 <> 'visit_occurrence'
)
select p.person_id
from pinf p
where exists (select 1 from mdro_rec m where m.t = p.t and m.id = p.id)
   or exists (select 1 from m1 where m1.t = p.t and m1.id = p.id)
   or exists (select 1
              from lk l
              join m1 on m1.t = l.t1 and m1.id = l.id1
              where l.t2 = p.t and l.id2 = p.id)
union
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from mdr_inf)
  and co.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (1340204, 40770405)
  and o.value_as_concept_id in (select concept_id from mdr_inf)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date < i.index_date
