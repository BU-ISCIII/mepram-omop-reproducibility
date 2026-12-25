with ed as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
op as (
  select op0.person_id, min(op0.observation_period_start_date) + 365 as d
  from @cdm.observation_period op0
  group by op0.person_id
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  union
  select 132797
),
sepsis_p as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  join @cdm.visit_occurrence v
    on v.visit_occurrence_id = co.visit_occurrence_id
   and v.visit_concept_id = 9203
  where co.condition_concept_id in (select concept_id from sep)
    and coalesce(co.condition_status_concept_id, 0) <> 32890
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
       coalesce(e.index_date, o.d)::date as index_date,
       case when sp.person_id is not null then 1 else 0 end as sepsis,
       case when b.person_id is not null then 1 else 0 end as bc_positive
from @cdm.person p
left join ed e on e.person_id = p.person_id
left join op o on o.person_id = p.person_id
left join sepsis_p sp on sp.person_id = p.person_id
left join bc_p b on b.person_id = p.person_id
