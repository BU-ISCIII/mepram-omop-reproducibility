with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date, vo.visit_end_date,
         row_number() over (partition by vo.person_id
                            order by case when e.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join ed_vc e on e.concept_id = vo.visit_concept_id
),
op as (
  select op1.person_id, min(op1.observation_period_start_date) as op_start
  from @cdm.observation_period op1
  group by op1.person_id
),
ix as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date,
         v.visit_occurrence_id, v.visit_end_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296),
         (4253629), (4253746), (4157699), (45878588), (4139623), (42530718), (4142856), (4165520),
         (4272339), (45880729), (4129922), (45877986), (4160775), (4069590)
),
hx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select 1340204
  union select 4214956
  union select 4160039
),
fld(field_concept_id, dom) as (
  values (1147049, 36), (1147822, 36), (1147138, 21), (1147729, 21),
         (1147165, 27), (1147762, 27), (1147127, 19), (1147663, 19)
),
lk0 as (
  select 21 as d1, m.measurement_id as id1, f.dom as d2, m.measurement_event_id as id2
  from @cdm.measurement m
  join fld f on f.field_concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id, f.dom, o.observation_event_id
  from @cdm.observation o
  join fld f on f.field_concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select fr.domain_concept_id_1, fr.fact_id_1, fr.domain_concept_id_2, fr.fact_id_2
  from @cdm.fact_relationship fr
),
lk as (
  select lk0.d1, lk0.id1, lk0.d2, lk0.id2 from lk0
  union
  select lk0.d2, lk0.id2, lk0.d1, lk0.id1 from lk0
),
mdr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 4249827, 44806682, 4083965, 1988251, 21491103,
                                   3032808, 3034634, 3035240, 3038950)
  union select 36307673
  union select 1621092
  union select 4249826
),
mdi as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4249827, 44806682, 37016308, 4083965)
),
car as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4280828
),
cn as (
  select 27 as d, o.observation_id as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
     or (o.observation_concept_id in (select concept_id from hx)
         and o.value_as_concept_id in (select concept_id from car))
  union
  select 19, co.condition_occurrence_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from car)
),
fl as (
  select 27 as d, o.observation_id as id, o.person_id
  from @cdm.observation o
  join ix on ix.person_id = o.person_id
  where (o.observation_concept_id in (select concept_id from mdr)
         or o.value_as_concept_id in (select concept_id from mdr))
    and o.observation_concept_id not in (select concept_id from car)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from car)
    and o.observation_date < ix.index_date
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
  union all
  select 21, m.measurement_id, m.person_id
  from @cdm.measurement m
  join ix on ix.person_id = m.person_id
  where (m.measurement_concept_id in (select concept_id from mdr)
         or m.value_as_concept_id in (select concept_id from mdr))
    and m.measurement_date < ix.index_date
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
  union all
  select 19, co.condition_occurrence_id, co.person_id
  from @cdm.condition_occurrence co
  join ix on ix.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from mdi)
    and co.condition_start_date < ix.index_date
)
select distinct fl.person_id
from fl
where not exists (
        select 1
        from lk l1
        join cn on cn.d = l1.d2 and cn.id = l1.id2
        where l1.d1 = fl.d and l1.id1 = fl.id)
  and not exists (
        select 1
        from lk l1
        join lk l2 on l2.d1 = l1.d2 and l2.id1 = l1.id2
        join cn on cn.d = l2.d2 and cn.id = l2.id2
        where l1.d1 = fl.d and l1.id1 = fl.id
          and l1.d2 in (21, 27, 36))
