with neg(concept_id) as (values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4253629), (4124462), (45878582), (45878588), (4272339), (45880729), (763692), (45876662), (4118638), (45884119), (4301433), (45878559), (4129922), (45877986), (4139623), (4069590), (45884153)),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
    and ca.descendant_concept_id not in (37017134, 45770553, 4249826)
),
carrier as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4280828, 1243997, 36684426, 37157406)
  union
  select c.concept_id
  from @cdm.concept c
  where c.concept_id = 4084877
),
carrier_org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4280828, 1243997)
    and ca.descendant_concept_id not in (4280828, 1243997)
),
dom(domain_concept_id, tbl) as (values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence'), (10, 'procedure_occurrence'), (17, 'device_exposure'), (13, 'drug_exposure'), (8, 'visit_occurrence')),
fld as (
  select c.concept_id, split_part(c.concept_name, '.', 1) as tbl
  from @cdm.concept c
  where c.vocabulary_id = 'CDM' and c.concept_class_id = 'Field'
),
lnk0 as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1, f.tbl::text as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation'::text, o.observation_id::bigint, f.tbl::text, o.observation_event_id::bigint
  from @cdm.observation o
  join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select d1.tbl::text, fr.fact_id_1::bigint, d2.tbl::text, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.domain_concept_id = fr.domain_concept_id_1
  join dom d2 on d2.domain_concept_id = fr.domain_concept_id_2
),
lnk as (
  select t1, id1, t2, id2 from lnk0
  union
  select t2, id2, t1, id1 from lnk0
),
carr_rec as (
  select 'observation'::text as tbl, o.observation_id::bigint as rid
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carrier)
  union all
  select 'condition_occurrence'::text, c.condition_occurrence_id::bigint
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from carrier)
),
org_rec as (
  select 'measurement'::text as tbl, m.measurement_id::bigint as rid, m.person_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation'::text, o.observation_id::bigint, o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from carrier)
  and o.value_as_concept_id in (select concept_id from org)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from carrier_org)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
union
select c.person_id
from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from carrier_org)
union
select r.person_id
from org_rec r
where exists (
        select 1 from lnk l
        join carr_rec k on k.tbl = l.t2 and k.rid = l.id2
        where l.t1 = r.tbl and l.id1 = r.rid)
   or exists (
        select 1 from lnk l1
        join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
        join carr_rec k on k.tbl = l2.t2 and k.rid = l2.id2
        where l1.t1 = r.tbl and l1.id1 = r.rid and l1.t2 <> 'visit_occurrence')
