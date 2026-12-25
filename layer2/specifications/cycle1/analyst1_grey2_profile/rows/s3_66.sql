-- s3_66 MDRO infection < last 12 months (item 79 Yes, item 74 before the index date): previous-infection condition (s3_61 set, status not 32890) dated strictly before the index date, linked in one or two hops (event fields, FACT_RELATIONSHIP; never through a visit) to a non-negated MDRO observation (37017134, 45770553, 37018321 + desc) (G2, G6, G10; E5, E8, E11)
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
inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373, 195588, 198199, 195856)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (132797, 196236, 4291005, 439727, 4267414)
),
mdro as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
),
dom(dom_id, tbl) as (
  values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence'),
         (10, 'procedure_occurrence'), (13, 'drug_exposure'), (17, 'device_exposure')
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
pinf as (
  select co.condition_occurrence_id::bigint as id, co.person_id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf)
    and coalesce(co.condition_status_concept_id, 0) <> 32890
    and co.condition_start_date < i.index_date
),
mdro_pos as (
  select o.observation_id::bigint as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from mdro)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
),
m1 as (
  select l.t2 as t, l.id2 as id
  from mdro_pos m
  join lnk2 l on l.t1 = 'observation' and l.id1 = m.id
  where l.t2 <> 'visit_occurrence'
)
select distinct p.person_id
from pinf p
where exists (select 1 from m1 where m1.t = 'condition_occurrence' and m1.id = p.id)
   or exists (select 1
              from m1
              join lnk2 l on l.t1 = m1.t and l.id1 = m1.id
              where l.t2 = 'condition_occurrence' and l.id2 = p.id)
