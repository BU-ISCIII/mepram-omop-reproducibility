with er as (
  select distinct descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id in (9203, 262)
),
vis as (
  select vo.person_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when er.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join er on er.concept_id = vo.visit_concept_id
),
ed as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join vis v on v.person_id = p.person_id and v.rn = 1
  left join (select person_id, min(observation_period_start_date) as op_start
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
v as (
  select m.person_id, m.measurement_date as d, m.measurement_id::bigint as rid,
         case when m.measurement_concept_id in (1616852, 36684937) then 1 else 2 end as pri,
         coalesce(m.value_as_number,
                  case when m.value_source_value ~ '^\s*-?[0-9]+(\.[0-9]+)?\s*$'
                       then trim(m.value_source_value)::numeric end) as value
  from @cdm.measurement m
  where m.measurement_concept_id in (1616852, 36684937, 1616328)
  union all
  select o.person_id, o.observation_date, o.observation_id::bigint,
         case when o.observation_concept_id in (1616852, 36684937) then 1 else 2 end,
         coalesce(o.value_as_number,
                  case when o.value_as_string ~ '^\s*-?[0-9]+(\.[0-9]+)?\s*$'
                       then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (1616852, 36684937, 1616328)
),
r as (
  select v.person_id, v.value,
         row_number() over (partition by v.person_id
                            order by v.pri, abs(v.d - ed.index_date) nulls last, v.rid desc) as rn
  from v
  left join ed on ed.person_id = v.person_id
  where v.value is not null
)
select person_id, value
from r
where rn = 1
