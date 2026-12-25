with ed as (
  select v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
epi as (
  select v.visit_occurrence_id
  from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id
  where v.visit_start_date >= i.index_date
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
sep_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
    and ca.descendant_concept_id not in (select x.descendant_concept_id from @cdm.concept_ancestor x where x.ancestor_concept_id = 196236)
),
sepsis as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep_cs)
  union
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sep_cs)
    and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
    and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
    and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
),
fld as (
  select c.concept_id, split_part(c.concept_name, '.', 1) as tbl
  from @cdm.concept c
  where c.vocabulary_id = 'CDM' and c.concept_class_id = 'Field'
    and c.concept_name = split_part(c.concept_name, '.', 1) || '.' || split_part(c.concept_name, '.', 1) || '_id'
),
dom as (
  select * from (values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence'),
                        (13, 'drug_exposure'), (10, 'procedure_occurrence'), (17, 'device_exposure')) d(domain_concept_id, tbl)
),
lnk as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1, f.tbl as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation'::text, o.observation_id::bigint, f.tbl, o.observation_event_id::bigint
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select d1.tbl, fr.fact_id_1::bigint, d2.tbl, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.domain_concept_id = fr.domain_concept_id_1
  join dom d2 on d2.domain_concept_id = fr.domain_concept_id_2
),
lk as (select t1, id1, t2, id2 from lnk union select t2, id2, t1, id1 from lnk),
bcn as (
  select unnest(array[3023368,3005745,3006673,3027095,3027759,3017348,3024543,3017879,3004730,3007827,3049876,3053320,3045060,3045264,3009171,1470017,1469621,1175303,1175306,1175374,1175589]) as concept_id
  union
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4107893
),
gcu as (
  select unnest(array[3002619,3013867,3011298,3024461,3042936,3036944,3007312,3045560,3045058,3046647,3043578,3044420,3046136,3043867,3053009,3049818,3048895,3044387,3046547,3043307,3046504,3043007,3043573,3000494,3000372,4016945,4189544]) as concept_id
),
blood as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225),
org as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632),
pos as (select unnest(array[9191,45884084,4126681,45877985,4188539,45877994,4181412,45879438,4135944,45879152,4011063]) as concept_id),
cul as (
  select 'measurement'::text as tbl, m.measurement_id::bigint as id, m.person_id, m.measurement_concept_id as concept_id,
         m.value_as_concept_id as val, m.measurement_date as dt, m.visit_occurrence_id
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bcn union select concept_id from gcu)
  union all
  select 'observation'::text, o.observation_id::bigint, o.person_id, o.observation_concept_id,
         o.value_as_concept_id, o.observation_date, o.visit_occurrence_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from bcn union select concept_id from gcu)
),
spec as (
  select lk.t1 as tbl, lk.id1 as id, s.specimen_id, s.specimen_concept_id
  from lk join @cdm.specimen s on lk.t2 = 'specimen' and s.specimen_id = lk.id2
),
bc as (
  select c.*
  from cul c join idx i on i.person_id = c.person_id
  where (c.concept_id in (select concept_id from bcn)
         or exists (select 1 from spec s where s.tbl = c.tbl and s.id = c.id and s.specimen_concept_id in (select concept_id from blood)))
    and case when c.visit_occurrence_id is not null
             then exists (select 1 from epi e where e.visit_occurrence_id = c.visit_occurrence_id)
             else c.dt >= i.index_date end
),
iso_org as (select b.person_id from bc b where b.val in (select concept_id from org)),
iso as (
  select person_id from iso_org
  union
  select b.person_id from bc b
  where b.val in (select concept_id from pos)
    and not exists (select 1 from iso_org x where x.person_id = b.person_id)
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from iso x where x.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
