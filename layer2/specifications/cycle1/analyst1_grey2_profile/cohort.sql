-- cohort.sql: all persons; index date (G1); sepsis = item 46 (sepsis concepts, septic shock excluded); bc_positive = item 95 (G7 revised: 3009171 Fungus identified in Blood by Culture added; G8)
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
sepsis_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 196236
),
sepsis_p as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sepsis_cs)
  union
  select o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sepsis_cs)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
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
blood_spec as (
  select s.specimen_id::bigint as specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
culture as (
  select m.measurement_id::bigint as measurement_id, m.person_id, m.measurement_date,
         m.visit_occurrence_id, m.value_as_concept_id
  from @cdm.measurement m
  where m.measurement_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca
          where ca.ancestor_concept_id in (4107893, 3023368, 3005745, 3006673, 3009171))
     or (m.measurement_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca
          where ca.ancestor_concept_id in (3002619, 3024461, 3013867, 3042936, 4189544, 4016945))
         and exists (
          select 1 from lnk2 l
          join blood_spec b on b.specimen_id = l.id2
          where l.t1 = 'measurement' and l.id1 = m.measurement_id and l.t2 = 'specimen'))
),
ep_culture as (
  select c.measurement_id, c.person_id, c.value_as_concept_id
  from culture c
  join idx i on i.person_id = c.person_id
  left join @cdm.visit_occurrence v on v.visit_occurrence_id = c.visit_occurrence_id
  where coalesce(v.visit_start_date, c.measurement_date) >= i.index_date
),
bc_p as (
  select c.person_id
  from ep_culture c
  where c.value_as_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632)
     or c.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438, 45877737)
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc_p b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
