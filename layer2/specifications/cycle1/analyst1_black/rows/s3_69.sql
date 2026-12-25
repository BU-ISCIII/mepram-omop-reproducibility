-- s3_69 Colonisation < last 12 months (form 'Previous colonisation', item 85 filled): 4280828 Carrier of infectious organism + desc as observation attribute (non-negated) or history value, or an organism record (value in 4259632 Organism + desc) linked in one or two hops to a carrier observation whatever its answer (G6); no date restriction (E11)
with neg(concept_id) as (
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
  select 'measurement'::text as t, m.measurement_id::bigint as id, m.person_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union
  select 'observation'::text, o.observation_id::bigint, o.person_id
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
  select r.person_id, l.t2 as t, l.id2 as id
  from org_rec r
  join lnk2 l on l.t1 = r.t and l.id1 = r.id
  where l.t2 <> 'visit_occurrence'
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from car)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340204, 40770405)
  and o.value_as_concept_id in (select concept_id from car)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select h1.person_id
from h1
join cobs cb on h1.t = 'observation' and cb.id = h1.id
union
select h1.person_id
from h1
join lnk2 l on l.t1 = h1.t and l.id1 = h1.id
join cobs cb on l.t2 = 'observation' and cb.id = l.id2
