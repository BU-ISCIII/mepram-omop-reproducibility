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
q as (
  select m.person_id, m.value_as_number as val, m.measurement_date as d, m.measurement_id as rid,
         case when m.measurement_concept_id in (1616732, 506600) then 1 else 2 end as pr
  from @cdm.measurement m
  where m.value_as_number is not null
    and (m.measurement_concept_id in (1616732, 506600)
         or m.measurement_source_concept_id in (506601, 1616732, 506600))
  union all
  select o.person_id, o.value_as_number, o.observation_date, o.observation_id,
         case when o.observation_concept_id in (1616732, 506600) then 1 else 2 end
  from @cdm.observation o
  where o.value_as_number is not null
    and (o.observation_concept_id in (1616732, 506600)
         or o.observation_source_concept_id in (506601, 1616732, 506600))
),
r as (
  select q.person_id, q.val,
         row_number() over (partition by q.person_id
                            order by q.pr, abs(q.d - ix.index_date), q.rid) as rn
  from q
  left join ix on ix.person_id = q.person_id
)
select r.person_id
from r
where r.rn = 1
  and r.val >= 3
