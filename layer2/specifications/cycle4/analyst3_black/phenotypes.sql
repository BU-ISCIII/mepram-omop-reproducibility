with ed as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  join @cdm.concept_ancestor ca on ca.descendant_concept_id = v.visit_concept_id
  where ca.ancestor_concept_id in (9203, 262)
  group by v.person_id
),
av as (select v.person_id, min(v.visit_start_date) as d from @cdm.visit_occurrence v group by v.person_id),
obp as (select op.person_id, min(op.observation_period_start_date) as d from @cdm.observation_period op group by op.person_id),
idx as (
  select p.person_id, coalesce(ed.d, av.d, obp.d) as index_date
  from @cdm.person p
  left join ed on ed.person_id = p.person_id
  left join av on av.person_id = p.person_id
  left join obp on obp.person_id = p.person_id
),
neg(concept_id) as (values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4253629), (4124462), (45878582), (45878588), (4272339), (45880729), (763692), (45876662), (4118638), (45884119), (4301433), (45878559), (4129922), (45877986), (4139623), (4069590), (45884153)),
pos(concept_id) as (values (9191), (45884084), (4126681), (45877985), (4188539), (45877994), (4181412), (45879438), (1094302), (4253628), (4135944), (45879152)),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
    and ca.descendant_concept_id not in (37017134, 45770553, 4249826)
),
mdro_attr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 21491103, 1988251, 36304673, 37016308)
),
culture_test as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4189544, 3023368, 3002619, 3024461, 3005745, 3006673, 3013867, 3011298, 3042936, 3000494, 3000372, 3009171, 1176227)
),
blood_test as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4107893, 3023368, 3005745, 3006673, 3009171, 3004730, 3007827, 3017348, 3017879, 1469621, 1470017, 1617249, 1176227)
),
blood_spec as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4001225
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
cand as (
  select 'measurement'::text as tbl, m.measurement_id::bigint as rid, m.person_id, m.measurement_date as rdate,
         m.value_as_concept_id as organism, m.measurement_concept_id as test_cid, 'A'::text as form
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
    and m.measurement_concept_id not in (select concept_id from mdro_attr)
  union all
  select 'observation'::text, o.observation_id::bigint, o.person_id, o.observation_date,
         o.observation_concept_id, null::integer, 'B'::text
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
  union all
  select 'measurement'::text, m.measurement_id::bigint, m.person_id, m.measurement_date,
         null::integer, m.measurement_concept_id, 'C'::text
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from culture_test)
    and m.value_as_concept_id in (select concept_id from pos)
),
bl as (
  select c.tbl, c.rid
  from cand c
  where c.test_cid in (select concept_id from blood_test)
  union
  select c.tbl, c.rid
  from cand c
  join lnk l on l.t1 = c.tbl and l.id1 = c.rid
  join @cdm.specimen s on l.t2 = 'specimen' and s.specimen_id = l.id2
  where s.specimen_concept_id in (select concept_id from blood_spec)
  union
  select c.tbl, c.rid
  from cand c
  join lnk l on l.t1 = c.tbl and l.id1 = c.rid
  join @cdm.measurement m on l.t2 = 'measurement' and m.measurement_id = l.id2
  where m.measurement_concept_id in (select concept_id from blood_test)
  union
  select c.tbl, c.rid
  from cand c
  join lnk l1 on l1.t1 = c.tbl and l1.id1 = c.rid
  join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
  join @cdm.specimen s on l2.t2 = 'specimen' and s.specimen_id = l2.id2
  where l1.t2 not in ('specimen', 'visit_occurrence')
    and s.specimen_concept_id in (select concept_id from blood_spec)
),
f as (
  select c.tbl, c.rid, c.person_id, c.rdate, c.organism, c.test_cid, c.form
  from cand c
  join idx i on i.person_id = c.person_id
  where exists (select 1 from bl b where b.tbl = c.tbl and b.rid = c.rid)
    and c.rdate >= i.index_date
),
iso as (
  select f.tbl, f.rid, f.person_id
  from f
  where f.form = 'A'
  union all
  select f.tbl, f.rid, f.person_id
  from f
  where f.form = 'B'
    and not exists (select 1 from f f2 where f2.person_id = f.person_id and f2.form = 'A')
  union all
  select f.tbl, f.rid, f.person_id
  from f
  where f.form = 'C'
    and not exists (select 1 from f f2 where f2.person_id = f.person_id and f2.form in ('A', 'B'))
),
near as (
  select i.tbl as itbl, i.rid as irid, i.tbl as t, i.rid as id
  from iso i
  union
  select i.tbl, i.rid, l.t2, l.id2
  from iso i
  join lnk l on l.t1 = i.tbl and l.id1 = i.rid
  union
  select i.tbl, i.rid, l2.t2, l2.id2
  from iso i
  join lnk l1 on l1.t1 = i.tbl and l1.id1 = i.rid
  join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
  where l1.t2 not in ('specimen', 'visit_occurrence')
    and not exists (select 1 from iso x where x.tbl = l1.t2 and x.rid = l1.id2)
),
ph_map(concept_id, phenotype) as (values
  (37042456, 1), (3967595, 1), (37074113, 1), (37052798, 1),
  (37060998, 2), (37025855, 2),
  (37042923, 3),
  (37038447, 4), (3967504, 4),
  (37055082, 5), (3967555, 5),
  (37050543, 6), (3967472, 6), (37030670, 6), (3967634, 6),
  (37022081, 7), (3967667, 7),
  (37061061, 8), (3967521, 8),
  (37048138, 9), (3967436, 9),
  (37070099, 10), (3967285, 10),
  (37071989, 11), (3967502, 11),
  (37075895, 12), (3967281, 12)),
nonres as (
  select concept_id from neg
  union
  select c.concept_id
  from @cdm.concept c
  where c.concept_id in (4038110, 36210475, 4043352, 45881795)
),
ph_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id, pm.phenotype
  from @cdm.measurement m
  join ph_map pm on pm.concept_id = m.measurement_concept_id
  where coalesce(m.value_as_concept_id, 0) not in (select concept_id from nonres)
    and coalesce(m.value_as_number, 1) <> 0
    and lower(trim(coalesce(m.value_source_value, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected', 's', 'i', 'susceptible', 'sensitive', 'intermediate')
  union all
  select 'observation'::text, o.observation_id::bigint, pm.phenotype
  from @cdm.observation o
  join ph_map pm on pm.concept_id = o.observation_concept_id
  where coalesce(o.value_as_concept_id, 0) not in (select concept_id from nonres)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected', 's', 'i', 'susceptible', 'sensitive', 'intermediate')
)
select distinct n.itbl || ':' || n.irid::text as isolate_id, p.phenotype
from near n
join ph_rec p on p.t = n.t and p.id = n.id
