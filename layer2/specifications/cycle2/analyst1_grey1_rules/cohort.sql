with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
opd as (
  select op.person_id, min(op.observation_period_start_date) + 365 as index_date
  from @cdm.observation_period op
  group by op.person_id
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  union select 132797
  union select 4029281
  except
  select x.descendant_concept_id
  from @cdm.concept_ancestor x
  where x.ancestor_concept_id = 196236
),
sepsis_p as (
  select distinct c.person_id
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from sep)
    and c.visit_occurrence_id is not null
    and c.condition_status_concept_id is null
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
       coalesce(i.index_date, o.index_date) as index_date,
       case when sp.person_id is not null then 1 else 0 end as sepsis,
       case when bp.person_id is not null then 1 else 0 end as bc_positive
from @cdm.person p
left join idx i on i.person_id = p.person_id
left join opd o on o.person_id = p.person_id
left join sepsis_p sp on sp.person_id = p.person_id
left join bc_p bp on bp.person_id = p.person_id
