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
  select 'observation'::text as tbl, o.observation_id::bigint as rid, o.person_id, o.observation_date as rdate
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carrier)
  union all
  select 'condition_occurrence'::text, c.condition_occurrence_id::bigint, c.person_id, c.condition_start_date
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from carrier)
),
org_rec as (
  select 'measurement'::text as tbl, m.measurement_id::bigint as rid, m.person_id, m.measurement_date as rdate
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation'::text, o.observation_id::bigint, o.person_id, o.observation_date
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
),
col_rec as (
  select k.person_id, k.rdate
  from carr_rec k
  union all
  select r.person_id, r.rdate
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
)
select distinct x.person_id
from col_rec x
join idx i on i.person_id = x.person_id
where x.rdate between i.index_date - 365 and i.index_date
