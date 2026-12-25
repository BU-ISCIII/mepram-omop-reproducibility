with idx as (
  select p.person_id,
         coalesce(v.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
),
sepsis_p as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
),
bcp as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select i.person_id,
       i.index_date::date as index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcp b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
