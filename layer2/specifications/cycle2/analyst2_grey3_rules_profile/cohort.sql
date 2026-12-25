with vis as (
  select person_id, min(visit_start_date) as visit_date
  from @cdm.visit_occurrence
  where visit_concept_id = 9203
  group by person_id
),
op as (
  select person_id, min(observation_period_start_date) as op_start
  from @cdm.observation_period
  group by person_id
),
sep_p as (
  select distinct person_id
  from @cdm.condition_occurrence
  where condition_concept_id = 132797
),
bc_p as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select p.person_id,
       coalesce(v.visit_date, op.op_start + 365) as index_date,
       case when sp.person_id is not null then 1 else 0 end as sepsis,
       case when b.person_id is not null then 1 else 0 end as bc_positive
from @cdm.person p
left join vis v on v.person_id = p.person_id
left join op on op.person_id = p.person_id
left join sep_p sp on sp.person_id = p.person_id
left join bc_p b on b.person_id = p.person_id
