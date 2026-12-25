with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date,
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
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296),
         (4253629), (4253746), (4157699), (45878588), (4139623), (42530718), (4142856), (4165520),
         (4272339), (45880729), (4129922), (45877986), (4160775), (4069590)
),
hy as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4260205, 37162916)
  union select 4178904
  union select 4141062
),
prim as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from hy)
  union
  select o.person_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from hy)
         or o.value_as_concept_id = 45879562)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
  union
  select m.person_id
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from hy)
         or m.value_as_concept_id = 45879562)
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
),
fb as (
  select co.person_id
  from @cdm.condition_occurrence co
  join ix on ix.person_id = co.person_id
  where co.condition_concept_id = 437663
    and co.condition_start_date = ix.index_date
  union
  select o.person_id
  from @cdm.observation o
  join ix on ix.person_id = o.person_id
  where o.observation_concept_id = 437663
    and o.observation_date = ix.index_date
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
)
select prim.person_id
from prim
union
select fb.person_id
from fb
where not exists (select 1 from prim)
