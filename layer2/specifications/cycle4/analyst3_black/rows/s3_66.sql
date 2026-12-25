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
hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
),
inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4170143, 255848, 81902, 4028062, 3655135, 195856, 192956, 201093, 4320030, 435613, 4258835, 42537216, 72410, 141663, 4262590, 4028265, 4119460, 4193988, 4129391, 4200518, 4028070, 4207307, 4044878, 4283893, 4226263, 4328373)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4291005, 4280828, 1243997)
),
mdro_attr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 21491103, 1988251, 36304673, 37016308, 4249827)
),
mdro_val(concept_id) as (values (36307673), (1621092), (37017134), (45770553)),
mdro_inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37016308, 4249827, 761972, 40486500, 4328822, 4141201, 36304673)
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
prev as (
  select 'condition_occurrence'::text as tbl, c.condition_occurrence_id::bigint as rid
  from @cdm.condition_occurrence c
  join idx i on i.person_id = c.person_id
  where c.condition_concept_id in (select concept_id from inf)
    and c.condition_start_date < i.index_date
  union all
  select 'observation'::text, o.observation_id::bigint
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where o.observation_date < i.index_date
    and (o.observation_concept_id in (select concept_id from inf)
         or (o.observation_concept_id in (select concept_id from hist) and o.value_as_concept_id in (select concept_id from inf)))
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
mdro_rec as (
  select 'observation'::text as tbl, o.observation_id::bigint as rid, o.person_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdro_attr)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0
         and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected'))
     or o.value_as_concept_id in (select concept_id from mdro_val)
     or o.qualifier_concept_id in (select concept_id from mdro_val)
  union all
  select 'measurement'::text, m.measurement_id::bigint, m.person_id
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdro_attr)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_val)
  union all
  select 'condition_occurrence'::text, c.condition_occurrence_id::bigint, c.person_id
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from mdro_attr)
)
select r.person_id
from mdro_rec r
where exists (
        select 1 from lnk l
        join prev p on p.tbl = l.t2 and p.rid = l.id2
        where l.t1 = r.tbl and l.id1 = r.rid)
   or exists (
        select 1 from lnk l1
        join lnk l2 on l2.t1 = l1.t2 and l2.id1 = l1.id2
        join prev p on p.tbl = l2.t2 and p.rid = l2.id2
        where l1.t1 = r.tbl and l1.id1 = r.rid and l1.t2 <> 'visit_occurrence')
union
select c.person_id
from @cdm.condition_occurrence c
join idx i on i.person_id = c.person_id
where c.condition_concept_id in (select concept_id from mdro_inf)
  and c.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_date < i.index_date
  and ((o.observation_concept_id in (select concept_id from mdro_inf)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
       or (o.observation_concept_id in (select concept_id from hist) and o.value_as_concept_id in (select concept_id from mdro_inf)))
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
