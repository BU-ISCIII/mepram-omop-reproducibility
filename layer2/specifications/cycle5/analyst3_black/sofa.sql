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
v as (
  select m.person_id, m.value_as_number as value, m.measurement_date as d, m.measurement_id as rid,
         case m.measurement_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end as pri
  from @cdm.measurement m
  where m.measurement_concept_id in (1616852, 36684937, 1616328)
    and m.value_as_number between 0 and 24
  union all
  select o.person_id, o.value_as_number, o.observation_date, o.observation_id,
         case o.observation_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end
  from @cdm.observation o
  where o.observation_concept_id in (1616852, 36684937, 1616328)
    and o.value_as_number between 0 and 24
),
r as (
  select v.person_id, v.value,
         row_number() over (partition by v.person_id order by v.pri, abs(v.d - i.index_date), v.rid) as rn
  from v
  left join idx i on i.person_id = v.person_id
)
select r.person_id, r.value
from r
where r.rn = 1
