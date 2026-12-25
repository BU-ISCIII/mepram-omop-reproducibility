with ed as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  join @cdm.concept_ancestor ca on ca.descendant_concept_id = v.visit_concept_id
  where ca.ancestor_concept_id in (9203, 262)
  group by v.person_id
),
av as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  group by v.person_id
),
obp as (
  select op.person_id, min(op.observation_period_start_date) as d
  from @cdm.observation_period op
  group by op.person_id
),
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
mdro_attr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 21491103, 1988251, 36304673, 37016308)
),
mdro_val(concept_id) as (values (36307673), (1621092), (37017134), (45770553)),
mdro_org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553)
),
entero as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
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
  select 'A'::text as k, 'measurement'::text as tbl, m.measurement_id::bigint as rid, m.person_id, m.measurement_date as rdate,
         m.measurement_concept_id as test_cid, m.value_as_concept_id as organism_concept_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
    and m.measurement_concept_id not in (select concept_id from mdro_attr)
  union all
  select 'B'::text, 'observation'::text, o.observation_id::bigint, o.person_id, o.observation_date, null::integer, o.observation_concept_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
  union all
  select 'C'::text, 'measurement'::text, m.measurement_id::bigint, m.person_id, m.measurement_date, m.measurement_concept_id, null::integer
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from culture_test)
    and m.value_as_concept_id in (select concept_id from pos)
),
blood as (
  select x.tbl, x.rid
  from cand x
  where x.test_cid in (select concept_id from blood_test)
     or exists (
       select 1 from lnk l
       join @cdm.specimen s on s.specimen_id = l.id2
       where l.t1 = x.tbl and l.id1 = x.rid and l.t2 = 'specimen'
         and s.specimen_concept_id in (select concept_id from blood_spec))
     or exists (
       select 1 from lnk l
       join @cdm.measurement m2 on m2.measurement_id = l.id2
       where l.t1 = x.tbl and l.id1 = x.rid and l.t2 = 'measurement'
         and m2.measurement_concept_id in (select concept_id from blood_test))
     or exists (
       select 1 from lnk l1
       join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
       join @cdm.specimen s on s.specimen_id = l2.id2
       where l1.t1 = x.tbl and l1.id1 = x.rid and l1.t2 not in ('specimen', 'visit_occurrence')
         and l2.t2 = 'specimen' and s.specimen_concept_id in (select concept_id from blood_spec))
),
f as (
  select x.*
  from cand x
  join idx i on i.person_id = x.person_id
  where x.rdate >= i.index_date
    and exists (select 1 from blood b where b.tbl = x.tbl and b.rid = x.rid)
),
iso as (
  select * from f where k = 'A'
  union all
  select * from f where k = 'B' and person_id not in (select person_id from f where k = 'A')
  union all
  select * from f where k = 'C' and person_id not in (select person_id from f where k in ('A', 'B'))
),
near as (
  select x.tbl as itbl, x.rid as irid, x.tbl as tbl, x.rid as rid
  from iso x
  union
  select x.tbl, x.rid, l.t2, l.id2
  from iso x
  join lnk l on l.t1 = x.tbl and l.id1 = x.rid
  union
  select x.tbl, x.rid, l2.t2, l2.id2
  from iso x
  join lnk l1 on l1.t1 = x.tbl and l1.id1 = x.rid
  join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
  where l1.t2 not in ('specimen', 'visit_occurrence')
    and not exists (select 1 from iso y where y.tbl = l1.t2 and y.rid = l1.id2)
),
mdro_rec as (
  select 'observation'::text as tbl, o.observation_id::bigint as rid
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdro_attr)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0
         and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected'))
     or o.value_as_concept_id in (select concept_id from mdro_val)
     or o.qualifier_concept_id in (select concept_id from mdro_val)
  union all
  select 'measurement'::text, m.measurement_id::bigint
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdro_attr)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_val)
  union all
  select 'condition_occurrence'::text, c.condition_occurrence_id::bigint
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from mdro_attr)
)
select x.tbl || ':' || x.rid::text as isolate_id,
       x.person_id,
       coalesce(x.organism_concept_id, 0) as organism_concept_id,
       case
         when x.organism_concept_id = 4011683 then 'Escherichia coli'
         when x.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
         when x.organism_concept_id = 4149419 then 'Staphylococcus aureus'
         when x.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
         when x.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
         when x.organism_concept_id in (select concept_id from entero) then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case
         when exists (select 1 from near n join mdro_rec r on r.tbl = n.tbl and r.rid = n.rid
                      where n.itbl = x.tbl and n.irid = x.rid) then 1
         when x.organism_concept_id in (select concept_id from mdro_org) then 1
         else 0
       end as mdro
from iso x
