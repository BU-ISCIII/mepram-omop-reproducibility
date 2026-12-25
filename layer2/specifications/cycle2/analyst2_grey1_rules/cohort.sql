with ed as (
  select p.person_id,
         coalesce(v.index_date, op.op_start + 365) as index_date
  from @cdm.person p
  left join (select person_id, min(visit_start_date) as index_date
             from @cdm.visit_occurrence
             where visit_concept_id = 9203
             group by person_id) v on v.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as op_start
             from @cdm.observation_period
             group by person_id) op on op.person_id = p.person_id
),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 196236
),
sepsis as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
    and co.condition_status_concept_id is null
    and co.visit_occurrence_id is not null
),
bc as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select ed.person_id,
       ed.index_date::date as index_date,
       case when ed.person_id in (select person_id from sepsis) then 1 else 0 end as sepsis,
       case when ed.person_id in (select person_id from bc) then 1 else 0 end as bc_positive
from ed
