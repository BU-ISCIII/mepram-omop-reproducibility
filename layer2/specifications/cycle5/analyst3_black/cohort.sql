with idx as (
  select p.person_id,
         coalesce(ed.d, lv.d, op.d) as index_date
  from @cdm.person p
  left join (select vo.person_id, min(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              where vo.visit_concept_id in (9203, 262)
              group by vo.person_id) ed on ed.person_id = p.person_id
  left join (select vo.person_id, max(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              group by vo.person_id) lv on lv.person_id = p.person_id
  left join (select opx.person_id, min(opx.observation_period_start_date) as d
               from @cdm.observation_period opx
              group by opx.person_id) op on op.person_id = p.person_id
),
vis as (
  select vo.visit_occurrence_id, vo.visit_start_date
  from @cdm.visit_occurrence vo
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296,
                         45878588, 4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623,
                         42530718, 4032324, 4030249, 40481925, 4129922, 45877986, 4301433, 45878559)
),
pos as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994, 4253628)
),
sep_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 196236
),
sep as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep_cs)
  union
  select o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sep_cs)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
),
bld_test as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3053320, 3049876, 3005745, 3027095, 3017348, 3017879, 3004730,
                                   3007827, 3006673, 3027759, 3024543, 3009171, 1470017, 1469621, 4107893, 1176227)
),
cul_test as (
  select concept_id from bld_test
  union
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3002619, 3024461, 3033740, 3000494, 3042936, 3036944, 3013867, 3011298,
                                   3045560, 3045058, 3046647, 3043578, 4189544)
),
bld_spec as (
  select s.specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (select ca.descendant_concept_id
                                    from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 4001225)
),
fld as (
  select t.field_concept_id, t.dom
  from (values (1147138, 21), (1147729, 21), (1147165, 27), (1147762, 27),
               (1147049, 36), (1147822, 36), (1147127, 19), (1147663, 19)) as t(field_concept_id, dom)
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1 as id1, fr.domain_concept_id_2 as d2, fr.fact_id_2 as id2
  from @cdm.fact_relationship fr
  union
  select fr.domain_concept_id_2, fr.fact_id_2, fr.domain_concept_id_1, fr.fact_id_1
  from @cdm.fact_relationship fr
  union
  select 21, m.measurement_id, f.dom, m.measurement_event_id
  from @cdm.measurement m join fld f on f.field_concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select f.dom, m.measurement_event_id, 21, m.measurement_id
  from @cdm.measurement m join fld f on f.field_concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id, f.dom, o.observation_event_id
  from @cdm.observation o join fld f on f.field_concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select f.dom, o.observation_event_id, 27, o.observation_id
  from @cdm.observation o join fld f on f.field_concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
),
bm as (
  select m.measurement_id, m.person_id, m.measurement_concept_id, m.value_as_concept_id, m.value_as_number
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  left join vis v on v.visit_occurrence_id = m.visit_occurrence_id
  where m.measurement_date >= i.index_date
    and coalesce(v.visit_start_date, m.measurement_date) >= i.index_date
    and (m.measurement_concept_id in (select concept_id from bld_test)
         or exists (select 1
                      from lnk l
                      join bld_spec bs on bs.specimen_id = l.id2
                     where l.d1 = 21 and l.id1 = m.measurement_id and l.d2 = 36))
),
iso1 as (
  select b.measurement_id as anchor_id, b.person_id
  from bm b
  where b.value_as_concept_id in (select concept_id from org)
),
cul2 as (
  select b.measurement_id, b.person_id, b.value_as_concept_id
  from bm b
  where b.measurement_concept_id in (select concept_id from cul_test)
    and coalesce(b.value_as_concept_id, 0) not in (select concept_id from org)
    and coalesce(b.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(b.value_as_number, 1) <> 0
),
iso2 as (
  select c.person_id
  from cul2 c
  join lnk l on l.d1 = 21 and l.id1 = c.measurement_id and l.d2 = 27
  join @cdm.observation o on o.observation_id = l.id2
  where (o.observation_concept_id in (select concept_id from org)
         or o.value_as_concept_id in (select concept_id from org))
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and (o.observation_concept_id not in (select concept_id from org)
         or coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
  union
  select c.person_id
  from cul2 c
  join lnk l on l.d1 = 21 and l.id1 = c.measurement_id and l.d2 = 21
  join @cdm.measurement m2 on m2.measurement_id = l.id2
  where m2.value_as_concept_id in (select concept_id from org)
),
bcp as (
  select person_id from iso1
  union
  select person_id from iso2
  union
  select c.person_id from cul2 c where c.value_as_concept_id in (select concept_id from pos)
)
select i.person_id,
       i.index_date,
       case when i.person_id in (select person_id from sep) then 1 else 0 end as sepsis,
       case when i.person_id in (select person_id from bcp) then 1 else 0 end as bc_positive
from idx i
