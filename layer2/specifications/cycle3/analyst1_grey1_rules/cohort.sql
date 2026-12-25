with ix as (
  select p.person_id,
         coalesce(v.index_date, op.op_start + 365) as index_date
  from @cdm.person p
  left join (
    select vo.person_id, min(vo.visit_start_date) as index_date
    from @cdm.visit_occurrence vo
    where vo.visit_concept_id = 9203
    group by vo.person_id
  ) v on v.person_id = p.person_id
  left join (
    select op1.person_id, min(op1.observation_period_start_date) as op_start
    from @cdm.observation_period op1
    group by op1.person_id
  ) op on op.person_id = p.person_id
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id = 196236)
),
sepsis_p as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
    and co.visit_occurrence_id is not null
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
select ix.person_id,
       cast(ix.index_date as date) as index_date,
       case when sp.person_id is null then 0 else 1 end as sepsis,
       case when bp.person_id is null then 0 else 1 end as bc_positive
from ix
left join sepsis_p sp on sp.person_id = ix.person_id
left join bc_p bp on bp.person_id = ix.person_id
